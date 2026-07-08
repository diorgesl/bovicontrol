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
                'created_by' => '00000000-0000-0000-0000-000000000099',
            ]);
        }
    }
}
