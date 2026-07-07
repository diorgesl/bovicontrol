<?php
declare(strict_types=1);
use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;
return new class extends Migration {
    public function up(): void {
        Schema::create('sales', function (Blueprint $table) {
            $table->uuid('id')->primary();
            $table->uuid('lot_id');
            $table->uuid('customer_id');
            $table->uuid('farm_id');
            $table->date('sale_date');
            $table->integer('quantity');
            $table->decimal('total_weight_kg', 12, 3);
            $table->decimal('total_weight_arroba', 12, 3);
            $table->decimal('price_per_arroba', 19, 4);
            $table->decimal('gross_amount', 19, 4);
            $table->decimal('discounts', 19, 4)->default(0);
            $table->decimal('bonuses', 19, 4)->default(0);
            $table->decimal('commissions', 19, 4)->default(0);
            $table->decimal('taxes', 19, 4)->default(0);
            $table->decimal('net_amount', 19, 4);
            $table->decimal('profit_loss', 19, 4)->nullable();
            $table->string('status', 50)->default('completed');
            $table->string('document_number', 100)->nullable();
            $table->text('notes')->nullable();
            $table->jsonb('attachments')->default('[]');
            $table->timestampTz('created_at')->useCurrent();
            $table->timestampTz('updated_at')->useCurrent();
            $table->softDeletes('deleted_at');
            $table->uuid('created_by');
            $table->foreign('lot_id')->references('id')->on('lots');
            $table->foreign('customer_id')->references('id')->on('customers');
            $table->foreign('farm_id')->references('id')->on('farms');
            $table->index('lot_id'); $table->index('customer_id'); $table->index('farm_id');
            $table->index('sale_date');
        });
    }
    public function down(): void { Schema::dropIfExists('sales'); }
};
