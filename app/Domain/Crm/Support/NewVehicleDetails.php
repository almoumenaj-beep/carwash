<?php

namespace App\Domain\Crm\Support;

/**
 * The make, model and colour given with a plate seen for the first time, as the vehicle's own attributes.
 */
class NewVehicleDetails
{
    /**
     * @param  array{vehicle_make?: ?string, vehicle_model?: ?string, vehicle_color?: ?string}  $data
     * @return array{make?: string, model?: string, color?: string}
     */
    public static function from(array $data): array
    {
        return array_filter([
            'make' => self::clean($data['vehicle_make'] ?? null),
            'model' => self::clean($data['vehicle_model'] ?? null),
            'color' => self::clean($data['vehicle_color'] ?? null),
        ], fn (?string $value) => $value !== null);
    }

    private static function clean(?string $value): ?string
    {
        $value = trim((string) $value);

        return $value === '' ? null : $value;
    }
}
