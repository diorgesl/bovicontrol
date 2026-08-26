<?php

declare(strict_types=1);

use App\Domains\Identity\Presentation\Controllers\AuthController;
use App\Shared\Infrastructure\Middleware\TenantMiddleware;
use Illuminate\Support\Facades\Route;

Route::prefix('v1')->group(function () {
    // Public auth routes
    Route::post('auth/login', [AuthController::class, 'login']);
    Route::post('auth/refresh', [AuthController::class, 'refresh']);
    Route::post('auth/forgot-password', [AuthController::class, 'forgotPassword']);
    Route::post('auth/reset-password', [AuthController::class, 'resetPassword']);

    // Auth routes (token-based, no session)
    Route::post('auth/logout', [AuthController::class, 'logout']);

    Route::middleware([\App\Shared\Infrastructure\Middleware\JwtAuthMiddleware::class, TenantMiddleware::class])->group(function () {
        // User management
        Route::apiResource('users', \App\Domains\Identity\Presentation\Controllers\UserController::class)
            ->except(['store']);
        Route::post('users', [\App\Domains\Identity\Presentation\Controllers\UserController::class, 'store']);
        Route::post('users/invite', [\App\Domains\Identity\Presentation\Controllers\UserController::class, 'invite']);

        // Administration
        Route::apiResource('companies', \App\Domains\Administration\Presentation\Controllers\CompanyController::class);
        Route::apiResource('farms', \App\Domains\Administration\Presentation\Controllers\FarmController::class);

        // Livestock
        Route::apiResource('lots', \App\Domains\Livestock\Presentation\Controllers\LotController::class);
        Route::post('lots/{id}/close', \App\Domains\Livestock\Presentation\Controllers\LotCloseController::class);
        Route::apiResource('animals', \App\Domains\Livestock\Presentation\Controllers\AnimalController::class);
        Route::post('animals/bulk', [\App\Domains\Livestock\Presentation\Controllers\AnimalController::class, 'bulk']);
        Route::get('animals/{animalId}/weights', [\App\Domains\Livestock\Presentation\Controllers\WeightController::class, 'index']);
        Route::post('animals/{animalId}/weights', [\App\Domains\Livestock\Presentation\Controllers\WeightController::class, 'store']);
        Route::post('weights/bulk', [\App\Domains\Livestock\Presentation\Controllers\WeightController::class, 'bulk']);
        Route::apiResource('health-records', \App\Domains\Livestock\Presentation\Controllers\HealthController::class)->only(['index', 'store']);
        Route::post('mortality-records', [\App\Domains\Livestock\Presentation\Controllers\MortalityController::class, 'store']);
        Route::post('movements', [\App\Domains\Livestock\Presentation\Controllers\MovementController::class, 'store']);
        Route::apiResource('inputs', \App\Domains\Livestock\Presentation\Controllers\InputController::class);

        // Financial
        Route::apiResource('categories', \App\Domains\Financial\Presentation\Controllers\CategoryController::class);
        Route::apiResource('costs', \App\Domains\Financial\Presentation\Controllers\CostController::class);
        Route::post('costs/{id}/pay', [\App\Domains\Financial\Presentation\Controllers\CostController::class, 'pay']);
        Route::apiResource('revenues', \App\Domains\Financial\Presentation\Controllers\RevenueController::class);
        Route::get('accounts-payable', [\App\Domains\Financial\Presentation\Controllers\AccountsPayableController::class, 'index']);
        Route::get('accounts-receivable', [\App\Domains\Financial\Presentation\Controllers\AccountsReceivableController::class, 'index']);
        Route::get('cash-flow', [\App\Domains\Financial\Presentation\Controllers\CashFlowController::class, 'index']);

        // Commercial
        Route::apiResource('suppliers', \App\Domains\Commercial\Presentation\Controllers\SupplierController::class);
        Route::apiResource('customers', \App\Domains\Commercial\Presentation\Controllers\CustomerController::class);
        Route::apiResource('purchases', \App\Domains\Commercial\Presentation\Controllers\PurchaseController::class)->only(['index', 'store', 'show']);
        Route::apiResource('sales', \App\Domains\Commercial\Presentation\Controllers\SaleController::class)->only(['index', 'store', 'show']);

        // Analytics
        Route::get('dashboard/widgets/kpi-summary', [\App\Domains\Analytics\Presentation\Controllers\DashboardController::class, 'kpiSummary']);
    });
});
