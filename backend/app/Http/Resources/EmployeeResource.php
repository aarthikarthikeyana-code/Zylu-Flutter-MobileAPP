<?php

namespace App\Http\Resources;

use App\Services\EmployeeEligibilityService;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class EmployeeResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        $eligibilityService = app(EmployeeEligibilityService::class);
        $years = $eligibilityService->calculateExperienceYears($this->resource);

        return [
            'id' => $this->id,
            'employee_code' => $this->employee_code,
            'full_name' => $this->full_name,
            'email' => $this->email,
            'phone' => $this->phone,
            'designation' => $this->designation?->title ?? '',
            'department' => $this->department?->name ?? '',
            'location' => $this->location,
            'joining_date' => $this->joining_date?->format('Y-m-d'),
            'employment_status' => $this->employment_status,
            'profile_image' => $this->profile_image,
            'experience_years' => $years,
            'experience_display' => $eligibilityService->formatExperienceDisplay($years),
            'is_eligible_for_green_highlight' => $eligibilityService->isEligibleForGreenHighlight($this->resource),
            'created_at' => $this->created_at?->toIso8601String(),
            'updated_at' => $this->updated_at?->toIso8601String(),
        ];
    }
}
