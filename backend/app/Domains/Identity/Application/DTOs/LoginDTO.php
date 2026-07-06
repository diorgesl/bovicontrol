<?php
declare(strict_types=1);
namespace App\Domains\Identity\Application\DTOs;
final readonly class LoginDTO
{
    public function __construct(
        public string $email,
        public string $password,
        public string $tenantSlug,
    ) {}
    public static function fromArray(array $data): self
    {
        return new self(
            email: $data['email'],
            password: $data['password'],
            tenantSlug: $data['tenant_slug'],
        );
    }
}
