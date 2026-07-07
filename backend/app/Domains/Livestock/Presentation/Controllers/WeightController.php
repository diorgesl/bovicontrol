<?php
declare(strict_types=1);
namespace App\Domains\Livestock\Presentation\Controllers;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Routing\Controller;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;

final class WeightController extends Controller
{
    public function index(Request $request, string $animalId): JsonResponse
    {
        $weights = DB::table('weight_records')
            ->where('animal_id', $animalId)->whereNull('deleted_at')
            ->orderBy('weighed_at', 'desc')->paginate(30);
        return response()->json(['data' => $weights->items(), 'meta' => ['total' => $weights->total()]]);
    }

    public function store(Request $request, string $animalId): JsonResponse
    {
        $data = $request->validate([
            'weight_kg' => ['required', 'numeric', 'min:1'],
            'weighed_at' => ['required', 'date', 'before_or_equal:today'],
            'method' => ['nullable', 'string', 'in:manual,scale,rfid_scale'],
            'notes' => ['nullable', 'string'],
        ]);
        $animal = DB::table('animals')->where('id', $animalId)->whereNull('deleted_at')->first();
        if (! $animal) { return response()->json(['error' => ['code' => 'NOT_FOUND', 'message' => 'Animal not found']], 404); }
        $prevWeight = DB::table('weight_records')->where('animal_id', $animalId)->whereNull('deleted_at')->orderBy('weighed_at', 'desc')->first();
        $daysSinceLast = null; $weightGain = null; $gmd = null;
        if ($prevWeight) {
            $daysSinceLast = max(1, (int) strtotime($data['weighed_at']) - strtotime($prevWeight->weighed_at)) / 86400;
            $weightGain = bcsub((string) $data['weight_kg'], $prevWeight->weight_kg, 3);
            $gmd = bcdiv($weightGain, (string) $daysSinceLast, 3);
        }
        $id = (string) Str::uuid();
        DB::table('weight_records')->insert([
            'id' => $id, 'animal_id' => $animalId, 'lot_id' => $animal->lot_id, 'farm_id' => $animal->farm_id,
            'weight_kg' => $data['weight_kg'], 'weight_arroba' => bcdiv((string) $data['weight_kg'], '15', 3),
            'weighed_at' => $data['weighed_at'], 'days_since_last' => $daysSinceLast,
            'weight_gain_kg' => $weightGain, 'gmd_kg' => $gmd,
            'method' => $data['method'] ?? 'manual', 'notes' => $data['notes'] ?? null,
            'created_at' => now(), 'updated_at' => now(), 'created_by' => $request->user()?->id ?? 'system',
        ]);
        DB::table('animals')->where('id', $animalId)->update([
            'current_weight_kg' => $data['weight_kg'],
            'current_weight_arroba' => bcdiv((string) $data['weight_kg'], '15', 3),
            'last_weight_date' => $data['weighed_at'],
            'updated_at' => now(),
        ]);
        // Update lot avg weight
        $avgW = DB::table('animals')->where('lot_id', $animal->lot_id)->where('status', 'active')->whereNull('deleted_at')->avg('current_weight_kg');
        $totalW = DB::table('animals')->where('lot_id', $animal->lot_id)->where('status', 'active')->whereNull('deleted_at')->sum('current_weight_kg');
        if ($avgW) {
            DB::table('lots')->where('id', $animal->lot_id)->update([
                'avg_weight_kg' => round($avgW, 3),
                'total_weight_kg' => round($totalW, 3),
                'avg_weight_arroba' => round($avgW / 15, 3),
                'gmd_kg' => $gmd,
                'updated_at' => now(),
            ]);
        }
        return response()->json(['data' => DB::table('weight_records')->where('id', $id)->first()], 201);
    }

    public function bulk(Request $request): JsonResponse
    {
        $data = $request->validate([
            'weighed_at' => ['required', 'date', 'before_or_equal:today'],
            'method' => ['nullable', 'string', 'in:manual,scale,rfid_scale'],
            'records' => ['required', 'array', 'min:1', 'max:500'],
            'records.*.animal_id' => ['required', 'uuid'],
            'records.*.weight_kg' => ['required', 'numeric', 'min:1'],
        ]);
        $created = 0;
        foreach ($data['records'] as $r) {
            $animal = DB::table('animals')->where('id', $r['animal_id'])->whereNull('deleted_at')->first();
            if (! $animal) continue;
            $id = (string) Str::uuid();
            DB::table('weight_records')->insert([
                'id' => $id, 'animal_id' => $r['animal_id'], 'lot_id' => $animal->lot_id,
                'farm_id' => $animal->farm_id, 'weight_kg' => $r['weight_kg'],
                'weight_arroba' => bcdiv((string) $r['weight_kg'], '15', 3),
                'weighed_at' => $data['weighed_at'], 'method' => $data['method'] ?? 'manual',
                'created_at' => now(), 'updated_at' => now(), 'created_by' => $request->user()?->id ?? 'system',
            ]);
            DB::table('animals')->where('id', $r['animal_id'])->update([
                'current_weight_kg' => $r['weight_kg'],
                'current_weight_arroba' => bcdiv((string) $r['weight_kg'], '15', 3),
                'last_weight_date' => $data['weighed_at'], 'updated_at' => now(),
            ]);
            $created++;
        }
        return response()->json(['data' => ['created' => $created, 'failed' => count($data['records']) - $created]], 201);
    }
}
