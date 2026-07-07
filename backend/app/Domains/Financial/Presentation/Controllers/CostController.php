<?php
declare(strict_types=1);
namespace App\Domains\Financial\Presentation\Controllers;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Routing\Controller;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;

final class CostController extends Controller
{
    public function index(Request $request): JsonResponse
    {
        $query = DB::table('costs')->whereNull('deleted_at');
        if ($lotId = $request->query('filter')['lot_id'] ?? null) { $query->where('lot_id', $lotId); }
        if ($status = $request->query('filter')['status'] ?? null) { $query->where('status', $status); }
        $costs = $query->orderBy('cost_date', 'desc')->paginate($request->query('per_page', 20));
        $totalAmount = DB::table('costs')->whereNull('deleted_at')->sum('amount');
        return response()->json([
            'data' => $costs->items(),
            'meta' => ['total' => $costs->total(), 'per_page' => $costs->perPage(), 'current_page' => $costs->currentPage(), 'has_more' => $costs->hasMorePages()],
            'aggregations' => ['total_amount' => (string) $totalAmount],
        ]);
    }

    public function store(Request $request): JsonResponse
    {
        $data = $request->validate([
            'lot_id' => ['nullable', 'uuid'], 'farm_id' => ['nullable', 'uuid'],
            'category_id' => ['required', 'uuid'],
            'description' => ['required', 'string', 'max:255'],
            'amount' => ['required', 'numeric', 'min:0.01'],
            'cost_date' => ['required', 'date', 'before_or_equal:today'],
            'due_date' => ['nullable', 'date', 'after_or_equal:cost_date'],
            'supplier_id' => ['nullable', 'uuid'],
            'payment_method' => ['nullable', 'string', 'in:pix,bank_transfer,cash,credit'],
            'document_number' => ['nullable', 'string', 'max:100'],
            'notes' => ['nullable', 'string'],
        ]);
        $id = (string) Str::uuid();
        DB::table('costs')->insert([
            'id' => $id, 'lot_id' => $data['lot_id'] ?? null, 'farm_id' => $data['farm_id'] ?? null,
            'category_id' => $data['category_id'], 'description' => $data['description'],
            'amount' => $data['amount'], 'cost_date' => $data['cost_date'],
            'due_date' => $data['due_date'] ?? null, 'supplier_id' => $data['supplier_id'] ?? null,
            'payment_method' => $data['payment_method'] ?? null,
            'document_number' => $data['document_number'] ?? null,
            'status' => 'pending',
            'created_at' => now(), 'updated_at' => now(), 'created_by' => $request->user()?->id ?? 'system',
        ]);
        if ($data['lot_id'] ?? null) {
            DB::table('lots')->where('id', $data['lot_id'])->increment('total_costs', $data['amount']);
        }
        return response()->json(['data' => DB::table('costs')->where('id', $id)->first()], 201);
    }

    public function show(string $id): JsonResponse
    {
        $cost = DB::table('costs')->where('id', $id)->whereNull('deleted_at')->first();
        if (! $cost) { return response()->json(['error' => ['code' => 'NOT_FOUND', 'message' => 'Cost not found']], 404); }
        return response()->json(['data' => $cost]);
    }

    public function update(Request $request, string $id): JsonResponse
    {
        $cost = DB::table('costs')->where('id', $id)->whereNull('deleted_at')->first();
        if (! $cost) { return response()->json(['error' => ['code' => 'NOT_FOUND', 'message' => 'Cost not found']], 404); }
        if ($cost->status === 'paid') {
            return response()->json(['error' => ['code' => 'COST_PAID', 'message' => 'Cannot update a paid cost']], 409);
        }
        $data = $request->validate([
            'description' => ['string', 'max:255'], 'amount' => ['numeric', 'min:0.01'],
            'cost_date' => ['date'], 'due_date' => ['nullable', 'date'],
            'category_id' => ['uuid'], 'notes' => ['nullable', 'string'],
        ]);
        if (isset($data['amount']) && $cost->lot_id) {
            DB::table('lots')->where('id', $cost->lot_id)->decrement('total_costs', $cost->amount);
            DB::table('lots')->where('id', $cost->lot_id)->increment('total_costs', $data['amount']);
        }
        DB::table('costs')->where('id', $id)->update(array_merge($data, ['updated_at' => now()]));
        return response()->json(['data' => DB::table('costs')->where('id', $id)->first()]);
    }

    public function pay(Request $request, string $id): JsonResponse
    {
        $cost = DB::table('costs')->where('id', $id)->whereNull('deleted_at')->first();
        if (! $cost) { return response()->json(['error' => ['code' => 'NOT_FOUND', 'message' => 'Cost not found']], 404); }
        $data = $request->validate([
            'payment_date' => ['required', 'date'],
            'payment_method' => ['required', 'string', 'in:pix,bank_transfer,cash,credit'],
        ]);
        DB::table('costs')->where('id', $id)->update([
            'status' => 'paid', 'payment_date' => $data['payment_date'],
            'payment_method' => $data['payment_method'], 'updated_at' => now(),
        ]);
        return response()->json(['data' => DB::table('costs')->where('id', $id)->first()]);
    }

    public function destroy(string $id): JsonResponse
    {
        $cost = DB::table('costs')->where('id', $id)->whereNull('deleted_at')->first();
        if (! $cost) { return response()->json(['error' => ['code' => 'NOT_FOUND', 'message' => 'Cost not found']], 404); }
        if ($cost->status === 'paid') {
            return response()->json(['error' => ['code' => 'COST_PAID', 'message' => 'Cannot delete a paid cost']], 409);
        }
        if ($cost->lot_id) {
            DB::table('lots')->where('id', $cost->lot_id)->decrement('total_costs', $cost->amount);
        }
        DB::table('costs')->where('id', $id)->update(['deleted_at' => now()]);
        return response()->json(null, 204);
    }
}
