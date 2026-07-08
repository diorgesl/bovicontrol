<?php
declare(strict_types=1);
use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;
return new class extends Migration {
    public function up(): void {
        Schema::create('sale_items', function (Blueprint $table) {
            $table->uuid('id')->primary();
            $table->uuid('sale_id');
            $table->uuid('animal_id');
            $table->decimal('weight_kg', 10, 3);
            $table->decimal('weight_arroba', 10, 3);
            $table->decimal('price_amount', 19, 4);
            $table->timestampTz('created_at')->useCurrent();
            $table->foreign('sale_id')->references('id')->on('sales');
            $table->foreign('animal_id')->references('id')->on('animals');
            $table->index('sale_id'); $table->index('animal_id');
        });
    }
    public function down(): void { Schema::dropIfExists('sale_items'); }
};
