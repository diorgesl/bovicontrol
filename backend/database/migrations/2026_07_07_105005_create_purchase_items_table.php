<?php
declare(strict_types=1);
use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;
return new class extends Migration {
    public function up(): void {
        Schema::create('purchase_items', function (Blueprint $table) {
            $table->uuid('id')->primary();
            $table->uuid('purchase_id');
            $table->uuid('animal_id')->nullable();
            $table->string('description', 255);
            $table->integer('quantity')->default(1);
            $table->decimal('unit_price', 19, 4);
            $table->decimal('total_price', 19, 4);
            $table->string('category', 50)->nullable();
            $table->timestampTz('created_at')->useCurrent();
            $table->softDeletes('deleted_at');
            $table->foreign('purchase_id')->references('id')->on('purchases');
            $table->index('purchase_id');
        });
    }
    public function down(): void { Schema::dropIfExists('purchase_items'); }
};
