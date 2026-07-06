<?php
declare(strict_types=1);
namespace App\Domains\Identity\Application\UseCases;
use App\Domains\Identity\Application\DTOs\LoginDTO;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Str;
final class LoginUseCase
{
    public function execute(LoginDTO $dto): array
    {
        $tenant = DB::connection('master')
            ->table('tenants')
            ->where('slug', $dto->tenantSlug)
            ->where('status', 'active')
            ->first();
        if (! $tenant) { throw new \RuntimeException('Tenant not found or inactive.', 403); }
        $user = DB::connection('master')
            ->table('users')
            ->where('email', $dto->email)
            ->first();
        if (! $user || ! Hash::check($dto->password, $user->password)) {
            throw new \RuntimeException('Invalid credentials.', 401);
        }
        $tenantUser = DB::connection('master')
            ->table('tenant_user')
            ->where('tenant_id', $tenant->id)
            ->where('user_id', $user->id)
            ->first();
        if (! $tenantUser) { throw new \RuntimeException('User not associated with this tenant.', 403); }
        $accessToken = $this->createAccessToken($user, $tenant, $tenantUser);
        $refreshToken = Str::random(64);
        DB::connection('master')->table('users')->where('id', $user->id)->update([
            'last_login_at' => now(),
            'remember_token' => $refreshToken,
        ]);
        return [
            'access_token' => $accessToken,
            'refresh_token' => $refreshToken,
            'token_type' => 'Bearer',
            'expires_in' => 900,
            'user' => ['id' => $user->id, 'name' => $user->name, 'email' => $user->email, 'role' => $tenantUser->role,
                'tenant' => ['id' => $tenant->id, 'name' => $tenant->name, 'slug' => $tenant->slug]],
        ];
    }
    private function createAccessToken(object $user, object $tenant, object $tenantUser): string
    {
        $payload = ['sub' => $user->id, 'tenant' => $tenant->id, 'role' => $tenantUser->role,
            'iat' => now()->timestamp, 'exp' => now()->addMinutes(15)->timestamp, 'jti' => (string) Str::uuid()];
        return base64_encode(json_encode($payload));
    }
}
