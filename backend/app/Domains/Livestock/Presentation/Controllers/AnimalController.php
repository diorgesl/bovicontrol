<?php
declare(strict_types=1);
namespace App\Domains\Livestock\Presentation\Controllers;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Routing\Controller;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;

final class AnimalController extends Controller
{
    public function index(Request $request): JsonResponse
    {
        $query = DB::table('animals')->whereNull('deleted_at');
        if ($lotId = $request->query('filter')['lot_id'] ?? null) { $query->where('lot_id', $lotId); }
        if ($status = $request->query('filter')['status'] ?? null) { $query->where('status', $status); }
        $animals = $query->orderBy('tag')->paginate(min((int) $request->query('per_page', 50), 100));
        return response()->json(['data' => $animals->items(), 'meta' => [
            'total' => $animals->total(), 'per_page' => $animals->perPage(),
            'current_page' => $animals->currentPage(), 'has_more' => $animals->hasMorePages(),
        ]]);
    }

    public function store(Request $request): JsonResponse
    {
        $data = $request->validate([
            'lot_id' => ['required', 'uuid'], 'farm_id' => ['required', 'uuid'],
            'tag' => ['required', 'string', 'max:50'],
            'rfid' => ['nullable', 'string', 'max:100'],
            'sex' => ['required', 'string', 'in:male,female'],
            'breed' => ['nullable', 'string', 'max:100'],
            'category' => ['required', 'string', 'in:calf,yearling,adult'],
            'origin' => ['nullable', 'string', 'in:purchased,born_on_farm,transferred'],
            'supplier_id' => ['nullable', 'uuid'],
            'initial_weight_kg' => ['required', 'numeric', 'min:1'],
            'entry_date' => ['required', 'date', 'before_or_equal:today'],
            'purchase_cost' => ['nullable', 'numeric'],
            'notes' => ['nullable', 'string'],
        ]);
        $id = (string) Str::uuid();
        DB::table('animals')->insert([
            'id' => $id, 'lot_id' => $data['lot_id'], 'farm_id' => $data['farm_id'],
            'tag' => $data['tag'], 'rfid' => $data['rfid'] ?? null,
            'sex' => $data['sex'], 'breed' => $data['breed'] ?? null, 'category' => $data['category'],
            'origin' => $data['origin'] ?? 'purchased', 'supplier_id' => $data['supplier_id'] ?? null,
            'initial_weight_kg' => $data['initial_weight_kg'],
            'current_weight_kg' => $data['initial_weight_kg'],
            'current_weight_arroba' => bcdiv((string) $data['initial_weight_kg'], '15', 3),
            'entry_date' => $data['entry_date'],
            'purchase_cost' => $data['purchase_cost'] ?? null,
            'status' => 'active',
            'created_at' => now(), 'updated_at' => now(), 'created_by' => $request->user()?->id ?? 'system',
        ]);
        DB::table('lots')->where('id', $data['lot_id'])->increment('quantity');
        return response()->json(['data' => DB::table('animals')->where('id', $id)->first()], 201);
    }

    public function show(string $id): JsonResponse
    {
        $animal = DB::table('animals')->where('id', $id)->whereNull('deleted_at')->first();
        if (! $animal) { return response()->json(['error' => ['code' => 'NOT_FOUND', 'message' => 'Animal not found']], 404); }
        return response()->json(['data' => $animal]);
    }

    public function destroy(string $id): JsonResponse
    {
        $animal = DB::table('animals')->where('id', $id)->whereNull('deleted_at')->first();
        if (! $animal) { return response()->json(['error' => ['code' => 'NOT_FOUND', 'message' => 'Animal not found']], 404); }
        DB::table('animals')->where('id', $id)->update(['deleted_at' => now()]);
        DB::table('lots')->where('id', $animal->lot_id)->decrement('quantity');
        return response()->json(null, 204);
    }

    public function bulk(Request $request): JsonResponse
    {
        $data = $request->validate([
            'lot_id' => ['required', 'uuid'], 'farm_id' => ['required', 'uuid'],
            'animals' => ['required', 'array', 'min:1', 'max:200'],
            'animals.*.tag' => ['required', 'string', 'max:50'],
            'animals.*.sex' => ['required', 'string', 'in:male,female'],
            'animals.*.breed' => ['nullable', 'string', 'max:100'],
            'animals.*.category' => ['required', 'string', 'in:calf,yearling,adult'],
            'animals.*.initial_weight_kg' => ['required', 'numeric', 'min:1'],
            'animals.*.purchase_cost' => ['nullable', 'numeric'],
        ]);
        $created = 0; $failed = 0; $animals = [];
        foreach ($data['animals'] as $item) {
            $id = (string) Str::uuid();
            try {
                DB::table('animals')->insert([
                    'id' => $id, 'lot_id' => $data['lot_id'], 'farm_id' => $data['farm_id'],
                    'tag' => $item['tag'], 'sex' => $item['sex'], 'breed' => $item['breed'] ?? null,
                    'category' => $item['category'], 'initial_weight_kg' => $item['initial_weight_kg'],
                    'current_weight_kg' => $item['initial_weight_kg'],
                    'current_weight_arroba' => bcdiv((string) $item['initial_weight_kg'], '15', 3),
                    'entry_date' => now()->toDateString(), 'purchase_cost' => $item['purchase_cost'] ?? null,
                    'status' => 'active', 'origin' => 'purchased',
                    'created_at' => now(), 'updated_at' => now(), 'created_by' => $request->user()?->id ?? 'system',
                ]);
                $created++;
                $animals[] = ['id' => $id, 'tag' => $item['tag']];
            } catch (\Exception $e) { $failed++; }
        }
        DB::table('lots')->where('id', $data['lot_id'])->increment('quantity', $created);
        return response()->json(['data' => ['created' => $created, 'failed' => $failed, 'animals' => $animals]], 201);
    }
}
