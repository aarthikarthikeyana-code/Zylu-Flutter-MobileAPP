<?php

namespace App\Http\Requests;

use App\Models\Employee;
use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Validation\Rule;

class StoreEmployeeRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    public function rules(): array
    {
        return [
            'employee_code' => ['required', 'string', 'max:30', 'unique:employees,employee_code'],
            'full_name' => ['required', 'string', 'max:150'],
            'email' => ['required', 'email', 'max:180', 'unique:employees,email'],
            'phone' => ['required', 'string', 'regex:/^[0-9+\-\s()]{10,25}$/'],
            'designation' => ['required', 'string', 'max:120'],
            'department' => ['required', 'string', 'max:120'],
            'joining_date' => ['required', 'date', 'before_or_equal:today'],
            'employment_status' => [
                'required',
                Rule::in([Employee::STATUS_ACTIVE, Employee::STATUS_INACTIVE]),
            ],
            'profile_image' => ['nullable', 'string', 'max:500'],
        ];
    }
}
