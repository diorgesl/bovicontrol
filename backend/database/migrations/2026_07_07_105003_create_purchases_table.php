<?php
declare(strict_types=1);
use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;
return new class extends Migration {
    public function up(): void {
        Schema::create('purchases', function (Blueprint $table) {
            $table->uuid('id')->primary();
            $table->uuid('supplier_id');
            $table->uuid('farm_id');
            $table->date('purchase_date');
            $table->decimal('total_amount', 19, 4);
            $table->decimal('freight_cost', 19, 4)->default(0);
            $table->string('status', 50)->default('completed');
            $table->string('document_number', 100)->nullable();
            $table->text('notes')->nullable();
            $table->jsonb('attachments')->default('[]');
            $table->timestampTz('created_at')->useCurrent();
            $table->timestampTz('updated_at')->useCurrent();
            $table->softDeletes('deleted_at');
            $table->uuid('created_by');
            $table->foreign('supplier_id')->references('id')->on('suppliers');
            $table->foreign('farm_id')->references('id')->on('farms');
            $table->index('supplier_id'); $table->index('farm_id'); $table->index('purchase_date');
        });
    }
    public function down(): void { Schema::dropIfExists('purchases'); }
};
