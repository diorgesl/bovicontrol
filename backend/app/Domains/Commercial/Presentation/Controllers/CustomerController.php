<?php
declare(strict_types=1);
namespace App\Domains\Commercial\Presentation\Controllers;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Routing\Controller;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;

final class CustomerController extends Controller
{
    public function index(Request $request): JsonResponse
    {
        $query = DB::table('customers')->whereNull('deleted_at');
        if ($type = $request->query('filter')['customer_type'] ?? null) { $query->where('customer_type', $type); }
        $customers = $query->orderBy('name')->paginate($request->query('per_page', 20));
        return response()->json(['data' => $customers->items(), 'meta' => ['total' => $customers->total()]]);
    }
    public function store(Request $request): JsonResponse
    {
        $data = $request->validate([
            'name' => ['required', 'string', 'max:255'],
            'document' => ['nullable', 'string', 'max:18'],
            'email' => ['nullable', 'email'], 'phone' => ['nullable', 'string'],
            'customer_type' => ['nullable', 'string', 'in:slaughterhouse,broker,other'],
        ]);
        $id = (string) Str::uuid();
        DB::table('customers')->insert(array_merge($data, ['id' => $id, 'created_at' => now(), 'updated_at' => now(), 'created_by' => $request->user()?->id ?? 'system']));
        return response()->json(['data' => DB::table('customers')->where('id', $id)->first()], 201);
    }
    public function show(string $id): JsonResponse
    {
        $c = DB::table('customers')->where('id', $id)->whereNull('deleted_at')->first();
        if (! $c) { return response()->json(['error' => ['code' => 'NOT_FOUND']], 404); }
        return response()->json(['data' => $c]);
    }
    public function destroy(string $id): JsonResponse
    {
        DB::table('customers')->where('id', $id)->whereNull('deleted_at')->update(['deleted_at' => now()]);
        return response()->json(null, 204);
    }
}
