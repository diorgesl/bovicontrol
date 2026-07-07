<?php
declare(strict_types=1);
namespace App\Domains\Livestock\Presentation\Controllers;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Routing\Controller;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;

final class HealthController extends Controller
{
    public function index(Request $request): JsonResponse
    {
        $query = DB::table('health_records')->whereNull('deleted_at');
        if ($animalId = $request->query('filter')['animal_id'] ?? null) { $query->where('animal_id', $animalId); }
        if ($type = $request->query('filter')['record_type'] ?? null) { $query->where('record_type', $type); }
        $records = $query->orderBy('administered_at', 'desc')->paginate(20);
        return response()->json(['data' => $records->items(), 'meta' => ['total' => $records->total()]]);
    }

    public function store(Request $request): JsonResponse
    {
        $data = $request->validate([
            'animal_id' => ['required', 'uuid'], 'lot_id' => ['nullable', 'uuid'],
            'record_type' => ['required', 'string', 'in:vaccine,medication,procedure,exam'],
            'description' => ['required', 'string', 'max:255'],
            'product' => ['nullable', 'string', 'max:255'],
            'dosage' => ['nullable', 'string', 'max:100'],
            'administered_by' => ['nullable', 'string', 'max:255'],
            'administered_at' => ['required', 'date', 'before_or_equal:today'],
            'next_dose_at' => ['nullable', 'date', 'after:administered_at'],
            'cost' => ['nullable', 'numeric', 'min:0'],
            'notes' => ['nullable', 'string'],
        ]);
        $id = (string) Str::uuid();
        DB::table('health_records')->insert(array_merge($data, ['id' => $id, 'created_at' => now(), 'updated_at' => now(), 'created_by' => $request->user()?->id ?? 'system']));
        return response()->json(['data' => DB::table('health_records')->where('id', $id)->first()], 201);
    }
}
