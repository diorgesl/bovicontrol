<?php
declare(strict_types=1);
use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;
return new class extends Migration {
    public function up(): void {
        Schema::create('farms', function (Blueprint $table) {
            $table->uuid('id')->primary();
            $table->uuid('company_id');
            $table->string('name', 255);
            $table->string('code', 50)->nullable();
            $table->decimal('total_area_ha', 10, 2)->nullable();
            $table->decimal('usable_area_ha', 10, 2)->nullable();
            $table->integer('capacity')->nullable();
            $table->jsonb('address')->nullable();
            $table->jsonb('coordinates')->nullable();
            $table->string('status', 50)->default('active');
            $table->jsonb('settings')->default('{}');
            $table->timestampTz('created_at')->useCurrent();
            $table->timestampTz('updated_at')->useCurrent();
            $table->softDeletes('deleted_at');
            $table->uuid('created_by');
            $table->foreign('company_id')->references('id')->on('companies');
            $table->index('company_id');
            $table->index('status');
            $table->unique(['company_id', 'code']);
        });
    }
    public function down(): void { Schema::dropIfExists('farms'); }
};
