<?php
declare(strict_types=1);
namespace App\Domains\Commercial\Presentation\Controllers;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Routing\Controller;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;

final class SupplierController extends Controller
{
    public function index(Request $request): JsonResponse
    {
        $query = DB::table('suppliers')->whereNull('deleted_at');
        if ($cat = $request->query('filter')['category'] ?? null) { $query->where('category', $cat); }
        $suppliers = $query->orderBy('name')->paginate($request->query('per_page', 20));
        return response()->json(['data' => $suppliers->items(), 'meta' => ['total' => $suppliers->total()]]);
    }
    public function store(Request $request): JsonResponse
    {
        $data = $request->validate([
            'name' => ['required', 'string', 'max:255'],
            'document' => ['nullable', 'string', 'max:18'],
            'email' => ['nullable', 'email', 'max:255'],
            'phone' => ['nullable', 'string', 'max:30'],
            'contact_name' => ['nullable', 'string', 'max:255'],
            'category' => ['nullable', 'string', 'in:animal_supplier,feed_supplier,vet,other'],
        ]);
        $id = (string) Str::uuid();
        DB::table('suppliers')->insert(array_merge($data, ['id' => $id, 'created_at' => now(), 'updated_at' => now(), 'created_by' => $request->user()?->id ?? 'system']));
        return response()->json(['data' => DB::table('suppliers')->where('id', $id)->first()], 201);
    }
    public function show(string $id): JsonResponse
    {
        $s = DB::table('suppliers')->where('id', $id)->whereNull('deleted_at')->first();
        if (! $s) { return response()->json(['error' => ['code' => 'NOT_FOUND']], 404); }
        return response()->json(['data' => $s]);
    }
    public function update(Request $request, string $id): JsonResponse
    {
        $s = DB::table('suppliers')->where('id', $id)->whereNull('deleted_at')->first();
        if (! $s) { return response()->json(['error' => ['code' => 'NOT_FOUND']], 404); }
        $data = $request->validate(['name' => ['string', 'max:255'], 'email' => ['nullable', 'email'], 'phone' => ['nullable', 'string'], 'category' => ['nullable', 'string']]);
        DB::table('suppliers')->where('id', $id)->update(array_merge($data, ['updated_at' => now()]));
        return response()->json(['data' => DB::table('suppliers')->where('id', $id)->first()]);
    }
    public function destroy(string $id): JsonResponse
    {
        DB::table('suppliers')->where('id', $id)->whereNull('deleted_at')->update(['deleted_at' => now()]);
        return response()->json(null, 204);
    }
}
