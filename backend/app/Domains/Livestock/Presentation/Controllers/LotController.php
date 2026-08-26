<?php
declare(strict_types=1);
namespace App\Domains\Livestock\Presentation\Controllers;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Routing\Controller;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;

final class LotController extends Controller
{
    public function index(Request $request): JsonResponse
    {
        $query = DB::table('lots')->whereNull('deleted_at');
        if ($farmId = $request->query('filter')['farm_id'] ?? null) { $query->where('farm_id', $farmId); }
        if ($status = $request->query('filter')['status'] ?? null) { $query->where('status', $status); }
        $lots = $query->orderBy('start_date', 'desc')->paginate($request->query('per_page', 20));
        return response()->json(['data' => $lots->items(), 'meta' => [
            'total' => $lots->total(), 'per_page' => $lots->perPage(),
            'current_page' => $lots->currentPage(), 'has_more' => $lots->hasMorePages(),
        ]]);
    }

    public function store(Request $request): JsonResponse
    {
        $data = $request->validate([
            'farm_id' => ['required', 'uuid'],
            'code' => ['required', 'string', 'max:50'],
            'description' => ['nullable', 'string', 'max:255'],
            'category' => ['required', 'string', 'in:purchase,rearing,fattening,finishing'],
            'purpose' => ['string', 'in:fattening,breeding,rearing'],
            'start_date' => ['required', 'date', 'before_or_equal:today'],
            'expected_end_date' => ['nullable', 'date', 'after:start_date'],
            'capital_invested' => ['nullable', 'numeric', 'min:0'],
            'females_count' => ['nullable', 'integer', 'min:0'],
            'males_count' => ['nullable', 'integer', 'min:0'],
            'notes' => ['nullable', 'string'],
        ]);
        $id = (string) Str::uuid();
        DB::table('lots')->insert([
            'id' => $id, 'farm_id' => $data['farm_id'], 'code' => $data['code'],
            'description' => $data['description'] ?? null,
            'category' => $data['category'], 'purpose' => $data['purpose'] ?? 'fattening',
            'start_date' => $data['start_date'],
            'expected_end_date' => $data['expected_end_date'] ?? null,
            'notes' => $data['notes'] ?? null,
            'status' => 'active', 'quantity' => 0,
            'females_count' => $data['females_count'] ?? 0,
            'males_count' => $data['males_count'] ?? 0,
            'capital_invested' => $data['capital_invested'] ?? 0,
            'total_costs' => 0, 'total_revenues' => 0,
            'created_at' => now(), 'updated_at' => now(), 'created_by' => $request->user()?->id ?? 'system',
        ]);
        return response()->json(['data' => DB::table('lots')->where('id', $id)->first()], 201);
    }

    public function show(string $id): JsonResponse
    {
        $lot = DB::table('lots')->where('id', $id)->whereNull('deleted_at')->first();
        if (! $lot) { return response()->json(['error' => ['code' => 'NOT_FOUND', 'message' => 'Lot not found']], 404); }
        return response()->json(['data' => $lot]);
    }

    public function update(Request $request, string $id): JsonResponse
    {
        $lot = DB::table('lots')->where('id', $id)->whereNull('deleted_at')->first();
        if (! $lot) { return response()->json(['error' => ['code' => 'NOT_FOUND', 'message' => 'Lot not found']], 404); }
        if ($lot->status !== 'active') {
            return response()->json(['error' => ['code' => 'LOT_CLOSED', 'message' => 'Cannot update a closed lot']], 409);
        }
        $data = $request->validate([
            'description' => ['nullable', 'string', 'max:255'],
            'expected_end_date' => ['nullable', 'date'],
            'capital_invested' => ['nullable', 'numeric', 'min:0'],
            'females_count' => ['nullable', 'integer', 'min:0'],
            'males_count' => ['nullable', 'integer', 'min:0'],
            'notes' => ['nullable', 'string'],
        ]);
        DB::table('lots')->where('id', $id)->update(array_merge($data, ['updated_at' => now()]));
        return response()->json(['data' => DB::table('lots')->where('id', $id)->first()]);
    }

    public function destroy(string $id): JsonResponse
    {
        $lot = DB::table('lots')->where('id', $id)->whereNull('deleted_at')->first();
        if (! $lot) { return response()->json(['error' => ['code' => 'NOT_FOUND', 'message' => 'Lot not found']], 404); }
        $hasAnimals = DB::table('animals')->where('lot_id', $id)->whereNull('deleted_at')->exists();
        if ($hasAnimals) { return response()->json(['error' => ['code' => 'HAS_ANIMALS', 'message' => 'Cannot delete lot with animals']], 409); }
        DB::table('lots')->where('id', $id)->update(['deleted_at' => now()]);
        return response()->json(null, 204);
    }
}
