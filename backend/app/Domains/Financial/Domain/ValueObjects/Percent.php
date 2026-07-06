<?php

declare(strict_types=1);

namespace App\Domains\Financial\Domain\ValueObjects;

final readonly class Percent
{
    private function __construct(
        public string $value,
    ) {
    }

    public static function fromDecimal(string $decimal): self
    {
        return new self($decimal);
    }

    public static function fromDifference(Money $current, Money $previous): self
    {
        if ($previous->isZero()) {
            return new self('0');
        }
        $diff = bcsub($current->amount, $previous->amount, 4);
        $ratio = bcdiv($diff, $previous->amount, 8);

        return new self(bcmul($ratio, '100', 4));
    }

    public function of(Money $money): Money
    {
        $factor = bcdiv($this->value, '100', 8);

        return Money::fromDecimal(bcmul($money->amount, $factor, 4));
    }

    public function toString(): string
    {
        return number_format((float) $this->value, 2, ',', '.').'%';
    }
}
