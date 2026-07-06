<?php

declare(strict_types=1);

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::connection('master')->table('users', function ($table) {
            $table->rememberToken()->nullable();
        });
    }

    public function down(): void
    {
        Schema::connection('master')->table('users', function ($table) {
            $table->dropRememberToken();
        });
    }
};
