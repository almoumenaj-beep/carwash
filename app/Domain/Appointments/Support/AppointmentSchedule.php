<?php

namespace App\Domain\Appointments\Support;

use App\Domain\Appointments\Enums\AppointmentStatus;
use App\Domain\Appointments\Models\Appointment;
use App\Domain\Platform\Models\Branch;
use App\Domain\Platform\Support\BayRouting;
use App\Domain\Platform\Support\BayWork;
use Carbon\CarbonImmutable;
use Illuminate\Support\Collection;
use Illuminate\Validation\ValidationException;

/**
 * When cars can be booked at a branch: within its opening hours, not in the past, and with a bay that takes
 * the work free for each stretch of the visit (see BayWork and BayRouting; a branch without bays holds one
 * car at a time). Walk-ins are not counted; the reception fits them around the bookings. Times are in the
 * car wash's time zone.
 */
class AppointmentSchedule
{
    /**
     * Minutes between the start times offered.
     */
    public const SLOT_MINUTES = 30;

    /**
     * The shortest visit booked, so services without a set time still hold a place.
     */
    public const MINIMUM_MINUTES = 15;

    public function __construct(private BayWork $work) {}

    public function capacity(Branch $branch): int
    {
        return max(1, $branch->bays()->where('is_active', true)->count());
    }

    /**
     * The stretches of a visit for [$items], lasting at least the shortest visit.
     *
     * @param  list<array{service_id: string, quantity?: int}>  $items
     * @return list<array{category_id: ?string, minutes: int}>
     */
    public function visit(array $items): array
    {
        $segments = $this->work->segments($items);
        $short = self::MINIMUM_MINUTES - array_sum(array_column($segments, 'minutes'));
        if ($short > 0) {
            $segments[count($segments) - 1]['minutes'] += $short;
        }

        return $segments;
    }

    /**
     * The most cars booked at the same moment between [$start] and [$end].
     */
    public function busiest(Branch $branch, CarbonImmutable $start, CarbonImmutable $end): int
    {
        $changes = [];
        foreach ($this->openBookings($branch, $start, $end) as $booking) {
            $changes[] = [max($booking->starts_at->getTimestamp(), $start->getTimestamp()), 1];
            $changes[] = [min($booking->ends_at->getTimestamp(), $end->getTimestamp()), -1];
        }
        usort($changes, fn (array $a, array $b) => [$a[0], $a[1]] <=> [$b[0], $b[1]]);

        $now = $busiest = 0;
        foreach ($changes as [, $change]) {
            $now += $change;
            $busiest = max($busiest, $now);
        }

        return $busiest;
    }

    /**
     * @param  list<array{category_id: ?string, minutes: int}>  $segments
     *
     * @throws ValidationException when the car cannot be booked from [$start] for the visit
     */
    public function ensureBookable(Branch $branch, CarbonImmutable $start, array $segments, ?string $ignoreId = null): void
    {
        if ($start->lte(CarbonImmutable::now($start->getTimezone()))) {
            throw ValidationException::withMessages(['starts_at' => __('Choose a time that has not passed yet.')]);
        }

        $end = $start->addMinutes(array_sum(array_column($segments, 'minutes')));
        $windows = array_filter([$branch->openingWindow($start), $branch->openingWindow($start->subDay())]);
        $open = array_filter($windows, fn (array $window) => $start->gte($window[0]) && $end->lte($window[1]));
        if ($open === []) {
            throw ValidationException::withMessages(['starts_at' => __('The branch is not open for the whole visit at this time.')]);
        }

        $routing = BayRouting::for($branch);
        $held = $this->held($this->openBookings($branch, $start, $end, $ignoreId), $routing);

        if ($this->free($routing, $held, $start, $segments) === 0) {
            throw ValidationException::withMessages(['starts_at' => __('This time is fully booked. Choose another.')]);
        }
    }

    /**
     * The start times on [$date] when the visit fits, with how many more such visits could still be booked then.
     *
     * @param  list<array{category_id: ?string, minutes: int}>  $segments
     * @return list<array{starts_at: string, time: string, free: int}>
     */
    public function slots(Branch $branch, CarbonImmutable $date, array $segments, ?string $ignoreId = null): array
    {
        $window = $branch->openingWindow($date);
        if ($window === null) {
            return [];
        }

        $now = CarbonImmutable::now($date->getTimezone());
        $minutes = array_sum(array_column($segments, 'minutes'));
        $routing = BayRouting::for($branch);
        $held = $this->held($this->openBookings($branch, $window[0], $window[1], $ignoreId), $routing);
        $slots = [];

        for ($start = $window[0]; $start->addMinutes($minutes)->lte($window[1]); $start = $start->addMinutes(self::SLOT_MINUTES)) {
            if ($start->lte($now)) {
                continue;
            }

            $free = $this->free($routing, $held, $start, $segments);
            if ($free > 0) {
                $slots[] = ['starts_at' => $start->format('Y-m-d\TH:i'), 'time' => $start->format('H:i'), 'free' => $free];
            }
        }

        return $slots;
    }

    /**
     * How loaded each opening hour of [$date] is, for the day overview: the most cars booked at once
     * during that hour. Hours before now are still reported (muted by the client).
     *
     * @return list<array{hour: string, used: int}>
     */
    public function hours(Branch $branch, CarbonImmutable $date): array
    {
        $window = $branch->openingWindow($date);
        if ($window === null) {
            return [];
        }

        $hours = [];
        for ($start = $window[0]; $start->lt($window[1]); $start = $start->addHour()) {
            $end = $start->addHour()->min($window[1]);
            $hours[] = ['hour' => $start->format('H:i'), 'used' => $this->busiest($branch, $start, $end)];
        }

        return $hours;
    }

    /**
     * @return Collection<int, Appointment>
     */
    private function openBookings(Branch $branch, CarbonImmutable $start, CarbonImmutable $end, ?string $ignoreId = null): Collection
    {
        return Appointment::query()
            ->where('branch_id', $branch->id)
            ->whereIn('status', AppointmentStatus::open())
            ->where('starts_at', '<', $end->utc())
            ->where('ends_at', '>', $start->utc())
            ->when($ignoreId !== null, fn ($query) => $query->whereKeyNot($ignoreId))
            ->orderBy('starts_at')
            ->orderBy('id')
            ->get(['id', 'starts_at', 'ends_at', 'items', 'bay_segments']);
    }

    /**
     * The stretches the bookings hold: from, to (timestamps) and the places each can be on.
     *
     * @param  Collection<int, Appointment>  $bookings
     * @return list<array{from: int, to: int, places: list<string>}>
     */
    private function held(Collection $bookings, BayRouting $routing): array
    {
        $unplanned = $bookings->whereNull('bay_segments')->flatMap(fn (Appointment $booking) => $booking->items ?? [])->values()->all();
        $services = $this->work->services($unplanned);
        $held = [];

        foreach ($bookings as $booking) {
            $segments = $booking->bay_segments ?? $this->work->segmentsOf($booking->items ?? [], $services);
            $from = $booking->starts_at->getTimestamp();
            $end = $booking->ends_at->getTimestamp();
            $last = count($segments) - 1;

            foreach ($segments as $index => $segment) {
                // The last stretch runs to the booked end, which includes any rounding up to the shortest visit.
                $to = $index === $last ? $end : min($end, $from + $segment['minutes'] * 60);
                if ($to > $from) {
                    $held[] = ['from' => $from, 'to' => $to, 'places' => $routing->places($segment['category_id'])];
                }
                $from = $to;
            }
        }

        return $held;
    }

    /**
     * How many more visits like this one fit when started at [$start]: the fewest, over every moment where
     * the load changes, that can still be seated once every held stretch has a place of its own.
     *
     * @param  list<array{from: int, to: int, places: list<string>}>  $held
     * @param  list<array{category_id: ?string, minutes: int}>  $segments
     */
    private function free(BayRouting $routing, array $held, CarbonImmutable $start, array $segments): int
    {
        $fewest = null;
        $from = $start->getTimestamp();

        foreach ($segments as $segment) {
            $to = $from + $segment['minutes'] * 60;
            if ($to === $from) {
                continue;
            }

            $places = $routing->places($segment['category_id']);
            $moments = [$from, ...array_filter(array_column($held, 'from'), fn (int $moment) => $moment > $from && $moment < $to)];

            foreach (array_unique($moments) as $moment) {
                $seated = [];
                foreach ($held as $stretch) {
                    if ($stretch['from'] <= $moment && $stretch['to'] > $moment) {
                        $this->seat($stretch['places'], $seated);
                    }
                }

                $count = 0;
                while ($this->seat($places, $seated)) {
                    $count++;
                }
                $fewest = min($fewest ?? $count, $count);
            }

            $from = $to;
        }

        return $fewest ?? 0;
    }

    /**
     * Gives one more car a place among [$places], moving others to another of theirs when needed
     * (an augmenting path). False when it cannot be done.
     *
     * @param  list<string>  $places
     * @param  array<string, list<string>>  $seated  place => the places its car could use
     * @param  array<string, true>  $tried
     */
    private function seat(array $places, array &$seated, array &$tried = []): bool
    {
        foreach ($places as $place) {
            if (isset($tried[$place])) {
                continue;
            }
            $tried[$place] = true;

            if (! isset($seated[$place]) || $this->seat($seated[$place], $seated, $tried)) {
                $seated[$place] = $places;

                return true;
            }
        }

        return false;
    }
}
