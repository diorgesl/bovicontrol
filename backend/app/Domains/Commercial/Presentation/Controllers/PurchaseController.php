<?php
declare(strict_types=1);
namespace App\Domains\Commercial\Presentation\Controllers;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Routing\Controller;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;

final class PurchaseController extends Controller
{
    public function index(Request $request): JsonResponse
    {
        $query = DB::table('purchases')->whereNull('deleted_at');
        if ($sid = $request->query('filter')['supplier_id'] ?? null) { $query->where('supplier_id', $sid); }
        $purchases = $query->orderBy('purchase_date', 'desc')->paginate(20);
        return response()->json(['data' => $purchases->items(), 'meta' => ['total' => $purchases->total()]]);
    }

    public function store(Request $request): JsonResponse
    {
        $data = $request->validate([
            'supplier_id' => ['required', 'uuid'], 'farm_id' => ['required', 'uuid'],
            'purchase_date' => ['required', 'date', 'before_or_equal:today'],
            'freight_cost' => ['nullable', 'numeric'],
            'document_number' => ['nullable', 'string'],
            'items' => ['required', 'array', 'min:1'],
            'items.*.description' => ['required', 'string', 'max:255'],
            'items.*.quantity' => ['required', 'integer', 'min:1'],
            'items.*.unit_price' => ['required', 'numeric', 'min:0'],
            'items.*.total_price' => ['required', 'numeric', 'min:0'],
            'items.*.category' => ['nullable', 'string'],
            'notes' => ['nullable', 'string'],
        ]);
        $totalAmount = array_sum(array_column($data['items'], 'total_price'));
        $id = (string) Str::uuid();
        DB::table('purchases')->insert([
            'id' => $id, 'supplier_id' => $data['supplier_id'], 'farm_id' => $data['farm_id'],
            'purchase_date' => $data['purchase_date'],
            'total_amount' => $totalAmount + ($data['freight_cost'] ?? 0),
            'freight_cost' => $data['freight_cost'] ?? 0,
            'document_number' => $data['document_number'] ?? null,
            'notes' => $data['notes'] ?? null,
            'created_at' => now(), 'updated_at' => now(), 'created_by' => $request->user()?->id ?? 'system',
        ]);
        foreach ($data['items'] as $item) {
            DB::table('purchase_items')->insert([
                'id' => (string) Str::uuid(), 'purchase_id' => $id,
                'description' => $item['description'], 'quantity' => $item['quantity'],
                'unit_price' => $item['unit_price'], 'total_price' => $item['total_price'],
                'category' => $item['category'] ?? null, 'created_at' => now(),
            ]);
        }
        return response()->json(['data' => DB::table('purchases')->where('id', $id)->first()], 201);
    }

    public function show(string $id): JsonResponse
    {
        $purchase = DB::table('purchases')->where('id', $id)->whereNull('deleted_at')->first();
        if (! $purchase) { return response()->json(['error' => ['code' => 'NOT_FOUND']], 404); }
        $items = DB::table('purchase_items')->where('purchase_id', $id)->whereNull('deleted_at')->get();
        return response()->json(['data' => array_merge((array) $purchase, ['items' => $items])]);
    }
}
