<?php
declare(strict_types=1);
use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;
return new class extends Migration {
    public function up(): void {
        Schema::create('health_records', function (Blueprint $table) {
            $table->uuid('id')->primary();
            $table->uuid('animal_id');
            $table->uuid('lot_id')->nullable();
            $table->string('record_type', 50);
            $table->string('description', 255);
            $table->string('product', 255)->nullable();
            $table->string('dosage', 100)->nullable();
            $table->string('administered_by', 255)->nullable();
            $table->date('administered_at');
            $table->date('next_dose_at')->nullable();
            $table->decimal('cost', 19, 4)->nullable();
            $table->text('notes')->nullable();
            $table->timestampTz('created_at')->useCurrent();
            $table->timestampTz('updated_at')->useCurrent();
            $table->softDeletes('deleted_at');
            $table->uuid('created_by');
            $table->foreign('animal_id')->references('id')->on('animals');
            $table->index('animal_id'); $table->index('lot_id'); $table->index('record_type');
        });
    }
    public function down(): void { Schema::dropIfExists('health_records'); }
};
