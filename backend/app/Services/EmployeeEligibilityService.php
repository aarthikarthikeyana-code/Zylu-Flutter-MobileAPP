<?php

namespace App\Services;

use App\Models\Employee;
use Carbon\Carbon;

/**
 * Centralizes Zylu's calendar-based tenure and green highlight eligibility rules.
 *
 * Rule:
 * - Employee must have employment_status === 'Active'
 * - More than 5 completed calendar years since joining_date (> 5).
 * - Exactly 5 completed calendar years is NOT eligible.
 * - Uses Carbon calendar-year diff (never 365-day approximations).
 */
class EmployeeEligibilityService
{
    public function calculateExperienceYears(Employee $employee, ?Carbon $referenceDate = null): int
    {
        $now = ($referenceDate ?? Carbon::now())->copy()->startOfDay();
        $joining = $employee->joining_date->copy()->startOfDay();

        if ($joining->greaterThan($now)) {
            return 0;
        }

        return (int) $joining->diffInYears($now);
    }

    public function formatExperienceDisplay(int $years): string
    {
        return $years === 1 ? '1 Year' : "{$years} Years";
    }

    public function isEligibleForGreenHighlight(Employee $employee, ?Carbon $referenceDate = null): bool
    {
        if ($employee->employment_status !== Employee::STATUS_ACTIVE) {
            return false;
        }

        return $this->calculateExperienceYears($employee, $referenceDate) > 5;
    }
}
