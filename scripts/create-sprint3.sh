#!/bin/bash
set -e
BASE="/Users/diorgera/Projetos/bovicontrol/backend"

# ==================== M4: FINANCIAL MIGRATIONS ====================

cat > "$BASE/database/migrations/tenant/2026_07_07_104001_create_categories_table.php" << 'PHPEOF'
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
PHPEOF

cat > "$BASE/database/migrations/tenant/2026_07_07_104002_create_costs_table.php" << 'PHPEOF'
<?php
declare(strict_types=1);
use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;
return new class extends Migration {
    public function up(): void {
        Schema::create('costs', function (Blueprint $table) {
            $table->uuid('id')->primary();
            $table->uuid('lot_id')->nullable();
            $table->uuid('farm_id')->nullable();
            $table->uuid('category_id');
            $table->string('description', 255);
            $table->decimal('amount', 19, 4);
            $table->date('cost_date');
            $table->date('due_date')->nullable();
            $table->date('payment_date')->nullable();
            $table->string('status', 50)->default('pending');
            $table->string('payment_method', 50)->nullable();
            $table->uuid('supplier_id')->nullable();
            $table->string('document_number', 100)->nullable();
            $table->boolean('is_recurring')->default(false);
            $table->jsonb('recurring_rule')->nullable();
            $table->text('notes')->nullable();
            $table->jsonb('attachments')->default('[]');
            $table->timestampTz('created_at')->useCurrent();
            $table->timestampTz('updated_at')->useCurrent();
            $table->softDeletes('deleted_at');
            $table->uuid('created_by');
            $table->foreign('category_id')->references('id')->on('categories');
            $table->index('lot_id'); $table->index('farm_id'); $table->index('cost_date');
            $table->index('status'); $table->index('due_date');
        });
    }
    public function down(): void { Schema::dropIfExists('costs'); }
};
PHPEOF

cat > "$BASE/database/migrations/tenant/2026_07_07_104003_create_revenues_table.php" << 'PHPEOF'
<?php
declare(strict_types=1);
use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;
return new class extends Migration {
    public function up(): void {
        Schema::create('revenues', function (Blueprint $table) {
            $table->uuid('id')->primary();
            $table->uuid('lot_id')->nullable();
            $table->uuid('farm_id')->nullable();
            $table->uuid('category_id');
            $table->string('description', 255);
            $table->decimal('amount', 19, 4);
            $table->date('revenue_date');
            $table->date('expected_date')->nullable();
            $table->date('received_date')->nullable();
            $table->string('status', 50)->default('pending');
            $table->string('payment_method', 50)->nullable();
            $table->uuid('customer_id')->nullable();
            $table->string('document_number', 100)->nullable();
            $table->text('notes')->nullable();
            $table->jsonb('attachments')->default('[]');
            $table->timestampTz('created_at')->useCurrent();
            $table->timestampTz('updated_at')->useCurrent();
            $table->softDeletes('deleted_at');
            $table->uuid('created_by');
            $table->foreign('category_id')->references('id')->on('categories');
            $table->index('lot_id'); $table->index('farm_id'); $table->index('revenue_date');
            $table->index('status');
        });
    }
    public function down(): void { Schema::dropIfExists('revenues'); }
};
PHPEOF

# ==================== M5: COMMERCIAL MIGRATIONS ====================

cat > "$BASE/database/migrations/tenant/2026_07_07_105001_create_suppliers_table.php" << 'PHPEOF'
<?php
declare(strict_types=1);
use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;
return new class extends Migration {
    public function up(): void {
        Schema::create('suppliers', function (Blueprint $table) {
            $table->uuid('id')->primary();
            $table->string('name', 255);
            $table->string('document', 18)->nullable();
            $table->string('email', 255)->nullable();
            $table->string('phone', 30)->nullable();
            $table->string('contact_name', 255)->nullable();
            $table->jsonb('address')->nullable();
            $table->string('category', 50)->nullable();
            $table->text('notes')->nullable();
            $table->boolean('is_active')->default(true);
            $table->timestampTz('created_at')->useCurrent();
            $table->timestampTz('updated_at')->useCurrent();
            $table->softDeletes('deleted_at');
            $table->uuid('created_by');
        });
    }
    public function down(): void { Schema::dropIfExists('suppliers'); }
};
PHPEOF

cat > "$BASE/database/migrations/tenant/2026_07_07_105002_create_customers_table.php" << 'PHPEOF'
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
PHPEOF

cat > "$BASE/database/migrations/tenant/2026_07_07_105003_create_purchases_table.php" << 'PHPEOF'
<?php
declare(strict_types=1);
use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;
return new class extends Migration {
    public function up(): void {
        Schema::create('purchases', function (Blueprint $table) {
            $table->uuid('id')->primary();
            $table->uuid('supplier_id');
            $table->uuid('farm_id');
            $table->date('purchase_date');
            $table->decimal('total_amount', 19, 4);
            $table->decimal('freight_cost', 19, 4)->default(0);
            $table->string('status', 50)->default('completed');
            $table->string('document_number', 100)->nullable();
            $table->text('notes')->nullable();
            $table->jsonb('attachments')->default('[]');
            $table->timestampTz('created_at')->useCurrent();
            $table->timestampTz('updated_at')->useCurrent();
            $table->softDeletes('deleted_at');
            $table->uuid('created_by');
            $table->foreign('supplier_id')->references('id')->on('suppliers');
            $table->foreign('farm_id')->references('id')->on('farms');
            $table->index('supplier_id'); $table->index('farm_id'); $table->index('purchase_date');
        });
    }
    public function down(): void { Schema::dropIfExists('purchases'); }
};
PHPEOF

cat > "$BASE/database/migrations/tenant/2026_07_07_105004_create_sales_table.php" << 'PHPEOF'
<?php
declare(strict_types=1);
use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;
return new class extends Migration {
    public function up(): void {
        Schema::create('sales', function (Blueprint $table) {
            $table->uuid('id')->primary();
            $table->uuid('lot_id');
            $table->uuid('customer_id');
            $table->uuid('farm_id');
            $table->date('sale_date');
            $table->integer('quantity');
            $table->decimal('total_weight_kg', 12, 3);
            $table->decimal('total_weight_arroba', 12, 3);
            $table->decimal('price_per_arroba', 19, 4);
            $table->decimal('gross_amount', 19, 4);
            $table->decimal('discounts', 19, 4)->default(0);
            $table->decimal('bonuses', 19, 4)->default(0);
            $table->decimal('commissions', 19, 4)->default(0);
            $table->decimal('taxes', 19, 4)->default(0);
            $table->decimal('net_amount', 19, 4);
            $table->decimal('profit_loss', 19, 4)->nullable();
            $table->string('status', 50)->default('completed');
            $table->string('document_number', 100)->nullable();
            $table->text('notes')->nullable();
            $table->jsonb('attachments')->default('[]');
            $table->timestampTz('created_at')->useCurrent();
            $table->timestampTz('updated_at')->useCurrent();
            $table->softDeletes('deleted_at');
            $table->uuid('created_by');
            $table->foreign('lot_id')->references('id')->on('lots');
            $table->foreign('customer_id')->references('id')->on('customers');
            $table->foreign('farm_id')->references('id')->on('farms');
            $table->index('lot_id'); $table->index('customer_id'); $table->index('farm_id');
            $table->index('sale_date');
        });
    }
    public function down(): void { Schema::dropIfExists('sales'); }
};
PHPEOF

# ==================== M4: FINANCIAL CONTROLLERS ====================
mkdir -p "$BASE/app/Domains/Financial/Presentation/Controllers"

cat > "$BASE/app/Domains/Financial/Presentation/Controllers/CategoryController.php" << 'PHPEOF'
<?php
declare(strict_types=1);
namespace App\Domains\Financial\Presentation\Controllers;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Routing\Controller;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;

final class CategoryController extends Controller
{
    public function index(Request $request): JsonResponse
    {
        $query = DB::table('categories')->whereNull('deleted_at');
        if ($type = $request->query('filter')['type'] ?? null) { $query->where('type', $type); }
        $categories = $query->orderBy('name')->get();
        return response()->json(['data' => $categories]);
    }

    public function store(Request $request): JsonResponse
    {
        $data = $request->validate([
            'name' => ['required', 'string', 'max:100'],
            'type' => ['required', 'string', 'in:cost,revenue,both'],
            'icon' => ['nullable', 'string', 'max:50'],
            'color' => ['nullable', 'string', 'max:7'],
        ]);
        $id = (string) Str::uuid();
        DB::table('categories')->insert([
            'id' => $id, 'name' => $data['name'], 'type' => $data['type'],
            'icon' => $data['icon'] ?? null, 'color' => $data['color'] ?? null,
            'created_at' => now(), 'updated_at' => now(), 'created_by' => $request->user()?->id ?? 'system',
        ]);
        return response()->json(['data' => DB::table('categories')->where('id', $id)->first()], 201);
    }
}
PHPEOF

cat > "$BASE/app/Domains/Financial/Presentation/Controllers/CostController.php" << 'PHPEOF'
<?php
declare(strict_types=1);
namespace App\Domains\Financial\Presentation\Controllers;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Routing\Controller;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;

final class CostController extends Controller
{
    public function index(Request $request): JsonResponse
    {
        $query = DB::table('costs')->whereNull('deleted_at');
        if ($lotId = $request->query('filter')['lot_id'] ?? null) { $query->where('lot_id', $lotId); }
        if ($status = $request->query('filter')['status'] ?? null) { $query->where('status', $status); }
        $costs = $query->orderBy('cost_date', 'desc')->paginate($request->query('per_page', 20));
        $totalAmount = DB::table('costs')->whereNull('deleted_at')->sum('amount');
        return response()->json([
            'data' => $costs->items(),
            'meta' => ['total' => $costs->total(), 'per_page' => $costs->perPage(), 'current_page' => $costs->currentPage(), 'has_more' => $costs->hasMorePages()],
            'aggregations' => ['total_amount' => (string) $totalAmount],
        ]);
    }

    public function store(Request $request): JsonResponse
    {
        $data = $request->validate([
            'lot_id' => ['nullable', 'uuid'], 'farm_id' => ['nullable', 'uuid'],
            'category_id' => ['required', 'uuid'],
            'description' => ['required', 'string', 'max:255'],
            'amount' => ['required', 'numeric', 'min:0.01'],
            'cost_date' => ['required', 'date', 'before_or_equal:today'],
            'due_date' => ['nullable', 'date', 'after_or_equal:cost_date'],
            'supplier_id' => ['nullable', 'uuid'],
            'payment_method' => ['nullable', 'string', 'in:pix,bank_transfer,cash,credit'],
            'document_number' => ['nullable', 'string', 'max:100'],
            'notes' => ['nullable', 'string'],
        ]);
        $id = (string) Str::uuid();
        DB::table('costs')->insert([
            'id' => $id, 'lot_id' => $data['lot_id'] ?? null, 'farm_id' => $data['farm_id'] ?? null,
            'category_id' => $data['category_id'], 'description' => $data['description'],
            'amount' => $data['amount'], 'cost_date' => $data['cost_date'],
            'due_date' => $data['due_date'] ?? null, 'supplier_id' => $data['supplier_id'] ?? null,
            'payment_method' => $data['payment_method'] ?? null,
            'document_number' => $data['document_number'] ?? null,
            'status' => 'pending',
            'created_at' => now(), 'updated_at' => now(), 'created_by' => $request->user()?->id ?? 'system',
        ]);
        if ($data['lot_id'] ?? null) {
            DB::table('lots')->where('id', $data['lot_id'])->increment('total_costs', $data['amount']);
        }
        return response()->json(['data' => DB::table('costs')->where('id', $id)->first()], 201);
    }

    public function show(string $id): JsonResponse
    {
        $cost = DB::table('costs')->where('id', $id)->whereNull('deleted_at')->first();
        if (! $cost) { return response()->json(['error' => ['code' => 'NOT_FOUND', 'message' => 'Cost not found']], 404); }
        return response()->json(['data' => $cost]);
    }

    public function pay(Request $request, string $id): JsonResponse
    {
        $cost = DB::table('costs')->where('id', $id)->whereNull('deleted_at')->first();
        if (! $cost) { return response()->json(['error' => ['code' => 'NOT_FOUND', 'message' => 'Cost not found']], 404); }
        $data = $request->validate([
            'payment_date' => ['required', 'date'],
            'payment_method' => ['required', 'string', 'in:pix,bank_transfer,cash,credit'],
        ]);
        DB::table('costs')->where('id', $id)->update([
            'status' => 'paid', 'payment_date' => $data['payment_date'],
            'payment_method' => $data['payment_method'], 'updated_at' => now(),
        ]);
        return response()->json(['data' => DB::table('costs')->where('id', $id)->first()]);
    }

    public function destroy(string $id): JsonResponse
    {
        $cost = DB::table('costs')->where('id', $id)->whereNull('deleted_at')->first();
        if (! $cost) { return response()->json(['error' => ['code' => 'NOT_FOUND', 'message' => 'Cost not found']], 404); }
        if ($cost->status === 'paid') {
            return response()->json(['error' => ['code' => 'COST_PAID', 'message' => 'Cannot delete a paid cost']], 409);
        }
        if ($cost->lot_id) {
            DB::table('lots')->where('id', $cost->lot_id)->decrement('total_costs', $cost->amount);
        }
        DB::table('costs')->where('id', $id)->update(['deleted_at' => now()]);
        return response()->json(null, 204);
    }
}
PHPEOF

cat > "$BASE/app/Domains/Financial/Presentation/Controllers/CashFlowController.php" << 'PHPEOF'
<?php
declare(strict_types=1);
namespace App\Domains\Financial\Presentation\Controllers;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Routing\Controller;
use Illuminate\Support\Facades\DB;

final class CashFlowController extends Controller
{
    public function index(Request $request): JsonResponse
    {
        $farmId = $request->query('farm_id');
        $start = $request->query('period_start', now()->startOfMonth()->toDateString());
        $end = $request->query('period_end', now()->toDateString());

        $totalIncome = DB::table('revenues')->whereNull('deleted_at')
            ->where('status', 'received')->whereBetween('revenue_date', [$start, $end])
            ->when($farmId, fn($q) => $q->where('farm_id', $farmId))->sum('amount') ?? 0;
        $totalExpense = DB::table('costs')->whereNull('deleted_at')
            ->where('status', 'paid')->whereBetween('cost_date', [$start, $end])
            ->when($farmId, fn($q) => $q->where('farm_id', $farmId))->sum('amount') ?? 0;

        return response()->json(['data' => [
            'period' => ['start' => $start, 'end' => $end],
            'total_income' => (string) $totalIncome,
            'total_expense' => (string) $totalExpense,
            'closing_balance' => (string) (bcsub((string) $totalIncome, (string) $totalExpense, 4)),
        ]]);
    }
}
PHPEOF

# ==================== M5: COMMERCIAL CONTROLLERS ====================
mkdir -p "$BASE/app/Domains/Commercial/Presentation/Controllers"

cat > "$BASE/app/Domains/Commercial/Presentation/Controllers/SupplierController.php" << 'PHPEOF'
<?php
declare(strict_types=1);
namespace App\Domains\Commercial\Presentation\Controllers;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Routing\Controller;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;

final class SupplierController extends Controller
{
    public function index(Request $request): JsonResponse
    {
        $query = DB::table('suppliers')->whereNull('deleted_at');
        if ($cat = $request->query('filter')['category'] ?? null) { $query->where('category', $cat); }
        $suppliers = $query->orderBy('name')->paginate($request->query('per_page', 20));
        return response()->json(['data' => $suppliers->items(), 'meta' => ['total' => $suppliers->total()]]);
    }
    public function store(Request $request): JsonResponse
    {
        $data = $request->validate([
            'name' => ['required', 'string', 'max:255'],
            'document' => ['nullable', 'string', 'max:18'],
            'email' => ['nullable', 'email', 'max:255'],
            'phone' => ['nullable', 'string', 'max:30'],
            'contact_name' => ['nullable', 'string', 'max:255'],
            'category' => ['nullable', 'string', 'in:animal_supplier,feed_supplier,vet,other'],
        ]);
        $id = (string) Str::uuid();
        DB::table('suppliers')->insert(array_merge($data, ['id' => $id, 'created_at' => now(), 'updated_at' => now(), 'created_by' => $request->user()?->id ?? 'system']));
        return response()->json(['data' => DB::table('suppliers')->where('id', $id)->first()], 201);
    }
    public function show(string $id): JsonResponse
    {
        $s = DB::table('suppliers')->where('id', $id)->whereNull('deleted_at')->first();
        if (! $s) { return response()->json(['error' => ['code' => 'NOT_FOUND']], 404); }
        return response()->json(['data' => $s]);
    }
    public function update(Request $request, string $id): JsonResponse
    {
        $s = DB::table('suppliers')->where('id', $id)->whereNull('deleted_at')->first();
        if (! $s) { return response()->json(['error' => ['code' => 'NOT_FOUND']], 404); }
        $data = $request->validate(['name' => ['string', 'max:255'], 'email' => ['nullable', 'email'], 'phone' => ['nullable', 'string'], 'category' => ['nullable', 'string']]);
        DB::table('suppliers')->where('id', $id)->update(array_merge($data, ['updated_at' => now()]));
        return response()->json(['data' => DB::table('suppliers')->where('id', $id)->first()]);
    }
    public function destroy(string $id): JsonResponse
    {
        DB::table('suppliers')->where('id', $id)->whereNull('deleted_at')->update(['deleted_at' => now()]);
        return response()->json(null, 204);
    }
}
PHPEOF

cat > "$BASE/app/Domains/Commercial/Presentation/Controllers/CustomerController.php" << 'PHPEOF'
<?php
declare(strict_types=1);
namespace App\Domains\Commercial\Presentation\Controllers;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Routing\Controller;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;

final class CustomerController extends Controller
{
    public function index(Request $request): JsonResponse
    {
        $query = DB::table('customers')->whereNull('deleted_at');
        if ($type = $request->query('filter')['customer_type'] ?? null) { $query->where('customer_type', $type); }
        $customers = $query->orderBy('name')->paginate($request->query('per_page', 20));
        return response()->json(['data' => $customers->items(), 'meta' => ['total' => $customers->total()]]);
    }
    public function store(Request $request): JsonResponse
    {
        $data = $request->validate([
            'name' => ['required', 'string', 'max:255'],
            'document' => ['nullable', 'string', 'max:18'],
            'email' => ['nullable', 'email'], 'phone' => ['nullable', 'string'],
            'customer_type' => ['nullable', 'string', 'in:slaughterhouse,broker,other'],
        ]);
        $id = (string) Str::uuid();
        DB::table('customers')->insert(array_merge($data, ['id' => $id, 'created_at' => now(), 'updated_at' => now(), 'created_by' => $request->user()?->id ?? 'system']));
        return response()->json(['data' => DB::table('customers')->where('id', $id)->first()], 201);
    }
    public function show(string $id): JsonResponse
    {
        $c = DB::table('customers')->where('id', $id)->whereNull('deleted_at')->first();
        if (! $c) { return response()->json(['error' => ['code' => 'NOT_FOUND']], 404); }
        return response()->json(['data' => $c]);
    }
    public function destroy(string $id): JsonResponse
    {
        DB::table('customers')->where('id', $id)->whereNull('deleted_at')->update(['deleted_at' => now()]);
        return response()->json(null, 204);
    }
}
PHPEOF

cat > "$BASE/app/Domains/Commercial/Presentation/Controllers/SaleController.php" << 'PHPEOF'
<?php
declare(strict_types=1);
namespace App\Domains\Commercial\Presentation\Controllers;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Routing\Controller;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;

final class SaleController extends Controller
{
    public function index(Request $request): JsonResponse
    {
        $query = DB::table('sales')->whereNull('deleted_at');
        if ($lotId = $request->query('filter')['lot_id'] ?? null) { $query->where('lot_id', $lotId); }
        $sales = $query->orderBy('sale_date', 'desc')->paginate($request->query('per_page', 20));
        return response()->json(['data' => $sales->items(), 'meta' => ['total' => $sales->total()]]);
    }

    public function store(Request $request): JsonResponse
    {
        $data = $request->validate([
            'lot_id' => ['required', 'uuid'], 'customer_id' => ['required', 'uuid'],
            'farm_id' => ['required', 'uuid'], 'sale_date' => ['required', 'date', 'before_or_equal:today'],
            'price_per_arroba' => ['required', 'numeric', 'min:0.01'],
            'items' => ['required', 'array', 'min:1'],
            'items.*.animal_id' => ['required', 'uuid'],
            'items.*.weight_kg' => ['required', 'numeric', 'min:1'],
            'discounts' => ['nullable', 'numeric'], 'commissions' => ['nullable', 'numeric'],
            'taxes' => ['nullable', 'numeric'], 'document_number' => ['nullable', 'string'],
        ]);
        $id = (string) Str::uuid();
        $totalKg = 0; $totalArroba = 0; $grossAmount = 0;
        foreach ($data['items'] as $item) {
            $totalKg += $item['weight_kg'];
            $totalArroba += $item['weight_kg'] / 15;
            $grossAmount += ($item['weight_kg'] / 15) * $data['price_per_arroba'];
        }
        $discounts = $data['discounts'] ?? 0;
        $commissions = $data['commissions'] ?? 0;
        $taxes = $data['taxes'] ?? 0;
        $netAmount = bcsub(bcadd((string) $grossAmount, '0', 4), bcadd(bcadd((string) $discounts, (string) $commissions, 4), (string) $taxes, 4), 4);

        DB::table('sales')->insert([
            'id' => $id, 'lot_id' => $data['lot_id'], 'customer_id' => $data['customer_id'],
            'farm_id' => $data['farm_id'], 'sale_date' => $data['sale_date'],
            'quantity' => count($data['items']),
            'total_weight_kg' => round($totalKg, 3), 'total_weight_arroba' => round($totalArroba, 3),
            'price_per_arroba' => $data['price_per_arroba'], 'gross_amount' => round($grossAmount, 4),
            'discounts' => $discounts, 'commissions' => $commissions, 'taxes' => $taxes,
            'net_amount' => $netAmount, 'document_number' => $data['document_number'] ?? null,
            'created_at' => now(), 'updated_at' => now(), 'created_by' => $request->user()?->id ?? 'system',
        ]);

        foreach ($data['items'] as $item) {
            DB::table('animals')->where('id', $item['animal_id'])->update([
                'status' => 'sold', 'exit_date' => $data['sale_date'], 'exit_reason' => 'sold',
                'sale_price' => round(($item['weight_kg'] / 15) * $data['price_per_arroba'], 4),
                'updated_at' => now(),
            ]);
        }
        DB::table('lots')->where('id', $data['lot_id'])->decrement('quantity', count($data['items']));
        DB::table('lots')->where('id', $data['lot_id'])->increment('total_revenues', $netAmount);

        return response()->json(['data' => DB::table('sales')->where('id', $id)->first()], 201);
    }

    public function show(string $id): JsonResponse
    {
        $sale = DB::table('sales')->where('id', $id)->whereNull('deleted_at')->first();
        if (! $sale) { return response()->json(['error' => ['code' => 'NOT_FOUND']], 404); }
        return response()->json(['data' => $sale]);
    }
}
PHPEOF

# ==================== M6: ANALYTICS CONTROLLER ====================
mkdir -p "$BASE/app/Domains/Analytics/Presentation/Controllers"

cat > "$BASE/app/Domains/Analytics/Presentation/Controllers/DashboardController.php" << 'PHPEOF'
<?php
declare(strict_types=1);
namespace App\Domains\Analytics\Presentation\Controllers;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Routing\Controller;
use Illuminate\Support\Facades\DB;

final class DashboardController extends Controller
{
    public function kpiSummary(Request $request): JsonResponse
    {
        $farmId = $request->query('farm_id');
        $activeLots = DB::table('lots')->whereNull('deleted_at')->where('status', 'active')
            ->when($farmId, fn($q) => $q->where('farm_id', $farmId))->get();

        $totalAnimals = DB::table('animals')->whereNull('deleted_at')->where('status', 'active')
            ->when($farmId, fn($q) => $q->where('farm_id', $farmId))->count();
        $totalCapital = $activeLots->sum('capital_invested');
        $totalCosts = $activeLots->sum('total_costs');
        $totalRevenues = $activeLots->sum('total_revenues');
        $avgRoi = $activeLots->avg('roi_percent') ?? 0;
        $avgGmd = $activeLots->avg('gmd_kg') ?? 0;
        $avgWeight = $activeLots->avg('avg_weight_kg') ?? 0;

        return response()->json(['data' => [
            'widget_type' => 'kpi_summary',
            'indicators' => [
                'active_lots' => $activeLots->count(),
                'total_animals' => $totalAnimals,
                'capital_invested' => (string) $totalCapital,
                'total_costs' => (string) $totalCosts,
                'total_revenues' => (string) $totalRevenues,
                'net_position' => (string) bcsub((string) $totalRevenues, (string) $totalCosts, 4),
                'avg_roi_percent' => round($avgRoi, 2),
                'avg_gmd_kg' => round($avgGmd, 3),
                'avg_weight_kg' => round($avgWeight, 1),
            ],
        ]]);
    }
}
PHPEOF

# ==================== SEED DEFAULT DATA ====================

cat > "$BASE/database/seeders/CategorySeeder.php" << 'PHPEOF'
<?php
declare(strict_types=1);
namespace Database\Seeders;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;

class CategorySeeder extends Seeder
{
    public function run(): void
    {
        $categories = [
            ['name' => 'Frete', 'type' => 'cost', 'icon' => 'truck', 'color' => '#EF4444'],
            ['name' => 'Medicamentos', 'type' => 'cost', 'icon' => 'pill', 'color' => '#F59E0B'],
            ['name' => 'Vacinas', 'type' => 'cost', 'icon' => 'syringe', 'color' => '#10B981'],
            ['name' => 'Pastagem / Arrendamento', 'type' => 'cost', 'icon' => 'leaf', 'color' => '#84CC16'],
            ['name' => 'Ração / Suplementação', 'type' => 'cost', 'icon' => 'grain', 'color' => '#8B5CF6'],
            ['name' => 'Combustível', 'type' => 'cost', 'icon' => 'fuel', 'color' => '#F97316'],
            ['name' => 'Mão de Obra', 'type' => 'cost', 'icon' => 'users', 'color' => '#06B6D4'],
            ['name' => 'Impostos', 'type' => 'cost', 'icon' => 'file-text', 'color' => '#6B7280'],
            ['name' => 'Manutenção', 'type' => 'cost', 'icon' => 'wrench', 'color' => '#EC4899'],
            ['name' => 'Outros Custos', 'type' => 'cost', 'icon' => 'more-horizontal', 'color' => '#9CA3AF'],
            ['name' => 'Venda de Animais', 'type' => 'revenue', 'icon' => 'trending-up', 'color' => '#22C55E'],
            ['name' => 'Bonificações', 'type' => 'revenue', 'icon' => 'gift', 'color' => '#A855F7'],
            ['name' => 'Outras Receitas', 'type' => 'revenue', 'icon' => 'plus-circle', 'color' => '#3B82F6'],
        ];

        foreach ($categories as $cat) {
            DB::table('categories')->insert([
                'id' => (string) Str::uuid(),
                'name' => $cat['name'],
                'type' => $cat['type'],
                'is_system' => true,
                'icon' => $cat['icon'],
                'color' => $cat['color'],
                'created_at' => now(),
                'updated_at' => now(),
                'created_by' => 'system',
            ]);
        }
    }
}
PHPEOF

echo "Sprint 3 files created."
