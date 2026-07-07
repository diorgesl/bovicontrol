<?php
declare(strict_types=1);
namespace App\Domains\Livestock\Presentation\Controllers;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Routing\Controller;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;

final class MovementController extends Controller
{
    public function store(Request $request): JsonResponse
    {
        $data = $request->validate([
            'animal_id' => ['required', 'uuid'],
            'from_lot_id' => ['required_without:to_lot_id', 'uuid'],
            'to_lot_id' => ['required', 'uuid'],
            'from_farm_id' => ['nullable', 'uuid'],
            'to_farm_id' => ['required', 'uuid'],
            'movement_type' => ['required', 'string', 'in:transfer,purchase_entry,sale_exit'],
            'movement_date' => ['required', 'date', 'before_or_equal:today'],
            'reason' => ['nullable', 'string', 'max:255'],
        ]);
        $animal = DB::table('animals')->where('id', $data['animal_id'])->whereNull('deleted_at')->where('status', 'active')->first();
        if (! $animal) { return response()->json(['error' => ['code' => 'NOT_FOUND', 'message' => 'Animal not found or not active']], 404); }

        $id = (string) Str::uuid();
        DB::table('movements')->insert(array_merge($data, ['id' => $id, 'created_at' => now(), 'created_by' => $request->user()?->id ?? 'system']));

        if ($data['from_lot_id'] ?? null) {
            DB::table('lots')->where('id', $data['from_lot_id'])->decrement('quantity');
        }
        DB::table('lots')->where('id', $data['to_lot_id'])->increment('quantity');
        DB::table('animals')->where('id', $data['animal_id'])->update([
            'lot_id' => $data['to_lot_id'], 'farm_id' => $data['to_farm_id'],
            'status' => $data['movement_type'] === 'sale_exit' ? 'transferred' : 'active',
            'updated_at' => now(),
        ]);

        return response()->json(['data' => DB::table('movements')->where('id', $id)->first()], 201);
    }
}
