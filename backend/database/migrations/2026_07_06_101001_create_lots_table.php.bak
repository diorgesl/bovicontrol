<?php
declare(strict_types=1);
use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;
return new class extends Migration {
    public function up(): void {
        Schema::create('lots', function (Blueprint $table) {
            $table->uuid('id')->primary();
            $table->uuid('farm_id');
            $table->string('code', 50);
            $table->string('description', 255)->nullable();
            $table->string('category', 50);
            $table->string('purpose', 50)->default('fattening');
            $table->integer('quantity')->default(0);
            $table->date('start_date');
            $table->date('expected_end_date')->nullable();
            $table->date('end_date')->nullable();
            $table->string('status', 50)->default('active');
            $table->decimal('avg_weight_kg', 10, 3)->nullable();
            $table->decimal('avg_weight_arroba', 10, 3)->nullable();
            $table->decimal('total_weight_kg', 12, 3)->nullable();
            $table->decimal('initial_avg_weight', 10, 3)->nullable();
            $table->decimal('gmd_kg', 8, 3)->nullable();
            $table->integer('days_in_feedlot')->nullable();
            $table->decimal('capital_invested', 19, 4)->default(0);
            $table->decimal('total_costs', 19, 4)->default(0);
            $table->decimal('total_revenues', 19, 4)->default(0);
            $table->decimal('expected_profit', 19, 4)->nullable();
            $table->decimal('roi_percent', 8, 4)->nullable();
            $table->text('notes')->nullable();
            $table->jsonb('settings')->default('{}');
            $table->timestampTz('created_at')->useCurrent();
            $table->timestampTz('updated_at')->useCurrent();
            $table->softDeletes('deleted_at');
            $table->uuid('created_by');
            $table->foreign('farm_id')->references('id')->on('farms');
            $table->index('farm_id'); $table->index('status'); $table->index('category');
            $table->unique(['farm_id', 'code']);
        });
    }
    public function down(): void { Schema::dropIfExists('lots'); }
};
