<?php
declare(strict_types=1);
namespace App\Domains\Livestock\Presentation\Controllers;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Routing\Controller;
use Illuminate\Support\Facades\DB;

final class LotCloseController extends Controller
{
    public function __invoke(Request $request, string $id): JsonResponse
    {
        $lot = DB::table('lots')->where('id', $id)->whereNull('deleted_at')->first();
        if (! $lot) { return response()->json(['error' => ['code' => 'NOT_FOUND']], 404); }
        if ($lot->status !== 'active') { return response()->json(['error' => ['code' => 'LOT_NOT_ACTIVE']], 409); }

        $pendingAnimals = DB::table('animals')
            ->where('lot_id', $id)->whereNull('deleted_at')
            ->whereIn('status', ['active'])->count();

        if ($pendingAnimals > 0) {
            return response()->json([
                'error' => ['code' => 'PENDING_ANIMALS', 'message' => "Lote possui {$pendingAnimals} animais ativos. Todos devem ser vendidos, transferidos ou registrados como mortos antes de encerrar."],
            ], 409);
        }

        DB::table('lots')->where('id', $id)->update([
            'status' => 'closed', 'end_date' => $request->input('end_date', now()->toDateString()),
            'updated_at' => now(),
        ]);

        return response()->json(['data' => DB::table('lots')->where('id', $id)->first()]);
    }
}
