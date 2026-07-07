<?php
declare(strict_types=1);
namespace App\Domains\Financial\Presentation\Controllers;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Routing\Controller;
use Illuminate\Support\Facades\DB;

final class CashFlowController extends Controller
{
    public function index(Request $request): JsonResponse
    {
        $farmId = $request->query('farm_id');
        $start = $request->query('period_start', now()->startOfMonth()->toDateString());
        $end = $request->query('period_end', now()->toDateString());

        $totalIncome = DB::table('revenues')->whereNull('deleted_at')
            ->where('status', 'received')->whereBetween('revenue_date', [$start, $end])
            ->when($farmId, fn($q) => $q->where('farm_id', $farmId))->sum('amount') ?? 0;
        $totalExpense = DB::table('costs')->whereNull('deleted_at')
            ->where('status', 'paid')->whereBetween('cost_date', [$start, $end])
            ->when($farmId, fn($q) => $q->where('farm_id', $farmId))->sum('amount') ?? 0;

        return response()->json(['data' => [
            'period' => ['start' => $start, 'end' => $end],
            'total_income' => (string) $totalIncome,
            'total_expense' => (string) $totalExpense,
            'closing_balance' => (string) (bcsub((string) $totalIncome, (string) $totalExpense, 4)),
        ]]);
    }
}
