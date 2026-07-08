<?php
declare(strict_types=1);
use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;
return new class extends Migration {
    public function up(): void {
        Schema::create('animals', function (Blueprint $table) {
            $table->uuid('id')->primary();
            $table->uuid('lot_id');
            $table->uuid('farm_id');
            $table->string('tag', 50);
            $table->string('rfid', 100)->nullable();
            $table->string('sex', 10);
            $table->string('breed', 100)->nullable();
            $table->string('category', 50);
            $table->date('birth_date')->nullable();
            $table->string('origin', 50)->nullable();
            $table->uuid('supplier_id')->nullable();
            $table->uuid('purchase_id')->nullable();
            $table->decimal('initial_weight_kg', 10, 3);
            $table->decimal('current_weight_kg', 10, 3)->nullable();
            $table->decimal('current_weight_arroba', 10, 3)->nullable();
            $table->date('entry_date');
            $table->date('purchase_date')->nullable();
            $table->date('last_weight_date')->nullable();
            $table->date('exit_date')->nullable();
            $table->string('status', 50)->default('active');
            $table->string('exit_reason', 50)->nullable();
            $table->decimal('purchase_cost', 19, 4)->nullable();
            $table->decimal('sale_price', 19, 4)->nullable();
            $table->text('notes')->nullable();
            $table->jsonb('metadata')->default('{}');
            $table->timestampTz('created_at')->useCurrent();
            $table->timestampTz('updated_at')->useCurrent();
            $table->softDeletes('deleted_at');
            $table->uuid('created_by');
            $table->foreign('lot_id')->references('id')->on('lots');
            $table->foreign('farm_id')->references('id')->on('farms');
            $table->index('lot_id'); $table->index('farm_id'); $table->index('status');
            $table->unique(['lot_id', 'tag']);
        });
    }
    public function down(): void { Schema::dropIfExists('animals'); }
};
