<?php

namespace App\Http\Requests;

use App\Domain\Identity\Enums\Permission;
use App\Domain\Platform\Support\SocialLinks;
use Illuminate\Contracts\Validation\ValidationRule;
use Illuminate\Foundation\Http\FormRequest;

class UpdateSettingsRequest extends FormRequest
{
    /**
     * Determine if the user is authorized to make this request.
     */
    public function authorize(): bool
    {
        return $this->user()->can(Permission::SettingsManage->value);
    }

    /**
     * Get the validation rules that apply to the request.
     *
     * @return array<string, ValidationRule|array<mixed>|string>
     */
    public function rules(): array
    {
        return [
            ...$this->socialLinkRules(),
            'name' => ['sometimes', 'required', 'string', 'max:255'],
            'locale' => ['sometimes', 'required', 'in:ar,en'],
            'timezone' => ['sometimes', 'required', 'timezone:all'],
            'vat_rate' => ['sometimes', 'required', 'numeric', 'between:0,100', 'decimal:0,2'],
            'prices_include_vat' => ['sometimes', 'required', 'boolean'],
            'vat_number' => ['sometimes', 'nullable', 'string', 'max:30'],
            'points_enabled' => ['sometimes', 'boolean'],
            'memberships_enabled' => ['sometimes', 'boolean'],
            'message_templates' => ['sometimes', 'array:ready,reminder,greeting,thanks,comeback'],
            'message_templates.*' => ['nullable', 'string', 'max:1000'],
            'points_earn_amount' => ['sometimes', 'integer', 'between:1,100000000'],
            'points_redeem_points' => ['sometimes', 'integer', 'between:1,1000000'],
            'points_redeem_value' => ['sometimes', 'integer', 'between:1,100000000'],
            'points_expiry_months' => ['sometimes', 'nullable', 'integer', 'between:1,120'],
            'appointment_grace_minutes' => ['sometimes', 'nullable', 'integer', 'between:5,720'],
            'queue_delay_minutes' => ['sometimes', 'required', 'integer', 'between:5,240'],
        ];
    }

    /**
     * The social accounts shown on the customer page: each a link, a username or (WhatsApp) a number.
     *
     * @return array<string, array<int, string>>
     */
    private function socialLinkRules(): array
    {
        $rules = ['social_links' => ['sometimes', 'array:'.implode(',', SocialLinks::PLATFORMS)]];

        foreach (SocialLinks::PLATFORMS as $platform) {
            $rules["social_links.{$platform}"] = ['nullable', 'string', 'max:255', 'regex:'.SocialLinks::pattern($platform)];
        }

        return $rules;
    }
}
