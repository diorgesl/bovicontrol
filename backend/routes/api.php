<?php

declare(strict_types=1);

use App\Domains\Identity\Presentation\Controllers\AuthController;
use App\Shared\Infrastructure\Middleware\TenantMiddleware;
use Illuminate\Support\Facades\Route;

Route::prefix('v1')->group(function () {
    Route::post('auth/login', [AuthController::class, 'login']);
    Route::post('auth/refresh', [AuthController::class, 'refresh']);
    Route::post('auth/logout', [AuthController::class, 'logout'])->middleware('auth:sanctum');

    Route::middleware(['auth:sanctum', TenantMiddleware::class])->group(function () {
        // Protected tenant-scoped routes will go here
    });
});
