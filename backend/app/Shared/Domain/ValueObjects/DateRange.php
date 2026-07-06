<?php

declare(strict_types=1);

namespace App\Shared\Domain\ValueObjects;

final readonly class DateRange
{
    public function __construct(
        public \DateTimeImmutable $start,
        public \DateTimeImmutable $end,
    ) {
        if ($this->start > $this->end) {
            throw new \InvalidArgumentException('Start date must be before or equal to end date');
        }
    }

    public function contains(\DateTimeImmutable $date): bool
    {
        return $date >= $this->start && $date <= $this->end;
    }

    public function overlaps(self $other): bool
    {
        return $this->start <= $other->end && $other->start <= $this->end;
    }

    public function durationInDays(): int
    {
        return (int) $this->start->diff($this->end)->days;
    }
}
