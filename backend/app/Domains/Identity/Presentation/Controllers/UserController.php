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
    private function master()
    {
        return DB::connection('master');
    }

    public function index(Request $request): JsonResponse
    {
        $query = $this->master()->table('users')->whereNull('deleted_at');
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
        $this->master()->table('users')->insert([
            'id' => $id, 'name' => $data['name'], 'email' => $data['email'],
            'phone' => $data['phone'] ?? null, 'role' => $data['role'],
            'password' => bcrypt(Str::random(16)), 'is_active' => true,
            'created_at' => now(), 'updated_at' => now(), 'created_by' => $request->user()?->id,
        ]);
        $this->master()->table('tenant_user')->insert([
            'tenant_id' => $tenantId, 'user_id' => $id, 'role' => $data['role'],
            'invited_at' => ($data['send_invite'] ?? false) ? now() : null,
            'created_at' => now(),
        ]);
        return response()->json(['data' => ['id' => $id, 'name' => $data['name'], 'email' => $data['email'], 'role' => $data['role']]], 201);
    }

    public function show(string $id): JsonResponse
    {
        $user = $this->master()->table('users')->where('id', $id)->whereNull('deleted_at')->first();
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
        $user = $this->master()->table('users')->where('id', $id)->whereNull('deleted_at')->first();
        if (! $user) { return response()->json(['error' => ['code' => 'NOT_FOUND', 'message' => 'User not found']], 404); }
        $this->master()->table('users')->where('id', $id)->update(array_merge($data, ['updated_at' => now()]));
        return response()->json(['data' => $this->master()->table('users')->where('id', $id)->first()]);
    }

    public function destroy(string $id): JsonResponse
    {
        $user = $this->master()->table('users')->where('id', $id)->whereNull('deleted_at')->first();
        if (! $user) { return response()->json(['error' => ['code' => 'NOT_FOUND', 'message' => 'User not found']], 404); }
        $this->master()->table('users')->where('id', $id)->update(['deleted_at' => now(), 'is_active' => false]);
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
        $this->master()->table('users')->insert([
            'id' => $id, 'name' => $data['name'], 'email' => $data['email'],
            'role' => $data['role'], 'password' => bcrypt(Str::random(16)),
            'created_at' => now(), 'updated_at' => now(), 'created_by' => $request->user()?->id,
        ]);
        $this->master()->table('tenant_user')->insert([
            'tenant_id' => $tenantId, 'user_id' => $id, 'role' => $data['role'],
            'invited_at' => now(), 'created_at' => now(),
        ]);
        return response()->json(['data' => ['id' => $id, 'message' => 'Convite enviado com sucesso.']], 201);
    }
}
