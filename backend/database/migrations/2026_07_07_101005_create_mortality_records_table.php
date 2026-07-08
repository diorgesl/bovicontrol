<?php
declare(strict_types=1);
use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;
return new class extends Migration {
    public function up(): void {
        Schema::create('mortality_records', function (Blueprint $table) {
            $table->uuid('id')->primary();
            $table->uuid('animal_id');
            $table->uuid('lot_id');
            $table->date('death_date');
            $table->string('cause', 100);
            $table->text('cause_detail')->nullable();
            $table->decimal('weight_at_death', 10, 3)->nullable();
            $table->decimal('financial_loss', 19, 4)->nullable();
            $table->text('notes')->nullable();
            $table->timestampTz('created_at')->useCurrent();
            $table->softDeletes('deleted_at');
            $table->uuid('created_by');
            $table->foreign('animal_id')->references('id')->on('animals');
            $table->foreign('lot_id')->references('id')->on('lots');
            $table->index('lot_id');
        });
    }
    public function down(): void { Schema::dropIfExists('mortality_records'); }
};
