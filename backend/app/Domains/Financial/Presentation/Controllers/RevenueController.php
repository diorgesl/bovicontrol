<?php

declare(strict_types=1);

namespace App\Domains\Financial\Presentation\Controllers;

use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Routing\Controller;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;

final class RevenueController extends Controller
{
    public function index(Request $request): JsonResponse
    {
        $query = DB::table('revenues')->whereNull('deleted_at');
        if ($lotId = $request->query('filter')['lot_id'] ?? null) { $query->where('lot_id', $lotId); }
        if ($status = $request->query('filter')['status'] ?? null) { $query->where('status', $status); }
        $revenues = $query->orderBy('revenue_date', 'desc')->paginate($request->query('per_page', 20));
        $totalAmount = DB::table('revenues')->whereNull('deleted_at')->sum('amount');

        return response()->json([
            'data' => $revenues->items(),
            'meta' => ['total' => $revenues->total(), 'per_page' => $revenues->perPage(), 'current_page' => $revenues->currentPage(), 'has_more' => $revenues->hasMorePages()],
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
            'revenue_date' => ['required', 'date', 'before_or_equal:today'],
            'expected_date' => ['nullable', 'date'],
            'customer_id' => ['nullable', 'uuid'],
            'payment_method' => ['nullable', 'string', 'in:pix,bank_transfer,cash,credit'],
            'document_number' => ['nullable', 'string', 'max:100'],
        ]);
        $id = (string) Str::uuid();
        DB::table('revenues')->insert([
            'id' => $id, 'lot_id' => $data['lot_id'] ?? null, 'farm_id' => $data['farm_id'] ?? null,
            'category_id' => $data['category_id'], 'description' => $data['description'],
            'amount' => $data['amount'], 'revenue_date' => $data['revenue_date'],
            'expected_date' => $data['expected_date'] ?? null,
            'customer_id' => $data['customer_id'] ?? null,
            'payment_method' => $data['payment_method'] ?? null,
            'document_number' => $data['document_number'] ?? null,
            'status' => 'pending',
            'created_at' => now(), 'updated_at' => now(), 'created_by' => $request->user()?->id ?? 'system',
        ]);

        return response()->json(['data' => DB::table('revenues')->where('id', $id)->first()], 201);
    }

    public function show(string $id): JsonResponse
    {
        $revenue = DB::table('revenues')->where('id', $id)->whereNull('deleted_at')->first();
        if (! $revenue) { return response()->json(['error' => ['code' => 'NOT_FOUND', 'message' => 'Revenue not found']], 404); }

        return response()->json(['data' => $revenue]);
    }
}
