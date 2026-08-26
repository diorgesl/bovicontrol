<?php
declare(strict_types=1);
namespace App\Domains\Livestock\Presentation\Controllers;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Routing\Controller;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;

final class InputController extends Controller
{
    public function index(Request $request): JsonResponse
    {
        $query = DB::table('inputs')->whereNull('deleted_at');
        if ($farmId = $request->query('filter')['farm_id'] ?? null) { $query->where('farm_id', $farmId); }
        if ($lotId = $request->query('filter')['lot_id'] ?? null) { $query->where('lot_id', $lotId); }
        if ($type = $request->query('filter')['type'] ?? null) { $query->where('type', $type); }
        $inputs = $query->orderBy('applied_date', 'desc')->paginate($request->query('per_page', 20));
        return response()->json(['data' => $inputs->items(), 'meta' => [
            'total' => $inputs->total(), 'per_page' => $inputs->perPage(),
            'current_page' => $inputs->currentPage(), 'has_more' => $inputs->hasMorePages(),
        ]]);
    }

    public function store(Request $request): JsonResponse
    {
        $data = $request->validate([
            'farm_id' => ['required', 'uuid'],
            'lot_id' => ['nullable', 'uuid'],
            'name' => ['required', 'string', 'max:255'],
            'type' => ['required', 'string', 'in:vaccine,supplement,medicine,other'],
            'description' => ['nullable', 'string', 'max:1000'],
            'applied_date' => ['required', 'date', 'before_or_equal:today'],
            'quantity' => ['nullable', 'numeric', 'min:0'],
            'unit' => ['nullable', 'string', 'max:20'],
            'cost' => ['nullable', 'numeric', 'min:0'],
            'notes' => ['nullable', 'string'],
        ]);
        $id = (string) Str::uuid();
        DB::table('inputs')->insert([
            'id' => $id, 'farm_id' => $data['farm_id'], 'lot_id' => $data['lot_id'] ?? null,
            'name' => $data['name'], 'type' => $data['type'],
            'description' => $data['description'] ?? null,
            'applied_date' => $data['applied_date'],
            'quantity' => $data['quantity'] ?? null, 'unit' => $data['unit'] ?? null,
            'cost' => $data['cost'] ?? null, 'notes' => $data['notes'] ?? null,
            'created_at' => now(), 'updated_at' => now(), 'created_by' => $request->user()?->id ?? 'system',
        ]);
        return response()->json(['data' => DB::table('inputs')->where('id', $id)->first()], 201);
    }

    public function show(string $id): JsonResponse
    {
        $input = DB::table('inputs')->where('id', $id)->whereNull('deleted_at')->first();
        if (! $input) { return response()->json(['error' => ['code' => 'NOT_FOUND']], 404); }
        return response()->json(['data' => $input]);
    }

    public function destroy(string $id): JsonResponse
    {
        $input = DB::table('inputs')->where('id', $id)->whereNull('deleted_at')->first();
        if (! $input) { return response()->json(['error' => ['code' => 'NOT_FOUND']], 404); }
        DB::table('inputs')->where('id', $id)->update(['deleted_at' => now()]);
        return response()->json(null, 204);
    }
}
