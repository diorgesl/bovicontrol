<?php
declare(strict_types=1);
namespace App\Domains\Commercial\Presentation\Controllers;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Routing\Controller;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;

final class SaleController extends Controller
{
    public function index(Request $request): JsonResponse
    {
        $query = DB::table('sales')->whereNull('deleted_at');
        if ($lotId = $request->query('filter')['lot_id'] ?? null) { $query->where('lot_id', $lotId); }
        $sales = $query->orderBy('sale_date', 'desc')->paginate($request->query('per_page', 20));
        return response()->json(['data' => $sales->items(), 'meta' => ['total' => $sales->total()]]);
    }

    public function store(Request $request): JsonResponse
    {
        $data = $request->validate([
            'lot_id' => ['required', 'uuid'], 'customer_id' => ['required', 'uuid'],
            'farm_id' => ['required', 'uuid'], 'sale_date' => ['required', 'date', 'before_or_equal:today'],
            'price_per_arroba' => ['required', 'numeric', 'min:0.01'],
            'items' => ['required', 'array', 'min:1'],
            'items.*.animal_id' => ['required', 'uuid'],
            'items.*.weight_kg' => ['required', 'numeric', 'min:1'],
            'discounts' => ['nullable', 'numeric'], 'commissions' => ['nullable', 'numeric'],
            'taxes' => ['nullable', 'numeric'], 'document_number' => ['nullable', 'string'],
        ]);
        $id = (string) Str::uuid();
        $totalKg = 0; $totalArroba = 0; $grossAmount = 0;
        foreach ($data['items'] as $item) {
            $totalKg += $item['weight_kg'];
            $totalArroba += $item['weight_kg'] / 15;
            $grossAmount += ($item['weight_kg'] / 15) * $data['price_per_arroba'];
        }
        $discounts = $data['discounts'] ?? 0;
        $commissions = $data['commissions'] ?? 0;
        $taxes = $data['taxes'] ?? 0;
        $netAmount = bcsub(bcadd((string) $grossAmount, '0', 4), bcadd(bcadd((string) $discounts, (string) $commissions, 4), (string) $taxes, 4), 4);

        DB::table('sales')->insert([
            'id' => $id, 'lot_id' => $data['lot_id'], 'customer_id' => $data['customer_id'],
            'farm_id' => $data['farm_id'], 'sale_date' => $data['sale_date'],
            'quantity' => count($data['items']),
            'total_weight_kg' => round($totalKg, 3), 'total_weight_arroba' => round($totalArroba, 3),
            'price_per_arroba' => $data['price_per_arroba'], 'gross_amount' => round($grossAmount, 4),
            'discounts' => $discounts, 'commissions' => $commissions, 'taxes' => $taxes,
            'net_amount' => $netAmount, 'document_number' => $data['document_number'] ?? null,
            'created_at' => now(), 'updated_at' => now(), 'created_by' => $request->user()?->id ?? 'system',
        ]);

        foreach ($data['items'] as $item) {
            DB::table('animals')->where('id', $item['animal_id'])->update([
                'status' => 'sold', 'exit_date' => $data['sale_date'], 'exit_reason' => 'sold',
                'sale_price' => round(($item['weight_kg'] / 15) * $data['price_per_arroba'], 4),
                'updated_at' => now(),
            ]);
        }
        DB::table('lots')->where('id', $data['lot_id'])->decrement('quantity', count($data['items']));
        DB::table('lots')->where('id', $data['lot_id'])->increment('total_revenues', $netAmount);

        return response()->json(['data' => DB::table('sales')->where('id', $id)->first()], 201);
    }

    public function show(string $id): JsonResponse
    {
        $sale = DB::table('sales')->where('id', $id)->whereNull('deleted_at')->first();
        if (! $sale) { return response()->json(['error' => ['code' => 'NOT_FOUND']], 404); }
        return response()->json(['data' => $sale]);
    }
}
