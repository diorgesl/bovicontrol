<?php
declare(strict_types=1);
use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;
return new class extends Migration {
    public function up(): void {
        Schema::create('costs', function (Blueprint $table) {
            $table->uuid('id')->primary();
            $table->uuid('lot_id')->nullable();
            $table->uuid('farm_id')->nullable();
            $table->uuid('category_id');
            $table->string('description', 255);
            $table->decimal('amount', 19, 4);
            $table->date('cost_date');
            $table->date('due_date')->nullable();
            $table->date('payment_date')->nullable();
            $table->string('status', 50)->default('pending');
            $table->string('payment_method', 50)->nullable();
            $table->uuid('supplier_id')->nullable();
            $table->string('document_number', 100)->nullable();
            $table->boolean('is_recurring')->default(false);
            $table->jsonb('recurring_rule')->nullable();
            $table->text('notes')->nullable();
            $table->jsonb('attachments')->default('[]');
            $table->timestampTz('created_at')->useCurrent();
            $table->timestampTz('updated_at')->useCurrent();
            $table->softDeletes('deleted_at');
            $table->uuid('created_by');
            $table->foreign('category_id')->references('id')->on('categories');
            $table->index('lot_id'); $table->index('farm_id'); $table->index('cost_date');
            $table->index('status'); $table->index('due_date');
        });
    }
    public function down(): void { Schema::dropIfExists('costs'); }
};
