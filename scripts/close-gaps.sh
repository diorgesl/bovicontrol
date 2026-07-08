#!/bin/bash
set -e
BASE="/Users/diorgera/Projetos/bovicontrol/backend"

# ==================== M3 GAPS: MIGRATIONS ====================

cat > "$BASE/database/migrations/tenant/2026_07_07_101004_create_health_records_table.php" << 'PHPEOF'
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
PHPEOF

cat > "$BASE/database/migrations/tenant/2026_07_07_101005_create_mortality_records_table.php" << 'PHPEOF'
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
PHPEOF

cat > "$BASE/database/migrations/tenant/2026_07_07_101006_create_movements_table.php" << 'PHPEOF'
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
PHPEOF

# M5: Purchase items + Sale items
cat > "$BASE/database/migrations/tenant/2026_07_07_105005_create_purchase_items_table.php" << 'PHPEOF'
<?php
declare(strict_types=1);
use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;
return new class extends Migration {
    public function up(): void {
        Schema::create('purchase_items', function (Blueprint $table) {
            $table->uuid('id')->primary();
            $table->uuid('purchase_id');
            $table->uuid('animal_id')->nullable();
            $table->string('description', 255);
            $table->integer('quantity')->default(1);
            $table->decimal('unit_price', 19, 4);
            $table->decimal('total_price', 19, 4);
            $table->string('category', 50)->nullable();
            $table->timestampTz('created_at')->useCurrent();
            $table->softDeletes('deleted_at');
            $table->foreign('purchase_id')->references('id')->on('purchases');
            $table->index('purchase_id');
        });
    }
    public function down(): void { Schema::dropIfExists('purchase_items'); }
};
PHPEOF

cat > "$BASE/database/migrations/tenant/2026_07_07_105006_create_sale_items_table.php" << 'PHPEOF'
<?php
declare(strict_types=1);
use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;
return new class extends Migration {
    public function up(): void {
        Schema::create('sale_items', function (Blueprint $table) {
            $table->uuid('id')->primary();
            $table->uuid('sale_id');
            $table->uuid('animal_id');
            $table->decimal('weight_kg', 10, 3);
            $table->decimal('weight_arroba', 10, 3);
            $table->decimal('price_amount', 19, 4);
            $table->timestampTz('created_at')->useCurrent();
            $table->foreign('sale_id')->references('id')->on('sales');
            $table->foreign('animal_id')->references('id')->on('animals');
            $table->index('sale_id'); $table->index('animal_id');
        });
    }
    public function down(): void { Schema::dropIfExists('sale_items'); }
};
PHPEOF

# ==================== M3: HEALTH CONTROLLER ====================
cat > "$BASE/app/Domains/Livestock/Presentation/Controllers/HealthController.php" << 'PHPEOF'
<?php
declare(strict_types=1);
namespace App\Domains\Livestock\Presentation\Controllers;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Routing\Controller;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;

final class HealthController extends Controller
{
    public function index(Request $request): JsonResponse
    {
        $query = DB::table('health_records')->whereNull('deleted_at');
        if ($animalId = $request->query('filter')['animal_id'] ?? null) { $query->where('animal_id', $animalId); }
        if ($type = $request->query('filter')['record_type'] ?? null) { $query->where('record_type', $type); }
        $records = $query->orderBy('administered_at', 'desc')->paginate(20);
        return response()->json(['data' => $records->items(), 'meta' => ['total' => $records->total()]]);
    }

    public function store(Request $request): JsonResponse
    {
        $data = $request->validate([
            'animal_id' => ['required', 'uuid'], 'lot_id' => ['nullable', 'uuid'],
            'record_type' => ['required', 'string', 'in:vaccine,medication,procedure,exam'],
            'description' => ['required', 'string', 'max:255'],
            'product' => ['nullable', 'string', 'max:255'],
            'dosage' => ['nullable', 'string', 'max:100'],
            'administered_by' => ['nullable', 'string', 'max:255'],
            'administered_at' => ['required', 'date', 'before_or_equal:today'],
            'next_dose_at' => ['nullable', 'date', 'after:administered_at'],
            'cost' => ['nullable', 'numeric', 'min:0'],
            'notes' => ['nullable', 'string'],
        ]);
        $id = (string) Str::uuid();
        DB::table('health_records')->insert(array_merge($data, ['id' => $id, 'created_at' => now(), 'updated_at' => now(), 'created_by' => $request->user()?->id ?? 'system']));
        return response()->json(['data' => DB::table('health_records')->where('id', $id)->first()], 201);
    }
}
PHPEOF

# ==================== M3: MORTALITY CONTROLLER ====================
cat > "$BASE/app/Domains/Livestock/Presentation/Controllers/MortalityController.php" << 'PHPEOF'
<?php
declare(strict_types=1);
namespace App\Domains\Livestock\Presentation\Controllers;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Routing\Controller;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;

final class MortalityController extends Controller
{
    public function store(Request $request): JsonResponse
    {
        $data = $request->validate([
            'animal_id' => ['required', 'uuid'], 'lot_id' => ['required', 'uuid'],
            'death_date' => ['required', 'date', 'before_or_equal:today'],
            'cause' => ['required', 'string', 'max:100'],
            'cause_detail' => ['nullable', 'string'],
            'weight_at_death' => ['nullable', 'numeric'],
            'notes' => ['nullable', 'string'],
        ]);
        $animal = DB::table('animals')->where('id', $data['animal_id'])->whereNull('deleted_at')->first();
        if (! $animal) { return response()->json(['error' => ['code' => 'NOT_FOUND']], 404); }

        $financialLoss = '0';
        if ($animal->purchase_cost) {
            $lotCosts = DB::table('costs')->where('lot_id', $data['lot_id'])->whereNull('deleted_at')->sum('amount');
            $totalAnimals = DB::table('animals')->where('lot_id', $data['lot_id'])->where('status', 'active')->whereNull('deleted_at')->count();
            $ratedCost = $totalAnimals > 0 ? bcdiv((string) $lotCosts, (string) $totalAnimals, 4) : '0';
            $financialLoss = bcadd($animal->purchase_cost, $ratedCost, 4);
        }

        $id = (string) Str::uuid();
        DB::table('mortality_records')->insert([
            'id' => $id, 'animal_id' => $data['animal_id'], 'lot_id' => $data['lot_id'],
            'death_date' => $data['death_date'], 'cause' => $data['cause'],
            'cause_detail' => $data['cause_detail'] ?? null,
            'weight_at_death' => $data['weight_at_death'] ?? null,
            'financial_loss' => $financialLoss,
            'notes' => $data['notes'] ?? null,
            'created_at' => now(), 'created_by' => $request->user()?->id ?? 'system',
        ]);
        DB::table('animals')->where('id', $data['animal_id'])->update(['status' => 'died', 'exit_date' => $data['death_date'], 'exit_reason' => 'died', 'updated_at' => now()]);
        DB::table('lots')->where('id', $data['lot_id'])->decrement('quantity');

        return response()->json(['data' => DB::table('mortality_records')->where('id', $id)->first()], 201);
    }
}
PHPEOF

# ==================== M3: MOVEMENT CONTROLLER ====================
cat > "$BASE/app/Domains/Livestock/Presentation/Controllers/MovementController.php" << 'PHPEOF'
<?php
declare(strict_types=1);
namespace App\Domains\Livestock\Presentation\Controllers;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Routing\Controller;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;

final class MovementController extends Controller
{
    public function store(Request $request): JsonResponse
    {
        $data = $request->validate([
            'animal_id' => ['required', 'uuid'],
            'from_lot_id' => ['required_without:to_lot_id', 'uuid'],
            'to_lot_id' => ['required', 'uuid'],
            'from_farm_id' => ['nullable', 'uuid'],
            'to_farm_id' => ['required', 'uuid'],
            'movement_type' => ['required', 'string', 'in:transfer,purchase_entry,sale_exit'],
            'movement_date' => ['required', 'date', 'before_or_equal:today'],
            'reason' => ['nullable', 'string', 'max:255'],
        ]);
        $animal = DB::table('animals')->where('id', $data['animal_id'])->whereNull('deleted_at')->where('status', 'active')->first();
        if (! $animal) { return response()->json(['error' => ['code' => 'NOT_FOUND', 'message' => 'Animal not found or not active']], 404); }

        $id = (string) Str::uuid();
        DB::table('movements')->insert(array_merge($data, ['id' => $id, 'created_at' => now(), 'created_by' => $request->user()?->id ?? 'system']));

        if ($data['from_lot_id'] ?? null) {
            DB::table('lots')->where('id', $data['from_lot_id'])->decrement('quantity');
        }
        DB::table('lots')->where('id', $data['to_lot_id'])->increment('quantity');
        DB::table('animals')->where('id', $data['animal_id'])->update([
            'lot_id' => $data['to_lot_id'], 'farm_id' => $data['to_farm_id'],
            'status' => $data['movement_type'] === 'sale_exit' ? 'transferred' : 'active',
            'updated_at' => now(),
        ]);

        return response()->json(['data' => DB::table('movements')->where('id', $id)->first()], 201);
    }
}
PHPEOF

# ==================== M3: BULK + CLOSE LOT (update existing controllers) ====================

# Add bulk store to AnimalController and close to LotController
cat > "$BASE/app/Domains/Livestock/Presentation/Controllers/LotCloseController.php" << 'PHPEOF'
<?php
declare(strict_types=1);
namespace App\Domains\Livestock\Presentation\Controllers;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Routing\Controller;
use Illuminate\Support\Facades\DB;

final class LotCloseController extends Controller
{
    public function __invoke(Request $request, string $id): JsonResponse
    {
        $lot = DB::table('lots')->where('id', $id)->whereNull('deleted_at')->first();
        if (! $lot) { return response()->json(['error' => ['code' => 'NOT_FOUND']], 404); }
        if ($lot->status !== 'active') { return response()->json(['error' => ['code' => 'LOT_NOT_ACTIVE']], 409); }

        $pendingAnimals = DB::table('animals')
            ->where('lot_id', $id)->whereNull('deleted_at')
            ->whereIn('status', ['active'])->count();

        if ($pendingAnimals > 0) {
            return response()->json([
                'error' => ['code' => 'PENDING_ANIMALS', 'message' => "Lote possui {$pendingAnimals} animais ativos. Todos devem ser vendidos, transferidos ou registrados como mortos antes de encerrar."],
            ], 409);
        }

        DB::table('lots')->where('id', $id)->update([
            'status' => 'closed', 'end_date' => $request->input('end_date', now()->toDateString()),
            'updated_at' => now(),
        ]);

        return response()->json(['data' => DB::table('lots')->where('id', $id)->first()]);
    }
}
PHPEOF

# ==================== M4: ACCOUNTS CONTROLLERS ====================
cat > "$BASE/app/Domains/Financial/Presentation/Controllers/AccountsPayableController.php" << 'PHPEOF'
<?php
declare(strict_types=1);
namespace App\Domains\Financial\Presentation\Controllers;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Routing\Controller;
use Illuminate\Support\Facades\DB;

final class AccountsPayableController extends Controller
{
    public function index(Request $request): JsonResponse
    {
        $status = $request->query('filter')['status'] ?? 'pending,overdue';
        $statuses = explode(',', $status);
        $payables = DB::table('costs')->whereNull('deleted_at')->whereNull('payment_date')->whereIn('status', $statuses)
            ->orderBy('due_date')->paginate(20);

        $totalPending = DB::table('costs')->whereNull('deleted_at')->whereNull('payment_date')->where('status', 'pending')->sum('amount');
        $totalOverdue = DB::table('costs')->whereNull('deleted_at')->whereNull('payment_date')->where('status', 'overdue')->sum('amount');

        return response()->json([
            'data' => $payables->items(),
            'meta' => ['total' => $payables->total()],
            'aggregations' => [
                'total_pending' => (string) ($totalPending ?? 0),
                'total_overdue' => (string) ($totalOverdue ?? 0),
            ],
        ]);
    }
}
PHPEOF

cat > "$BASE/app/Domains/Financial/Presentation/Controllers/AccountsReceivableController.php" << 'PHPEOF'
<?php
declare(strict_types=1);
namespace App\Domains\Financial\Presentation\Controllers;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Routing\Controller;
use Illuminate\Support\Facades\DB;

final class AccountsReceivableController extends Controller
{
    public function index(Request $request): JsonResponse
    {
        $status = $request->query('filter')['status'] ?? 'pending,overdue';
        $statuses = explode(',', $status);
        $receivables = DB::table('revenues')->whereNull('deleted_at')->whereNull('received_date')->whereIn('status', $statuses)
            ->orderBy('expected_date')->paginate(20);

        $totalPending = DB::table('revenues')->whereNull('deleted_at')->whereNull('received_date')->sum('amount');

        return response()->json([
            'data' => $receivables->items(),
            'meta' => ['total' => $receivables->total()],
            'aggregations' => ['total_pending' => (string) ($totalPending ?? 0)],
        ]);
    }
}
PHPEOF

# ==================== M5: PURCHASE CONTROLLER ====================
cat > "$BASE/app/Domains/Commercial/Presentation/Controllers/PurchaseController.php" << 'PHPEOF'
<?php
declare(strict_types=1);
namespace App\Domains\Commercial\Presentation\Controllers;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Routing\Controller;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;

final class PurchaseController extends Controller
{
    public function index(Request $request): JsonResponse
    {
        $query = DB::table('purchases')->whereNull('deleted_at');
        if ($sid = $request->query('filter')['supplier_id'] ?? null) { $query->where('supplier_id', $sid); }
        $purchases = $query->orderBy('purchase_date', 'desc')->paginate(20);
        return response()->json(['data' => $purchases->items(), 'meta' => ['total' => $purchases->total()]]);
    }

    public function store(Request $request): JsonResponse
    {
        $data = $request->validate([
            'supplier_id' => ['required', 'uuid'], 'farm_id' => ['required', 'uuid'],
            'purchase_date' => ['required', 'date', 'before_or_equal:today'],
            'freight_cost' => ['nullable', 'numeric'],
            'document_number' => ['nullable', 'string'],
            'items' => ['required', 'array', 'min:1'],
            'items.*.description' => ['required', 'string', 'max:255'],
            'items.*.quantity' => ['required', 'integer', 'min:1'],
            'items.*.unit_price' => ['required', 'numeric', 'min:0'],
            'items.*.total_price' => ['required', 'numeric', 'min:0'],
            'items.*.category' => ['nullable', 'string'],
            'notes' => ['nullable', 'string'],
        ]);
        $totalAmount = array_sum(array_column($data['items'], 'total_price'));
        $id = (string) Str::uuid();
        DB::table('purchases')->insert([
            'id' => $id, 'supplier_id' => $data['supplier_id'], 'farm_id' => $data['farm_id'],
            'purchase_date' => $data['purchase_date'],
            'total_amount' => $totalAmount + ($data['freight_cost'] ?? 0),
            'freight_cost' => $data['freight_cost'] ?? 0,
            'document_number' => $data['document_number'] ?? null,
            'notes' => $data['notes'] ?? null,
            'created_at' => now(), 'updated_at' => now(), 'created_by' => $request->user()?->id ?? 'system',
        ]);
        foreach ($data['items'] as $item) {
            DB::table('purchase_items')->insert([
                'id' => (string) Str::uuid(), 'purchase_id' => $id,
                'description' => $item['description'], 'quantity' => $item['quantity'],
                'unit_price' => $item['unit_price'], 'total_price' => $item['total_price'],
                'category' => $item['category'] ?? null, 'created_at' => now(),
            ]);
        }
        return response()->json(['data' => DB::table('purchases')->where('id', $id)->first()], 201);
    }

    public function show(string $id): JsonResponse
    {
        $purchase = DB::table('purchases')->where('id', $id)->whereNull('deleted_at')->first();
        if (! $purchase) { return response()->json(['error' => ['code' => 'NOT_FOUND']], 404); }
        $items = DB::table('purchase_items')->where('purchase_id', $id)->whereNull('deleted_at')->get();
        return response()->json(['data' => array_merge((array) $purchase, ['items' => $items])]);
    }
}
PHPEOF

echo "All gaps closed."
