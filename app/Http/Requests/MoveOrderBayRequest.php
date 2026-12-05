<?php

namespace App\Http\Requests;

use Illuminate\Contracts\Validation\ValidationRule;
use Illuminate\Foundation\Http\FormRequest;

class MoveOrderBayRequest extends FormRequest
{
    /**
     * Moving a car between bays is part of working on it, so it needs what moving it along the queue needs.
     */
    public function authorize(): bool
    {
        return $this->user()->can('moveBay', $this->route('order'));
    }

    /**
     * Get the validation rules that apply to the request.
     *
     * @return array<string, ValidationRule|array<mixed>|string>
     */
    public function rules(): array
    {
        return [
            'bay_id' => ['required', 'uuid'],
        ];
    }
}
