<?php
declare(strict_types=1);
namespace App\Domains\Livestock\Presentation\Controllers;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Routing\Controller;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;

final class MortalityController extends Controller
{
    public function store(Request $request): JsonResponse
    {
        $data = $request->validate([
            'animal_id' => ['required', 'uuid'], 'lot_id' => ['required', 'uuid'],
            'death_date' => ['required', 'date', 'before_or_equal:today'],
            'cause' => ['required', 'string', 'max:100'],
            'cause_detail' => ['nullable', 'string'],
            'weight_at_death' => ['nullable', 'numeric'],
            'notes' => ['nullable', 'string'],
        ]);
        $animal = DB::table('animals')->where('id', $data['animal_id'])->whereNull('deleted_at')->first();
        if (! $animal) { return response()->json(['error' => ['code' => 'NOT_FOUND']], 404); }

        $financialLoss = '0';
        if ($animal->purchase_cost) {
            $lotCosts = DB::table('costs')->where('lot_id', $data['lot_id'])->whereNull('deleted_at')->sum('amount');
            $totalAnimals = DB::table('animals')->where('lot_id', $data['lot_id'])->where('status', 'active')->whereNull('deleted_at')->count();
            $ratedCost = $totalAnimals > 0 ? bcdiv((string) $lotCosts, (string) $totalAnimals, 4) : '0';
            $financialLoss = bcadd($animal->purchase_cost, $ratedCost, 4);
        }

        $id = (string) Str::uuid();
        DB::table('mortality_records')->insert([
            'id' => $id, 'animal_id' => $data['animal_id'], 'lot_id' => $data['lot_id'],
            'death_date' => $data['death_date'], 'cause' => $data['cause'],
            'cause_detail' => $data['cause_detail'] ?? null,
            'weight_at_death' => $data['weight_at_death'] ?? null,
            'financial_loss' => $financialLoss,
            'notes' => $data['notes'] ?? null,
            'created_at' => now(), 'created_by' => $request->user()?->id ?? 'system',
        ]);
        DB::table('animals')->where('id', $data['animal_id'])->update(['status' => 'died', 'exit_date' => $data['death_date'], 'exit_reason' => 'died', 'updated_at' => now()]);
        DB::table('lots')->where('id', $data['lot_id'])->decrement('quantity');

        return response()->json(['data' => DB::table('mortality_records')->where('id', $id)->first()], 201);
    }
}
