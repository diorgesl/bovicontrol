#!/bin/bash
set -e
BASE="/Users/diorgera/Projetos/bovicontrol/backend"

# === USER CONTROLLER ===
mkdir -p "$BASE/app/Domains/Identity/Presentation/Controllers"

cat > "$BASE/app/Domains/Identity/Presentation/Controllers/UserController.php" << 'PHPEOF'
<?php
declare(strict_types=1);
namespace App\Domains\Identity\Presentation\Controllers;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Routing\Controller;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;

final class UserController extends Controller
{
    public function index(Request $request): JsonResponse
    {
        $query = DB::table('users')->whereNull('deleted_at');
        if ($role = $request->query('filter')['role'] ?? null) { $query->where('role', $role); }
        $users = $query->orderBy('name')->paginate($request->query('per_page', 20));
        return response()->json(['data' => $users->items(), 'meta' => [
            'total' => $users->total(), 'per_page' => $users->perPage(),
            'current_page' => $users->currentPage(), 'has_more' => $users->hasMorePages(),
        ]]);
    }

    public function store(Request $request): JsonResponse
    {
        $data = $request->validate([
            'name' => ['required', 'string', 'max:255'],
            'email' => ['required', 'email', 'max:255'],
            'phone' => ['nullable', 'string', 'max:30'],
            'role' => ['required', 'string', 'in:tenant_admin,manager,operator,viewer'],
            'send_invite' => ['boolean'],
        ]);
        $id = (string) Str::uuid();
        $tenantId = $request->get('tenant_id');
        DB::table('users')->insert([
            'id' => $id, 'name' => $data['name'], 'email' => $data['email'],
            'phone' => $data['phone'] ?? null, 'role' => $data['role'],
            'password' => bcrypt(Str::random(16)), 'is_active' => true,
            'created_at' => now(), 'updated_at' => now(), 'created_by' => $request->user()?->id,
        ]);
        DB::table('tenant_user')->insert([
            'tenant_id' => $tenantId, 'user_id' => $id, 'role' => $data['role'],
            'invited_at' => ($data['send_invite'] ?? false) ? now() : null,
            'created_at' => now(),
        ]);
        return response()->json(['data' => ['id' => $id, 'name' => $data['name'], 'email' => $data['email'], 'role' => $data['role']]], 201);
    }

    public function show(string $id): JsonResponse
    {
        $user = DB::table('users')->where('id', $id)->whereNull('deleted_at')->first();
        if (! $user) { return response()->json(['error' => ['code' => 'NOT_FOUND', 'message' => 'User not found']], 404); }
        return response()->json(['data' => $user]);
    }

    public function update(Request $request, string $id): JsonResponse
    {
        $data = $request->validate([
            'name' => ['string', 'max:255'],
            'phone' => ['nullable', 'string', 'max:30'],
            'role' => ['string', 'in:tenant_admin,manager,operator,viewer'],
            'is_active' => ['boolean'],
        ]);
        $user = DB::table('users')->where('id', $id)->whereNull('deleted_at')->first();
        if (! $user) { return response()->json(['error' => ['code' => 'NOT_FOUND', 'message' => 'User not found']], 404); }
        DB::table('users')->where('id', $id)->update(array_merge($data, ['updated_at' => now()]));
        return response()->json(['data' => DB::table('users')->where('id', $id)->first()]);
    }

    public function destroy(string $id): JsonResponse
    {
        $user = DB::table('users')->where('id', $id)->whereNull('deleted_at')->first();
        if (! $user) { return response()->json(['error' => ['code' => 'NOT_FOUND', 'message' => 'User not found']], 404); }
        DB::table('users')->where('id', $id)->update(['deleted_at' => now(), 'is_active' => false]);
        return response()->json(null, 204);
    }

    public function invite(Request $request): JsonResponse
    {
        $data = $request->validate([
            'email' => ['required', 'email', 'max:255'],
            'name' => ['required', 'string', 'max:255'],
            'role' => ['required', 'string', 'in:tenant_admin,manager,operator,viewer'],
        ]);
        $id = (string) Str::uuid();
        $tenantId = $request->get('tenant_id');
        DB::table('users')->insert([
            'id' => $id, 'name' => $data['name'], 'email' => $data['email'],
            'role' => $data['role'], 'password' => bcrypt(Str::random(16)),
            'created_at' => now(), 'updated_at' => now(), 'created_by' => $request->user()?->id,
        ]);
        DB::table('tenant_user')->insert([
            'tenant_id' => $tenantId, 'user_id' => $id, 'role' => $data['role'],
            'invited_at' => now(), 'created_at' => now(),
        ]);
        return response()->json(['data' => ['id' => $id, 'message' => 'Convite enviado com sucesso.']], 201);
    }
}
PHPEOF

# === COMPANY CONTROLLER ===
mkdir -p "$BASE/app/Domains/Administration/Presentation/Controllers"

cat > "$BASE/app/Domains/Administration/Presentation/Controllers/CompanyController.php" << 'PHPEOF'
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
PHPEOF

# === FARM CONTROLLER ===
cat > "$BASE/app/Domains/Administration/Presentation/Controllers/FarmController.php" << 'PHPEOF'
<?php
declare(strict_types=1);
namespace App\Domains\Administration\Presentation\Controllers;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Routing\Controller;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;

final class FarmController extends Controller
{
    public function index(Request $request): JsonResponse
    {
        $query = DB::table('farms')->whereNull('deleted_at');
        if ($companyId = $request->query('filter')['company_id'] ?? null) { $query->where('company_id', $companyId); }
        if ($status = $request->query('filter')['status'] ?? null) { $query->where('status', $status); }
        $farms = $query->orderBy('name')->paginate($request->query('per_page', 20));
        return response()->json(['data' => $farms->items(), 'meta' => [
            'total' => $farms->total(), 'per_page' => $farms->perPage(),
            'current_page' => $farms->currentPage(), 'has_more' => $farms->hasMorePages(),
        ]]);
    }

    public function store(Request $request): JsonResponse
    {
        $data = $request->validate([
            'company_id' => ['required', 'uuid'],
            'name' => ['required', 'string', 'max:255'],
            'code' => ['nullable', 'string', 'max:50'],
            'total_area_ha' => ['nullable', 'numeric'],
            'usable_area_ha' => ['nullable', 'numeric'],
            'capacity' => ['nullable', 'integer'],
            'address' => ['nullable', 'array'],
            'coordinates' => ['nullable', 'array'],
        ]);
        $id = (string) Str::uuid();
        DB::table('farms')->insert([
            'id' => $id, 'company_id' => $data['company_id'], 'name' => $data['name'],
            'code' => $data['code'] ?? null, 'total_area_ha' => $data['total_area_ha'] ?? null,
            'usable_area_ha' => $data['usable_area_ha'] ?? null, 'capacity' => $data['capacity'] ?? null,
            'address' => json_encode($data['address'] ?? []), 'coordinates' => json_encode($data['coordinates'] ?? []),
            'status' => 'active', 'created_at' => now(), 'updated_at' => now(), 'created_by' => $request->user()?->id,
        ]);
        return response()->json(['data' => DB::table('farms')->where('id', $id)->first()], 201);
    }

    public function show(string $id): JsonResponse
    {
        $farm = DB::table('farms')->where('id', $id)->whereNull('deleted_at')->first();
        if (! $farm) { return response()->json(['error' => ['code' => 'NOT_FOUND', 'message' => 'Farm not found']], 404); }
        return response()->json(['data' => $farm]);
    }

    public function update(Request $request, string $id): JsonResponse
    {
        $data = $request->validate([
            'name' => ['string', 'max:255'], 'code' => ['nullable', 'string', 'max:50'],
            'total_area_ha' => ['nullable', 'numeric'], 'usable_area_ha' => ['nullable', 'numeric'],
            'capacity' => ['nullable', 'integer'], 'address' => ['nullable', 'array'],
            'coordinates' => ['nullable', 'array'], 'status' => ['string', 'in:active,inactive,leased'],
        ]);
        $farm = DB::table('farms')->where('id', $id)->whereNull('deleted_at')->first();
        if (! $farm) { return response()->json(['error' => ['code' => 'NOT_FOUND', 'message' => 'Farm not found']], 404); }
        foreach (['address', 'coordinates'] as $jsonField) {
            if (isset($data[$jsonField])) { $data[$jsonField] = json_encode($data[$jsonField]); }
        }
        DB::table('farms')->where('id', $id)->update(array_merge($data, ['updated_at' => now()]));
        return response()->json(['data' => DB::table('farms')->where('id', $id)->first()]);
    }

    public function destroy(string $id): JsonResponse
    {
        $farm = DB::table('farms')->where('id', $id)->whereNull('deleted_at')->first();
        if (! $farm) { return response()->json(['error' => ['code' => 'NOT_FOUND', 'message' => 'Farm not found']], 404); }
        $activeLots = DB::table('lots')->where('farm_id', $id)->where('status', 'active')->whereNull('deleted_at')->exists();
        if ($activeLots) { return response()->json(['error' => ['code' => 'HAS_ACTIVE_LOTS', 'message' => 'Cannot delete farm with active lots']], 409); }
        DB::table('farms')->where('id', $id)->update(['deleted_at' => now()]);
        return response()->json(null, 204);
    }
}
PHPEOF

echo "Sprint 2 controllers created."
