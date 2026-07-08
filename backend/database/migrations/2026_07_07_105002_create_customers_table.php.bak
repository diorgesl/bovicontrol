<?php
declare(strict_types=1);
use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;
return new class extends Migration {
    public function up(): void {
        Schema::create('customers', function (Blueprint $table) {
            $table->uuid('id')->primary();
            $table->string('name', 255);
            $table->string('document', 18)->nullable();
            $table->string('email', 255)->nullable();
            $table->string('phone', 30)->nullable();
            $table->string('contact_name', 255)->nullable();
            $table->jsonb('address')->nullable();
            $table->string('customer_type', 50)->default('slaughterhouse');
            $table->text('notes')->nullable();
            $table->boolean('is_active')->default(true);
            $table->timestampTz('created_at')->useCurrent();
            $table->timestampTz('updated_at')->useCurrent();
            $table->softDeletes('deleted_at');
            $table->uuid('created_by');
        });
    }
    public function down(): void { Schema::dropIfExists('customers'); }
};
