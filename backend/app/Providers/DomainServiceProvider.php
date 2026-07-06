<?php

declare(strict_types=1);

namespace App\Providers;

use Illuminate\Support\ServiceProvider;

final class DomainServiceProvider extends ServiceProvider
{
    public function register(): void
    {
        // Identity repositories
        // Financial repositories
        // Livestock repositories
        // Will be bound as domains are implemented
    }

    public function boot(): void
    {
        // Register event handlers per domain
    }
}
