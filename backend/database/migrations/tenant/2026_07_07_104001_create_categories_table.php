<?php
declare(strict_types=1);
use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;
return new class extends Migration {
    public function up(): void {
        Schema::create('categories', function (Blueprint $table) {
            $table->uuid('id')->primary();
            $table->uuid('parent_id')->nullable();
            $table->string('name', 100);
            $table->string('type', 20); // cost, revenue, both
            $table->boolean('is_system')->default(false);
            $table->string('icon', 50)->nullable();
            $table->string('color', 7)->nullable();
            $table->timestampTz('created_at')->useCurrent();
            $table->timestampTz('updated_at')->useCurrent();
            $table->softDeletes('deleted_at');
            $table->uuid('created_by');
            $table->foreign('parent_id')->references('id')->on('categories');
        });
    }
    public function down(): void { Schema::dropIfExists('categories'); }
};
