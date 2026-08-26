<?php
declare(strict_types=1);
use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;
return new class extends Migration {
    public function up(): void {
        Schema::create('inputs', function (Blueprint $table) {
            $table->uuid('id')->primary();
            $table->uuid('farm_id');
            $table->uuid('lot_id')->nullable();
            $table->string('name', 255);
            $table->string('type', 50); // vaccine, supplement, medicine, other
            $table->text('description')->nullable();
            $table->date('applied_date');
            $table->decimal('quantity', 10, 3)->nullable();
            $table->string('unit', 20)->nullable(); // ml, g, dose, etc
            $table->decimal('cost', 19, 4)->nullable();
            $table->text('notes')->nullable();
            $table->timestampTz('created_at')->useCurrent();
            $table->timestampTz('updated_at')->useCurrent();
            $table->softDeletes('deleted_at');
            $table->uuid('created_by');
            $table->foreign('farm_id')->references('id')->on('farms');
            $table->foreign('lot_id')->references('id')->on('lots');
            $table->index('farm_id'); $table->index('lot_id'); $table->index('type');
        });
    }
    public function down(): void { Schema::dropIfExists('inputs'); }
};
