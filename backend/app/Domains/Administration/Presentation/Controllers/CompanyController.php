<?php
declare(strict_types=1);
namespace App\Domains\Administration\Presentation\Controllers;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Routing\Controller;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;

final class CompanyController extends Controller
{
    public function index(Request $request): JsonResponse
    {
        $companies = DB::table('companies')->whereNull('deleted_at')
            ->orderBy('name')->paginate($request->query('per_page', 20));
        return response()->json(['data' => $companies->items(), 'meta' => [
            'total' => $companies->total(), 'per_page' => $companies->perPage(),
            'current_page' => $companies->currentPage(), 'has_more' => $companies->hasMorePages(),
        ]]);
    }

    public function store(Request $request): JsonResponse
    {
        $data = $request->validate([
            'name' => ['required', 'string', 'max:255'],
            'trading_name' => ['nullable', 'string', 'max:255'],
            'document' => ['nullable', 'string', 'max:18'],
            'email' => ['nullable', 'email', 'max:255'],
            'phone' => ['nullable', 'string', 'max:30'],
            'address' => ['nullable', 'array'],
        ]);
        $id = (string) Str::uuid();
        DB::table('companies')->insert([
            'id' => $id, 'name' => $data['name'], 'trading_name' => $data['trading_name'] ?? null,
            'document' => $data['document'] ?? null, 'email' => $data['email'] ?? null,
            'phone' => $data['phone'] ?? null, 'address' => json_encode($data['address'] ?? []),
            'created_at' => now(), 'updated_at' => now(), 'created_by' => $request->user()?->id,
        ]);
        return response()->json(['data' => DB::table('companies')->where('id', $id)->first()], 201);
    }

    public function show(string $id): JsonResponse
    {
        $company = DB::table('companies')->where('id', $id)->whereNull('deleted_at')->first();
        if (! $company) { return response()->json(['error' => ['code' => 'NOT_FOUND', 'message' => 'Company not found']], 404); }
        return response()->json(['data' => $company]);
    }

    public function update(Request $request, string $id): JsonResponse
    {
        $data = $request->validate([
            'name' => ['string', 'max:255'], 'trading_name' => ['nullable', 'string', 'max:255'],
            'document' => ['nullable', 'string', 'max:18'], 'email' => ['nullable', 'email', 'max:255'],
            'phone' => ['nullable', 'string', 'max:30'], 'address' => ['nullable', 'array'],
        ]);
        $company = DB::table('companies')->where('id', $id)->whereNull('deleted_at')->first();
        if (! $company) { return response()->json(['error' => ['code' => 'NOT_FOUND', 'message' => 'Company not found']], 404); }
        if (isset($data['address'])) { $data['address'] = json_encode($data['address']); }
        DB::table('companies')->where('id', $id)->update(array_merge($data, ['updated_at' => now()]));
        return response()->json(['data' => DB::table('companies')->where('id', $id)->first()]);
    }

    public function destroy(string $id): JsonResponse
    {
        $company = DB::table('companies')->where('id', $id)->whereNull('deleted_at')->first();
        if (! $company) { return response()->json(['error' => ['code' => 'NOT_FOUND', 'message' => 'Company not found']], 404); }
        DB::table('companies')->where('id', $id)->update(['deleted_at' => now()]);
        return response()->json(null, 204);
    }
}
