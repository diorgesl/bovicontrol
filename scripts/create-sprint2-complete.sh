#!/bin/bash
set -e
BASE="/Users/diorgera/Projetos/bovicontrol/backend"

# === M3: LIVESTOCK MIGRATIONS ===
mkdir -p "$BASE/database/migrations/tenant"

cat > "$BASE/database/migrations/tenant/2026_07_06_101001_create_lots_table.php" << 'PHPEOF'
<?php
declare(strict_types=1);
use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;
return new class extends Migration {
    public function up(): void {
        Schema::create('lots', function (Blueprint $table) {
            $table->uuid('id')->primary();
            $table->uuid('farm_id');
            $table->string('code', 50);
            $table->string('description', 255)->nullable();
            $table->string('category', 50);
            $table->string('purpose', 50)->default('fattening');
            $table->integer('quantity')->default(0);
            $table->date('start_date');
            $table->date('expected_end_date')->nullable();
            $table->date('end_date')->nullable();
            $table->string('status', 50)->default('active');
            $table->decimal('avg_weight_kg', 10, 3)->nullable();
            $table->decimal('avg_weight_arroba', 10, 3)->nullable();
            $table->decimal('total_weight_kg', 12, 3)->nullable();
            $table->decimal('initial_avg_weight', 10, 3)->nullable();
            $table->decimal('gmd_kg', 8, 3)->nullable();
            $table->integer('days_in_feedlot')->nullable();
            $table->decimal('capital_invested', 19, 4)->default(0);
            $table->decimal('total_costs', 19, 4)->default(0);
            $table->decimal('total_revenues', 19, 4)->default(0);
            $table->decimal('expected_profit', 19, 4)->nullable();
            $table->decimal('roi_percent', 8, 4)->nullable();
            $table->text('notes')->nullable();
            $table->jsonb('settings')->default('{}');
            $table->timestampTz('created_at')->useCurrent();
            $table->timestampTz('updated_at')->useCurrent();
            $table->softDeletes('deleted_at');
            $table->uuid('created_by');
            $table->foreign('farm_id')->references('id')->on('farms');
            $table->index('farm_id'); $table->index('status'); $table->index('category');
            $table->unique(['farm_id', 'code']);
        });
    }
    public function down(): void { Schema::dropIfExists('lots'); }
};
PHPEOF

cat > "$BASE/database/migrations/tenant/2026_07_06_101002_create_animals_table.php" << 'PHPEOF'
<?php
declare(strict_types=1);
use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;
return new class extends Migration {
    public function up(): void {
        Schema::create('animals', function (Blueprint $table) {
            $table->uuid('id')->primary();
            $table->uuid('lot_id');
            $table->uuid('farm_id');
            $table->string('tag', 50);
            $table->string('rfid', 100)->nullable();
            $table->string('sex', 10);
            $table->string('breed', 100)->nullable();
            $table->string('category', 50);
            $table->date('birth_date')->nullable();
            $table->string('origin', 50)->nullable();
            $table->uuid('supplier_id')->nullable();
            $table->uuid('purchase_id')->nullable();
            $table->decimal('initial_weight_kg', 10, 3);
            $table->decimal('current_weight_kg', 10, 3)->nullable();
            $table->decimal('current_weight_arroba', 10, 3)->nullable();
            $table->date('entry_date');
            $table->date('purchase_date')->nullable();
            $table->date('last_weight_date')->nullable();
            $table->date('exit_date')->nullable();
            $table->string('status', 50)->default('active');
            $table->string('exit_reason', 50)->nullable();
            $table->decimal('purchase_cost', 19, 4)->nullable();
            $table->decimal('sale_price', 19, 4)->nullable();
            $table->text('notes')->nullable();
            $table->jsonb('metadata')->default('{}');
            $table->timestampTz('created_at')->useCurrent();
            $table->timestampTz('updated_at')->useCurrent();
            $table->softDeletes('deleted_at');
            $table->uuid('created_by');
            $table->foreign('lot_id')->references('id')->on('lots');
            $table->foreign('farm_id')->references('id')->on('farms');
            $table->index('lot_id'); $table->index('farm_id'); $table->index('status');
            $table->unique(['lot_id', 'tag']);
        });
    }
    public function down(): void { Schema::dropIfExists('animals'); }
};
PHPEOF

cat > "$BASE/database/migrations/tenant/2026_07_06_101003_create_weight_records_table.php" << 'PHPEOF'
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
PHPEOF

# === M3: LOT CONTROLLER ===
mkdir -p "$BASE/app/Domains/Livestock/Presentation/Controllers"

cat > "$BASE/app/Domains/Livestock/Presentation/Controllers/LotController.php" << 'PHPEOF'
<?php
declare(strict_types=1);
namespace App\Domains\Livestock\Presentation\Controllers;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Routing\Controller;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;

final class LotController extends Controller
{
    public function index(Request $request): JsonResponse
    {
        $query = DB::table('lots')->whereNull('deleted_at');
        if ($farmId = $request->query('filter')['farm_id'] ?? null) { $query->where('farm_id', $farmId); }
        if ($status = $request->query('filter')['status'] ?? null) { $query->where('status', $status); }
        $lots = $query->orderBy('start_date', 'desc')->paginate($request->query('per_page', 20));
        return response()->json(['data' => $lots->items(), 'meta' => [
            'total' => $lots->total(), 'per_page' => $lots->perPage(),
            'current_page' => $lots->currentPage(), 'has_more' => $lots->hasMorePages(),
        ]]);
    }

    public function store(Request $request): JsonResponse
    {
        $data = $request->validate([
            'farm_id' => ['required', 'uuid'],
            'code' => ['required', 'string', 'max:50'],
            'description' => ['nullable', 'string', 'max:255'],
            'category' => ['required', 'string', 'in:purchase,rearing,fattening,finishing'],
            'purpose' => ['string', 'in:fattening,breeding,rearing'],
            'start_date' => ['required', 'date', 'before_or_equal:today'],
            'expected_end_date' => ['nullable', 'date', 'after:start_date'],
            'notes' => ['nullable', 'string'],
        ]);
        $id = (string) Str::uuid();
        DB::table('lots')->insert([
            'id' => $id, 'farm_id' => $data['farm_id'], 'code' => $data['code'],
            'description' => $data['description'] ?? null,
            'category' => $data['category'], 'purpose' => $data['purpose'] ?? 'fattening',
            'start_date' => $data['start_date'],
            'expected_end_date' => $data['expected_end_date'] ?? null,
            'notes' => $data['notes'] ?? null,
            'status' => 'active', 'quantity' => 0,
            'capital_invested' => 0, 'total_costs' => 0, 'total_revenues' => 0,
            'created_at' => now(), 'updated_at' => now(), 'created_by' => $request->user()?->id ?? 'system',
        ]);
        return response()->json(['data' => DB::table('lots')->where('id', $id)->first()], 201);
    }

    public function show(string $id): JsonResponse
    {
        $lot = DB::table('lots')->where('id', $id)->whereNull('deleted_at')->first();
        if (! $lot) { return response()->json(['error' => ['code' => 'NOT_FOUND', 'message' => 'Lot not found']], 404); }
        return response()->json(['data' => $lot]);
    }

    public function update(Request $request, string $id): JsonResponse
    {
        $lot = DB::table('lots')->where('id', $id)->whereNull('deleted_at')->first();
        if (! $lot) { return response()->json(['error' => ['code' => 'NOT_FOUND', 'message' => 'Lot not found']], 404); }
        if ($lot->status !== 'active') {
            return response()->json(['error' => ['code' => 'LOT_CLOSED', 'message' => 'Cannot update a closed lot']], 409);
        }
        $data = $request->validate([
            'description' => ['nullable', 'string', 'max:255'],
            'expected_end_date' => ['nullable', 'date'],
            'notes' => ['nullable', 'string'],
        ]);
        DB::table('lots')->where('id', $id)->update(array_merge($data, ['updated_at' => now()]));
        return response()->json(['data' => DB::table('lots')->where('id', $id)->first()]);
    }

    public function destroy(string $id): JsonResponse
    {
        $lot = DB::table('lots')->where('id', $id)->whereNull('deleted_at')->first();
        if (! $lot) { return response()->json(['error' => ['code' => 'NOT_FOUND', 'message' => 'Lot not found']], 404); }
        $hasAnimals = DB::table('animals')->where('lot_id', $id)->whereNull('deleted_at')->exists();
        if ($hasAnimals) { return response()->json(['error' => ['code' => 'HAS_ANIMALS', 'message' => 'Cannot delete lot with animals']], 409); }
        DB::table('lots')->where('id', $id)->update(['deleted_at' => now()]);
        return response()->json(null, 204);
    }
}
PHPEOF

# === M3: ANIMAL CONTROLLER ===
cat > "$BASE/app/Domains/Livestock/Presentation/Controllers/AnimalController.php" << 'PHPEOF'
<?php
declare(strict_types=1);
namespace App\Domains\Livestock\Presentation\Controllers;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Routing\Controller;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;

final class AnimalController extends Controller
{
    public function index(Request $request): JsonResponse
    {
        $query = DB::table('animals')->whereNull('deleted_at');
        if ($lotId = $request->query('filter')['lot_id'] ?? null) { $query->where('lot_id', $lotId); }
        if ($status = $request->query('filter')['status'] ?? null) { $query->where('status', $status); }
        $animals = $query->orderBy('tag')->paginate(min((int) $request->query('per_page', 50), 100));
        return response()->json(['data' => $animals->items(), 'meta' => [
            'total' => $animals->total(), 'per_page' => $animals->perPage(),
            'current_page' => $animals->currentPage(), 'has_more' => $animals->hasMorePages(),
        ]]);
    }

    public function store(Request $request): JsonResponse
    {
        $data = $request->validate([
            'lot_id' => ['required', 'uuid'], 'farm_id' => ['required', 'uuid'],
            'tag' => ['required', 'string', 'max:50'],
            'rfid' => ['nullable', 'string', 'max:100'],
            'sex' => ['required', 'string', 'in:male,female'],
            'breed' => ['nullable', 'string', 'max:100'],
            'category' => ['required', 'string', 'in:calf,yearling,adult'],
            'origin' => ['nullable', 'string', 'in:purchased,born_on_farm,transferred'],
            'supplier_id' => ['nullable', 'uuid'],
            'initial_weight_kg' => ['required', 'numeric', 'min:1'],
            'entry_date' => ['required', 'date', 'before_or_equal:today'],
            'purchase_cost' => ['nullable', 'numeric'],
            'notes' => ['nullable', 'string'],
        ]);
        $id = (string) Str::uuid();
        DB::table('animals')->insert([
            'id' => $id, 'lot_id' => $data['lot_id'], 'farm_id' => $data['farm_id'],
            'tag' => $data['tag'], 'rfid' => $data['rfid'] ?? null,
            'sex' => $data['sex'], 'breed' => $data['breed'] ?? null, 'category' => $data['category'],
            'origin' => $data['origin'] ?? 'purchased', 'supplier_id' => $data['supplier_id'] ?? null,
            'initial_weight_kg' => $data['initial_weight_kg'],
            'current_weight_kg' => $data['initial_weight_kg'],
            'current_weight_arroba' => bcdiv((string) $data['initial_weight_kg'], '15', 3),
            'entry_date' => $data['entry_date'],
            'purchase_cost' => $data['purchase_cost'] ?? null,
            'status' => 'active',
            'created_at' => now(), 'updated_at' => now(), 'created_by' => $request->user()?->id ?? 'system',
        ]);
        DB::table('lots')->where('id', $data['lot_id'])->increment('quantity');
        return response()->json(['data' => DB::table('animals')->where('id', $id)->first()], 201);
    }

    public function show(string $id): JsonResponse
    {
        $animal = DB::table('animals')->where('id', $id)->whereNull('deleted_at')->first();
        if (! $animal) { return response()->json(['error' => ['code' => 'NOT_FOUND', 'message' => 'Animal not found']], 404); }
        return response()->json(['data' => $animal]);
    }

    public function destroy(string $id): JsonResponse
    {
        $animal = DB::table('animals')->where('id', $id)->whereNull('deleted_at')->first();
        if (! $animal) { return response()->json(['error' => ['code' => 'NOT_FOUND', 'message' => 'Animal not found']], 404); }
        DB::table('animals')->where('id', $id)->update(['deleted_at' => now()]);
        DB::table('lots')->where('id', $animal->lot_id)->decrement('quantity');
        return response()->json(null, 204);
    }
}
PHPEOF

# === M3: WEIGHT CONTROLLER ===
cat > "$BASE/app/Domains/Livestock/Presentation/Controllers/WeightController.php" << 'PHPEOF'
<?php
declare(strict_types=1);
namespace App\Domains\Livestock\Presentation\Controllers;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Routing\Controller;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;

final class WeightController extends Controller
{
    public function index(Request $request, string $animalId): JsonResponse
    {
        $weights = DB::table('weight_records')
            ->where('animal_id', $animalId)->whereNull('deleted_at')
            ->orderBy('weighed_at', 'desc')->paginate(30);
        return response()->json(['data' => $weights->items(), 'meta' => ['total' => $weights->total()]]);
    }

    public function store(Request $request, string $animalId): JsonResponse
    {
        $data = $request->validate([
            'weight_kg' => ['required', 'numeric', 'min:1'],
            'weighed_at' => ['required', 'date', 'before_or_equal:today'],
            'method' => ['nullable', 'string', 'in:manual,scale,rfid_scale'],
            'notes' => ['nullable', 'string'],
        ]);
        $animal = DB::table('animals')->where('id', $animalId)->whereNull('deleted_at')->first();
        if (! $animal) { return response()->json(['error' => ['code' => 'NOT_FOUND', 'message' => 'Animal not found']], 404); }
        $prevWeight = DB::table('weight_records')->where('animal_id', $animalId)->whereNull('deleted_at')->orderBy('weighed_at', 'desc')->first();
        $daysSinceLast = null; $weightGain = null; $gmd = null;
        if ($prevWeight) {
            $daysSinceLast = max(1, (int) strtotime($data['weighed_at']) - strtotime($prevWeight->weighed_at)) / 86400;
            $weightGain = bcsub((string) $data['weight_kg'], $prevWeight->weight_kg, 3);
            $gmd = bcdiv($weightGain, (string) $daysSinceLast, 3);
        }
        $id = (string) Str::uuid();
        DB::table('weight_records')->insert([
            'id' => $id, 'animal_id' => $animalId, 'lot_id' => $animal->lot_id, 'farm_id' => $animal->farm_id,
            'weight_kg' => $data['weight_kg'], 'weight_arroba' => bcdiv((string) $data['weight_kg'], '15', 3),
            'weighed_at' => $data['weighed_at'], 'days_since_last' => $daysSinceLast,
            'weight_gain_kg' => $weightGain, 'gmd_kg' => $gmd,
            'method' => $data['method'] ?? 'manual', 'notes' => $data['notes'] ?? null,
            'created_at' => now(), 'updated_at' => now(), 'created_by' => $request->user()?->id ?? 'system',
        ]);
        DB::table('animals')->where('id', $animalId)->update([
            'current_weight_kg' => $data['weight_kg'],
            'current_weight_arroba' => bcdiv((string) $data['weight_kg'], '15', 3),
            'last_weight_date' => $data['weighed_at'],
            'updated_at' => now(),
        ]);
        // Update lot avg weight
        $avgW = DB::table('animals')->where('lot_id', $animal->lot_id)->where('status', 'active')->whereNull('deleted_at')->avg('current_weight_kg');
        $totalW = DB::table('animals')->where('lot_id', $animal->lot_id)->where('status', 'active')->whereNull('deleted_at')->sum('current_weight_kg');
        if ($avgW) {
            DB::table('lots')->where('id', $animal->lot_id)->update([
                'avg_weight_kg' => round($avgW, 3),
                'total_weight_kg' => round($totalW, 3),
                'avg_weight_arroba' => round($avgW / 15, 3),
                'gmd_kg' => $gmd,
                'updated_at' => now(),
            ]);
        }
        return response()->json(['data' => DB::table('weight_records')->where('id', $id)->first()], 201);
    }
}
PHPEOF

echo "M3 Livestock files created."
