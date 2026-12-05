<?php

namespace App\Domain\Platform\Support;

use App\Domain\Platform\Models\Bay;
use App\Domain\Platform\Models\Branch;
use Illuminate\Support\Collection;

/**
 * Which of a branch's bays take which kind of work. A category no bay is set up for can be done on any bay;
 * one that some bay is set up for is done only on those bays and on bays that take everything.
 */
class BayRouting
{
    /**
     * Stands for the single place of a branch without active bays.
     */
    private const ONLY_PLACE = 'branch';

    /**
     * @param  Collection<int, Bay>  $bays  all of the branch's bays, with their serviceCategories
     */
    public function __construct(private Collection $bays) {}

    public static function for(Branch $branch): self
    {
        return new self($branch->bays()->with('serviceCategories')->orderBy('sort_order')->orderBy('name')->get());
    }

    /**
     * The places where work of a category can be done now.
     *
     * @return list<string>
     */
    public function places(?string $categoryId): array
    {
        $active = $this->bays->where('is_active', true);

        if ($active->isEmpty()) {
            return [self::ONLY_PLACE];
        }

        if (! $this->isSpecialised($categoryId)) {
            return $active->pluck('id')->values()->all();
        }

        return $active->filter(fn (Bay $bay) => $this->takes($bay, $categoryId))->pluck('id')->values()->all();
    }

    /**
     * Whether a bay can be used for any of the categories of a visit.
     *
     * @param  list<?string>  $categoryIds
     */
    public function accepts(Bay $bay, array $categoryIds): bool
    {
        foreach ($categoryIds as $categoryId) {
            if (! $this->isSpecialised($categoryId) || $this->takes($bay, $categoryId)) {
                return true;
            }
        }

        return $categoryIds === [];
    }

    /**
     * Where a car now on [$current] goes next: the first stretch after the ones the bay takes, with the
     * active bays that do it. Null when it can be finished where it is.
     *
     * @param  list<string>  $categoryIds  the car's work, in order
     * @return array{category_id: string, bays: Collection<int, Bay>}|null
     */
    public function next(Bay $current, array $categoryIds): ?array
    {
        $done = -1;
        foreach ($categoryIds as $index => $categoryId) {
            if (! $this->isSpecialised($categoryId) || $this->takes($current, $categoryId)) {
                $done = $index;
            }
        }

        foreach (array_slice($categoryIds, $done + 1) as $categoryId) {
            $bays = $this->bays->whereIn('id', $this->places($categoryId))->values();

            if ($bays->isNotEmpty()) {
                return ['category_id' => $categoryId, 'bays' => $bays];
            }
        }

        return null;
    }

    private function isSpecialised(?string $categoryId): bool
    {
        return $categoryId !== null
            && $this->bays->contains(fn (Bay $bay) => $bay->serviceCategories->contains('id', $categoryId));
    }

    private function takes(Bay $bay, ?string $categoryId): bool
    {
        return $bay->serviceCategories->isEmpty() || $bay->serviceCategories->contains('id', $categoryId);
    }
}
