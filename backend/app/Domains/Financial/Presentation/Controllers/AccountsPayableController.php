<?php
declare(strict_types=1);
namespace App\Domains\Financial\Presentation\Controllers;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Routing\Controller;
use Illuminate\Support\Facades\DB;

final class AccountsPayableController extends Controller
{
    public function index(Request $request): JsonResponse
    {
        $status = $request->query('filter')['status'] ?? 'pending,overdue';
        $statuses = explode(',', $status);
        $payables = DB::table('costs')->whereNull('deleted_at')->whereNull('payment_date')->whereIn('status', $statuses)
            ->orderBy('due_date')->paginate(20);

        $totalPending = DB::table('costs')->whereNull('deleted_at')->whereNull('payment_date')->where('status', 'pending')->sum('amount');
        $totalOverdue = DB::table('costs')->whereNull('deleted_at')->whereNull('payment_date')->where('status', 'overdue')->sum('amount');

        return response()->json([
            'data' => $payables->items(),
            'meta' => ['total' => $payables->total()],
            'aggregations' => [
                'total_pending' => (string) ($totalPending ?? 0),
                'total_overdue' => (string) ($totalOverdue ?? 0),
            ],
        ]);
    }
}
