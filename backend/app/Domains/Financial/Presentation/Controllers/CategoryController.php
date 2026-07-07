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
