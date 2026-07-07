<?php
declare(strict_types=1);
use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;
return new class extends Migration {
    public function up(): void {
        Schema::create('movements', function (Blueprint $table) {
            $table->uuid('id')->primary();
            $table->uuid('animal_id');
            $table->uuid('from_lot_id')->nullable();
            $table->uuid('to_lot_id');
            $table->uuid('from_farm_id')->nullable();
            $table->uuid('to_farm_id');
            $table->string('movement_type', 50);
            $table->date('movement_date');
            $table->string('reason', 255)->nullable();
            $table->text('notes')->nullable();
            $table->timestampTz('created_at')->useCurrent();
            $table->softDeletes('deleted_at');
            $table->uuid('created_by');
            $table->foreign('animal_id')->references('id')->on('animals');
            $table->index('animal_id'); $table->index('movement_date');
        });
    }
    public function down(): void { Schema::dropIfExists('movements'); }
};
