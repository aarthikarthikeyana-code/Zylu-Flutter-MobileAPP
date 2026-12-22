<?php

namespace Tests\Unit;

use App\Models\Employee;
use App\Services\EmployeeEligibilityService;
use Carbon\Carbon;
use PHPUnit\Framework\TestCase;

class EmployeeEligibilityServiceTest extends TestCase
{
    private EmployeeEligibilityService $service;

    protected function setUp(): void
    {
        parent::setUp();
        $this->service = new EmployeeEligibilityService();
        Carbon::setTestNow(Carbon::create(2026, 12, 22, 10, 0, 0));
    }

    protected function tearDown(): void
    {
        Carbon::setTestNow();
        parent::tearDown();
    }

    public function test_active_employee_with_6_completed_years_is_eligible(): void
    {
        $employee = new Employee([
            'joining_date' => '2020-12-22',
            'employment_status' => Employee::STATUS_ACTIVE,
        ]);

        $this->assertSame(6, $this->service->calculateExperienceYears($employee));
        $this->assertTrue($this->service->isEligibleForGreenHighlight($employee));
    }

    public function test_active_employee_with_exactly_5_completed_years_is_not_eligible(): void
    {
        $employee = new Employee([
            'joining_date' => '2021-12-22',
            'employment_status' => Employee::STATUS_ACTIVE,
        ]);

        $this->assertSame(5, $this->service->calculateExperienceYears($employee));
        $this->assertFalse($this->service->isEligibleForGreenHighlight($employee));
    }

    public function test_active_employee_with_less_than_5_years_is_not_eligible(): void
    {
        $employee = new Employee([
            'joining_date' => '2024-02-12',
            'employment_status' => Employee::STATUS_ACTIVE,
        ]);

        $this->assertSame(2, $this->service->calculateExperienceYears($employee));
        $this->assertFalse($this->service->isEligibleForGreenHighlight($employee));
    }

    public function test_inactive_employee_with_more_than_5_years_is_never_eligible(): void
    {
        $employee = new Employee([
            'joining_date' => '2018-09-05',
            'employment_status' => Employee::STATUS_INACTIVE,
        ]);

        $this->assertSame(8, $this->service->calculateExperienceYears($employee));
        $this->assertFalse($this->service->isEligibleForGreenHighlight($employee));
    }
}
