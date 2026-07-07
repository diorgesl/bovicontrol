<?php
declare(strict_types=1);
namespace App\Domains\Analytics\Presentation\Controllers;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Routing\Controller;
use Illuminate\Support\Facades\DB;

final class DashboardController extends Controller
{
    public function kpiSummary(Request $request): JsonResponse
    {
        $farmId = $request->query('farm_id');
        $activeLots = DB::table('lots')->whereNull('deleted_at')->where('status', 'active')
            ->when($farmId, fn($q) => $q->where('farm_id', $farmId))->get();

        $totalAnimals = DB::table('animals')->whereNull('deleted_at')->where('status', 'active')
            ->when($farmId, fn($q) => $q->where('farm_id', $farmId))->count();
        $totalCapital = $activeLots->sum('capital_invested');
        $totalCosts = $activeLots->sum('total_costs');
        $totalRevenues = $activeLots->sum('total_revenues');
        $avgRoi = $activeLots->avg('roi_percent') ?? 0;
        $avgGmd = $activeLots->avg('gmd_kg') ?? 0;
        $avgWeight = $activeLots->avg('avg_weight_kg') ?? 0;

        return response()->json(['data' => [
            'widget_type' => 'kpi_summary',
            'indicators' => [
                'active_lots' => $activeLots->count(),
                'total_animals' => $totalAnimals,
                'capital_invested' => (string) $totalCapital,
                'total_costs' => (string) $totalCosts,
                'total_revenues' => (string) $totalRevenues,
                'net_position' => (string) bcsub((string) $totalRevenues, (string) $totalCosts, 4),
                'avg_roi_percent' => round($avgRoi, 2),
                'avg_gmd_kg' => round($avgGmd, 3),
                'avg_weight_kg' => round($avgWeight, 1),
            ],
        ]]);
    }
}
