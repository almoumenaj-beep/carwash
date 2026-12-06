<?php

namespace App\Http\Resources;

use App\Domain\Platform\Models\Branch;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/**
 * @mixin Branch
 */
class BranchResource extends JsonResource
{
    /**
     * Transform the resource into an array.
     *
     * @return array<string, mixed>
     */
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'name' => $this->name,
            'code' => $this->code,
            'phone' => $this->phone,
            'address' => $this->address,
            'maps_url' => $this->maps_url,
            'opening_hours' => $this->weeklyHours(),
            'is_active' => $this->is_active,
            'bays' => BayResource::collection($this->whenLoaded('bays')),
        ];
    }
}
