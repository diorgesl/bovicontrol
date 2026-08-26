<?php
declare(strict_types=1);
use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;
return new class extends Migration {
    public function up(): void {
        Schema::table('farms', function (Blueprint $table) {
            $table->string('area_type', 20)->default('owned')->after('capacity');
            $table->string('lessor_name', 255)->nullable()->after('area_type');
            $table->string('lessor_phone', 20)->nullable()->after('lessor_name');
            $table->string('payment_type', 20)->nullable()->after('lessor_phone');
            $table->decimal('payment_value', 19, 4)->nullable()->after('payment_type');
        });
    }
    public function down(): void {
        Schema::table('farms', function (Blueprint $table) {
            $table->dropColumn(['area_type', 'lessor_name', 'lessor_phone', 'payment_type', 'payment_value']);
        });
    }
};
