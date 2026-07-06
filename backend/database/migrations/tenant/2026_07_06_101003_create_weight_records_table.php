<?php
declare(strict_types=1);
use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;
return new class extends Migration {
    public function up(): void {
        Schema::create('weight_records', function (Blueprint $table) {
            $table->uuid('id')->primary();
            $table->uuid('animal_id');
            $table->uuid('lot_id');
            $table->uuid('farm_id');
            $table->decimal('weight_kg', 10, 3);
            $table->decimal('weight_arroba', 10, 3);
            $table->date('weighed_at');
            $table->integer('days_since_last')->nullable();
            $table->decimal('weight_gain_kg', 10, 3)->nullable();
            $table->decimal('gmd_kg', 8, 3)->nullable();
            $table->string('method', 50)->default('manual');
            $table->text('notes')->nullable();
            $table->timestampTz('created_at')->useCurrent();
            $table->timestampTz('updated_at')->useCurrent();
            $table->softDeletes('deleted_at');
            $table->uuid('created_by');
            $table->foreign('animal_id')->references('id')->on('animals');
            $table->foreign('lot_id')->references('id')->on('lots');
            $table->index(['animal_id', 'weighed_at']);
            $table->index('lot_id');
        });
    }
    public function down(): void { Schema::dropIfExists('weight_records'); }
};
