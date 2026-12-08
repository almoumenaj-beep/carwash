<?php

namespace App\Http\Requests;

use App\Domain\Crm\Support\PhoneNumber;
use App\Domain\Crm\Support\PlateNumber;
use App\Domain\Identity\Enums\Permission;
use App\Domain\Orders\Models\Order;
use App\Domain\Platform\Models\Branch;
use Illuminate\Contracts\Validation\ValidationRule;
use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Validation\Rule;

/**
 * Checks a car in: a registered vehicle_id, or a walk-in plate (with its size for pricing),
 * optionally with the walk-in's phone and name to register them and their car. At least one washer
 * is assigned from the start, so every car has someone responsible for it.
 */
class StoreOrderRequest extends FormRequest
{
    /**
     * Allowed to check cars in at this branch; an unknown branch is reported by validation instead.
     * Registering a walk-in (a phone number is given) also needs customers.create.
     */
    public function authorize(): bool
    {
        if ($this->filled('customer_phone') && ! $this->user()->can(Permission::CustomersCreate->value)) {
            return false;
        }

        $branch = is_string($this->input('branch_id')) ? Branch::query()->find($this->input('branch_id')) : null;

        return $branch === null || $this->user()->can('create', [Order::class, $branch]);
    }

    protected function prepareForValidation(): void
    {
        if (is_string($this->input('plate_number')) && trim($this->input('plate_number')) !== '') {
            $this->merge(['plate_number' => PlateNumber::normalise($this->input('plate_number'))]);
        }

        if (is_string($this->input('customer_phone')) && trim($this->input('customer_phone')) !== '') {
            $this->merge(['customer_phone' => PhoneNumber::normalise($this->input('customer_phone'))]);
        }
    }

    /**
     * Get the validation rules that apply to the request.
     *
     * @return array<string, ValidationRule|array<mixed>|string>
     */
    public function rules(): array
    {
        $tenantId = $this->user()->tenant_id;

        return [
            'branch_id' => ['required', 'uuid', Rule::exists('branches', 'id')->where('tenant_id', $tenantId)->where('is_active', true)->whereNull('deleted_at')],
            'vehicle_id' => ['nullable', 'uuid', Rule::exists('vehicles', 'id')->where('tenant_id', $tenantId)],
            'plate_number' => ['required_without:vehicle_id', 'nullable', 'string', 'max:20'],
            'vehicle_size_id' => ['nullable', 'uuid', Rule::exists('vehicle_sizes', 'id')->where('tenant_id', $tenantId)],
            'customer_id' => ['nullable', 'uuid', Rule::exists('customers', 'id')->where('tenant_id', $tenantId)],
            'items' => ['required', 'array', 'min:1', 'max:30'],
            'items.*.service_id' => ['required', 'uuid', 'distinct', Rule::exists('services', 'id')->where('tenant_id', $tenantId)],
            'items.*.quantity' => ['sometimes', 'integer', 'between:1,20'],
            'bay_id' => ['nullable', 'uuid'],
            'staff_ids' => ['required', 'array', 'min:1', 'max:10'],
            'staff_ids.*' => ['uuid', 'distinct'],
            'notes' => ['nullable', 'string', 'max:1000'],
            'customer_phone' => ['nullable', 'string', 'regex:/^\+\d{8,15}$/'],
            'customer_name' => ['nullable', 'string', 'max:255'],
            'vehicle_make' => ['nullable', 'string', 'max:60'],
            'vehicle_model' => ['nullable', 'string', 'max:60'],
            'vehicle_color' => ['nullable', 'string', 'max:40'],
        ];
    }

    /**
     * @return array<string, string>
     */
    public function messages(): array
    {
        return [
            'customer_phone.regex' => __('Enter a valid phone number.'),
            'staff_ids.required' => __('Choose the washer who will wash the car.'),
            'staff_ids.min' => __('Choose the washer who will wash the car.'),
        ];
    }
}
