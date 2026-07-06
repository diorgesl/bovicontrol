<?php

declare(strict_types=1);

namespace App\Shared\Infrastructure\Middleware;

use Closure;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Config;
use Illuminate\Support\Facades\DB;

final class TenantMiddleware
{
    public function handle(Request $request, Closure $next): mixed
    {
        $tenantId = $request->header('X-Tenant-Id');

        if (! $tenantId) {
            return response()->json([
                'error' => [
                    'code' => 'MISSING_TENANT',
                    'message' => 'X-Tenant-Id header is required.',
                ],
            ], 400);
        }

        $tenant = DB::connection('master')
            ->table('tenants')
            ->where('id', $tenantId)
            ->where('status', 'active')
            ->first();

        if (! $tenant) {
            return response()->json([
                'error' => [
                    'code' => 'TENANT_NOT_FOUND',
                    'message' => 'Tenant not found or inactive.',
                ],
            ], 404);
        }

        Config::set('database.connections.tenant', [
            'driver' => 'pgsql',
            'host' => $tenant->db_host,
            'port' => $tenant->db_port,
            'database' => $tenant->db_name,
            'username' => $tenant->db_name,
            'password' => Config::get('database.connections.master.password'),
            'prefix' => '',
            'schema' => 'public',
        ]);

        $request->merge(['tenant_id' => $tenantId]);

        return $next($request);
    }
}
