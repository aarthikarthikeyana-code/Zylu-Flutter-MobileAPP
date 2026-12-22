<?php

namespace App\Http\Requests;

use App\Models\Employee;
use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Validation\Rule;

class UpdateEmployeeRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    public function rules(): array
    {
        $employeeId = $this->route('id');

        return [
            'employee_code' => [
                'sometimes',
                'required',
                'string',
                'max:30',
                Rule::unique('employees', 'employee_code')->ignore($employeeId),
            ],
            'full_name' => ['sometimes', 'required', 'string', 'max:150'],
            'email' => [
                'sometimes',
                'required',
                'email',
                'max:180',
                Rule::unique('employees', 'email')->ignore($employeeId),
            ],
            'phone' => ['sometimes', 'required', 'string', 'regex:/^[0-9+\-\s()]{10,25}$/'],
            'designation' => ['sometimes', 'required', 'string', 'max:120'],
            'department' => ['sometimes', 'required', 'string', 'max:120'],
            'joining_date' => ['sometimes', 'required', 'date', 'before_or_equal:today'],
            'employment_status' => [
                'sometimes',
                'required',
                Rule::in([Employee::STATUS_ACTIVE, Employee::STATUS_INACTIVE]),
            ],
            'profile_image' => ['sometimes', 'nullable', 'string', 'max:500'],
        ];
    }
}
