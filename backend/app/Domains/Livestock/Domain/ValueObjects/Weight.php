<?php

declare(strict_types=1);

namespace App\Domains\Livestock\Domain\ValueObjects;

final readonly class Weight
{
    private const ARROBA_DIVISOR = '15';

    private function __construct(
        public string $valueKg,
        public string $valueArroba,
    ) {
    }

    public static function fromKg(string $kg): self
    {
        if (bccomp($kg, '0', 3) <= 0) {
            throw new \InvalidArgumentException('Weight must be positive');
        }

        return new self($kg, bcdiv($kg, self::ARROBA_DIVISOR, 3));
    }

    public function toKg(): string
    {
        return $this->valueKg;
    }

    public function toArroba(): string
    {
        return $this->valueArroba;
    }

    public function add(self $other): self
    {
        return self::fromKg(bcadd($this->valueKg, $other->valueKg, 3));
    }

    public function subtract(self $other): self
    {
        return self::fromKg(bcsub($this->valueKg, $other->valueKg, 3));
    }

    public function toString(): string
    {
        return number_format((float) $this->valueKg, 1, ',', '').' kg';
    }
}
