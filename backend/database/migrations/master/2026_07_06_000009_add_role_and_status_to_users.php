<?php

declare(strict_types=1);

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::connection('master')->table('users', function ($table) {
            $table->string('role', 50)->default('operator');
            $table->boolean('is_active')->default(true);
            $table->uuid('created_by')->nullable();
        });
    }

    public function down(): void
    {
        Schema::connection('master')->table('users', function ($table) {
            $table->dropColumn(['role', 'is_active', 'created_by']);
        });
    }
};
