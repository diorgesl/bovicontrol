<?php

declare(strict_types=1);

namespace App\Domains\Financial\Domain\ValueObjects;

final readonly class Money
{
    private function __construct(
        public string $amount,
        public string $currency = 'BRL',
    ) {
    }

    public static function fromDecimal(string $amount, string $currency = 'BRL'): self
    {
        if (bccomp($amount, '0', 4) < 0) {
            throw new \InvalidArgumentException('Money amount must be non-negative');
        }

        return new self($amount, $currency);
    }

    public static function zero(string $currency = 'BRL'): self
    {
        return new self('0.0000', $currency);
    }

    public function add(self $other): self
    {
        $this->assertSameCurrency($other);

        return new self(bcadd($this->amount, $other->amount, 4), $this->currency);
    }

    public function subtract(self $other): self
    {
        $this->assertSameCurrency($other);
        $result = bcsub($this->amount, $other->amount, 4);

        return new self(max('0', $result), $this->currency);
    }

    public function multiply(string $multiplier): self
    {
        return new self(bcmul($this->amount, $multiplier, 4), $this->currency);
    }

    public function divide(string $divisor): self
    {
        if (bccomp($divisor, '0', 4) === 0) {
            throw new \InvalidArgumentException('Division by zero');
        }

        return new self(bcdiv($this->amount, $divisor, 4), $this->currency);
    }

    public function isGreaterThan(self $other): bool
    {
        $this->assertSameCurrency($other);

        return bccomp($this->amount, $other->amount, 4) > 0;
    }

    public function isZero(): bool
    {
        return bccomp($this->amount, '0', 4) === 0;
    }

    public function toString(): string
    {
        return number_format((float) $this->amount, 2, ',', '.');
    }

    private function assertSameCurrency(self $other): void
    {
        if ($this->currency !== $other->currency) {
            throw new \InvalidArgumentException("Currency mismatch: {$this->currency} vs {$other->currency}");
        }
    }
}
