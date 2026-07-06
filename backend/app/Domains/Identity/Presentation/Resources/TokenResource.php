<?php
declare(strict_types=1);
namespace App\Domains\Identity\Presentation\Resources;
use Illuminate\Http\Resources\Json\JsonResource;
final class TokenResource extends JsonResource
{
    public function toArray($request): array
    {
        return [
            'access_token' => $this['access_token'],
            'refresh_token' => $this['refresh_token'],
            'token_type' => $this['token_type'],
            'expires_in' => $this['expires_in'],
            'user' => $this['user'],
        ];
    }
}
