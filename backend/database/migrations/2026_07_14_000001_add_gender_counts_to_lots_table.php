<?php
declare(strict_types=1);
use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;
return new class extends Migration {
    public function up(): void {
        Schema::table('lots', function (Blueprint $table) {
            $table->integer('females_count')->default(0)->after('quantity');
            $table->integer('males_count')->default(0)->after('females_count');
        });
    }
    public function down(): void {
        Schema::table('lots', function (Blueprint $table) {
            $table->dropColumn(['females_count', 'males_count']);
        });
    }
};
