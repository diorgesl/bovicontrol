<?php
declare(strict_types=1);
namespace Database\Seeders;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;

class DemoDataSeeder extends Seeder
{
    public function run(): void
    {
        $companyId = (string) Str::uuid();
        $farmId = (string) Str::uuid();
        $systemUser = '00000000-0000-0000-0000-000000000099';

        // Company
        DB::table('companies')->insert([
            'id' => $companyId, 'name' => 'Agropecuária Boa Safra Ltda', 'trading_name' => 'Fazenda Boa Safra',
            'document' => '00.000.000/0001-00', 'email' => 'contato@boasafra.com.br',
            'phone' => '+55 67 3333-0000', 'created_at' => now(), 'updated_at' => now(), 'created_by' => $systemUser,
        ]);

        // Farm
        DB::table('farms')->insert([
            'id' => $farmId, 'company_id' => $companyId, 'name' => 'Fazenda Boa Safra',
            'code' => 'FBS-01', 'total_area_ha' => 1250.50, 'usable_area_ha' => 980.00,
            'capacity' => 3000, 'status' => 'active',
            'created_at' => now(), 'updated_at' => now(), 'created_by' => $systemUser,
        ]);

        // Lots
        $lots = [
            ['code' => 'L22', 'category' => 'fattening', 'start' => '2026-03-15', 'end' => '2026-08-15', 'qty' => 200, 'weight' => 480],
            ['code' => 'L23', 'category' => 'fattening', 'start' => '2026-04-01', 'end' => '2026-09-01', 'qty' => 180, 'weight' => 460],
            ['code' => 'L24', 'category' => 'rearing', 'start' => '2026-05-10', 'end' => '2026-10-10', 'qty' => 150, 'weight' => 350],
        ];

        foreach ($lots as $lot) {
            $lotId = (string) Str::uuid();
            $avgW = $lot['weight'];
            $qty = $lot['qty'];
            $purchaseCost = $qty * 3200;
            $costs = $qty * 850;
            $gmd = match($lot['category']) { 'fattening' => '1.250', 'rearing' => '0.850', default => '1.000' };
            $days = (int) now()->diffInDays($lot['start']);

            DB::table('lots')->insert([
                'id' => $lotId, 'farm_id' => $farmId, 'code' => $lot['code'],
                'category' => $lot['category'], 'purpose' => 'fattening', 'quantity' => $qty,
                'start_date' => $lot['start'], 'expected_end_date' => $lot['end'],
                'status' => 'active', 'avg_weight_kg' => $avgW, 'avg_weight_arroba' => round($avgW / 15, 3),
                'total_weight_kg' => $avgW * $qty, 'initial_avg_weight' => $avgW - 40,
                'gmd_kg' => $gmd, 'days_in_feedlot' => $days,
                'capital_invested' => $purchaseCost, 'total_costs' => $costs,
                'total_revenues' => 0, 'expected_profit' => ($qty * ($avgW + 30) / 15 * 320) - $purchaseCost - $costs,
                'roi_percent' => round((($qty * ($avgW + 30) / 15 * 320) - $purchaseCost - $costs) / $purchaseCost * 100, 2),
                'created_at' => now(), 'updated_at' => now(), 'created_by' => $systemUser,
            ]);

            // Animals per lot
            $breeds = ['Nelore', 'Angus', 'Nelore PO', 'Brahman'];
            for ($i = 1; $i <= min($qty, 25); $i++) {
                $tag = $lot['code'] . '-' . str_pad((string) $i, 3, '0', STR_PAD_LEFT);
                $initW = $avgW - 40 + rand(-20, 20);
                DB::table('animals')->insert([
                    'id' => (string) Str::uuid(), 'lot_id' => $lotId, 'farm_id' => $farmId,
                    'tag' => $tag, 'sex' => $i % 3 === 0 ? 'female' : 'male',
                    'breed' => $breeds[array_rand($breeds)], 'category' => 'yearling',
                    'origin' => 'purchased', 'initial_weight_kg' => $initW,
                    'current_weight_kg' => $avgW + rand(-30, 30),
                    'current_weight_arroba' => round(($avgW + rand(-30, 30)) / 15, 3),
                    'entry_date' => $lot['start'], 'purchase_cost' => 3200 + rand(-200, 300),
                    'status' => 'active', 'created_at' => now(), 'updated_at' => now(), 'created_by' => $systemUser,
                ]);
            }
        }

        // Categories already seeded by CategorySeeder

        // Suppliers
        $suppliers = [
            ['name' => 'João Fornecedor de Gado', 'category' => 'animal_supplier', 'document' => '000.000.000-00'],
            ['name' => 'Agropecuária Campos Verdes', 'category' => 'animal_supplier', 'document' => '00.000.000/0001-11'],
            ['name' => 'Nutrição Animal Ltda', 'category' => 'feed_supplier', 'document' => '00.000.000/0002-22'],
        ];
        foreach ($suppliers as $s) {
            DB::table('suppliers')->insert(array_merge($s, ['id' => (string) Str::uuid(), 'created_at' => now(), 'updated_at' => now(), 'created_by' => $systemUser]));
        }

        // Customers
        $customers = [
            ['name' => 'Frigorífico ABC S/A', 'customer_type' => 'slaughterhouse', 'document' => '00.000.000/0003-33'],
            ['name' => 'Frigorífico Boi Bom', 'customer_type' => 'slaughterhouse', 'document' => '00.000.000/0004-44'],
        ];
        foreach ($customers as $c) {
            DB::table('customers')->insert(array_merge($c, ['id' => (string) Str::uuid(), 'created_at' => now(), 'updated_at' => now(), 'created_by' => $systemUser]));
        }

        echo "Demo data seeded: 1 company, 1 farm, 3 lots, ~75 animals, 3 suppliers, 2 customers\n";
    }
}
