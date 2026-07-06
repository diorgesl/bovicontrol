<?php
declare(strict_types=1);
namespace App\Domains\Identity\Presentation\Controllers;
use App\Domains\Identity\Application\DTOs\LoginDTO;
use App\Domains\Identity\Application\UseCases\LoginUseCase;
use App\Domains\Identity\Presentation\Requests\LoginRequest;
use App\Domains\Identity\Presentation\Resources\TokenResource;
use Illuminate\Http\JsonResponse;
use Illuminate\Routing\Controller;
final class AuthController extends Controller
{
    public function login(LoginRequest $request, LoginUseCase $useCase): JsonResponse
    {
        try {
            $dto = LoginDTO::fromArray($request->validated());
            $result = $useCase->execute($dto);
            return (new TokenResource($result))->response()->setStatusCode(200);
        } catch (\RuntimeException $e) {
            return response()->json([
                'error' => ['code' => 'AUTH_ERROR', 'message' => $e->getMessage()],
            ], $e->getCode() ?: 500);
        }
    }
}
