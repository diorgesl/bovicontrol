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
            'area_type' => ['string', 'in:owned,leased'],
            'lessor_name' => ['nullable', 'string', 'max:255', 'required_if:area_type,leased'],
            'lessor_phone' => ['nullable', 'string', 'max:20'],
            'payment_type' => ['nullable', 'string', 'in:monthly,per_animal', 'required_if:area_type,leased'],
            'payment_value' => ['nullable', 'numeric', 'min:0', 'required_if:area_type,leased'],
            'address' => ['nullable', 'array'],
            'coordinates' => ['nullable', 'array'],
        ]);
        $id = (string) Str::uuid();
        DB::table('farms')->insert([
            'id' => $id, 'company_id' => $data['company_id'], 'name' => $data['name'],
            'code' => $data['code'] ?? null, 'total_area_ha' => $data['total_area_ha'] ?? null,
            'usable_area_ha' => $data['usable_area_ha'] ?? null, 'capacity' => $data['capacity'] ?? null,
            'area_type' => $data['area_type'] ?? 'owned',
            'lessor_name' => $data['lessor_name'] ?? null,
            'lessor_phone' => $data['lessor_phone'] ?? null,
            'payment_type' => $data['payment_type'] ?? null,
            'payment_value' => $data['payment_value'] ?? null,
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
            'area_type' => ['string', 'in:owned,leased'],
            'lessor_name' => ['nullable', 'string', 'max:255'],
            'lessor_phone' => ['nullable', 'string', 'max:20'],
            'payment_type' => ['nullable', 'string', 'in:monthly,per_animal'],
            'payment_value' => ['nullable', 'numeric', 'min:0'],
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
