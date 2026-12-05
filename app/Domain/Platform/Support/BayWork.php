<?php

namespace App\Domain\Platform\Support;

use App\Domain\Catalog\Models\Service;
use Illuminate\Support\Collection;

/**
 * Splits the services of a visit into the stretches of work a car goes through, one per service category
 * and in the categories' display order (washing before polishing), so each can be held on a bay that takes
 * it. Add-ons are done along with the first stretch; a package's time is shared among its services.
 * Services without a category come first and fit any bay.
 */
class BayWork
{
    /**
     * @param  list<array{service_id: string, quantity?: int}>  $items
     * @return list<array{category_id: ?string, minutes: int}>
     */
    public function segments(array $items): array
    {
        return $this->segmentsOf($items, $this->services($items));
    }

    /**
     * The services of [$items], loaded with what [segmentsOf] reads.
     *
     * @param  list<array{service_id: string, quantity?: int}>  $items
     * @return Collection<string, Service>
     */
    public function services(array $items): Collection
    {
        return Service::query()
            ->with(['category', 'packageItems.category'])
            ->whereKey(array_column($items, 'service_id'))
            ->get()
            ->keyBy('id');
    }

    /**
     * @param  list<array{service_id: string, quantity?: int}>  $items
     * @param  Collection<string, Service>  $services
     * @return list<array{category_id: ?string, minutes: int}>
     */
    public function segmentsOf(array $items, Collection $services): array
    {
        $work = [];
        $extra = 0;

        foreach ($items as $item) {
            $service = $services->get($item['service_id']);
            if ($service === null) {
                continue;
            }

            $quantity = (int) ($item['quantity'] ?? 1);

            if ($service->is_addon) {
                $extra += $service->duration_minutes * $quantity;

                continue;
            }

            foreach ($this->parts($service) as [$part, $minutes]) {
                $key = $part->service_category_id ?? '';
                $work[$key] ??= [
                    'category_id' => $part->service_category_id,
                    'minutes' => 0,
                    'order' => $part->category === null ? [-1, ''] : [$part->category->sort_order, $part->category->name],
                ];
                $work[$key]['minutes'] += $minutes * $quantity;
            }
        }

        usort($work, fn (array $a, array $b) => $a['order'] <=> $b['order']);
        $segments = array_map(fn (array $segment) => ['category_id' => $segment['category_id'], 'minutes' => $segment['minutes']], $work);

        if ($segments === []) {
            return [['category_id' => null, 'minutes' => $extra]];
        }

        $segments[0]['minutes'] += $extra;

        return $segments;
    }

    /**
     * The services done for one sale of a main service, each with its minutes: itself, or a package's
     * main services sharing the package's time in proportion to their own.
     *
     * @return list<array{Service, int}>
     */
    private function parts(Service $service): array
    {
        if (! $service->is_package) {
            return [[$service, $service->duration_minutes]];
        }

        $components = $service->packageItems->reject(fn (Service $component) => $component->is_addon)->values();
        if ($components->isEmpty()) {
            return [[$service, $service->duration_minutes]];
        }

        $total = $service->duration_minutes ?: (int) $service->packageItems->sum('duration_minutes');
        $weight = (int) $components->sum('duration_minutes');
        $left = $total;
        $parts = [];

        foreach ($components as $index => $component) {
            $minutes = match (true) {
                $index === $components->count() - 1 => $left,
                $weight === 0 => intdiv($total, $components->count()),
                default => intdiv($total * $component->duration_minutes, $weight),
            };
            $left -= $minutes;
            $parts[] = [$component, $minutes];
        }

        return $parts;
    }
}
