<?php
declare(strict_types=1);
namespace App\Domains\Financial\Presentation\Controllers;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Routing\Controller;
use Illuminate\Support\Facades\DB;

final class AccountsReceivableController extends Controller
{
    public function index(Request $request): JsonResponse
    {
        $status = $request->query('filter')['status'] ?? 'pending,overdue';
        $statuses = explode(',', $status);
        $receivables = DB::table('revenues')->whereNull('deleted_at')->whereNull('received_date')->whereIn('status', $statuses)
            ->orderBy('expected_date')->paginate(20);

        $totalPending = DB::table('revenues')->whereNull('deleted_at')->whereNull('received_date')->sum('amount');

        return response()->json([
            'data' => $receivables->items(),
            'meta' => ['total' => $receivables->total()],
            'aggregations' => ['total_pending' => (string) ($totalPending ?? 0)],
        ]);
    }
}
