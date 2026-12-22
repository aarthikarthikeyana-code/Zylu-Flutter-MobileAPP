<?php

namespace Tests\Feature;

use App\Models\Department;
use App\Models\Designation;
use App\Models\Employee;
use App\Models\User;
use Carbon\Carbon;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Hash;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class EmployeeApiTest extends TestCase
{
    use RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();
        Carbon::setTestNow(Carbon::create(2026, 12, 22, 10, 0, 0));
    }

    protected function tearDown(): void
    {
        Carbon::setTestNow();
        parent::tearDown();
    }

    public function test_unauthenticated_requests_are_rejected_and_admin_can_login(): void
    {
        $this->getJson('/api/employees')->assertUnauthorized();

        User::create([
            'name' => 'Zylu HR Admin',
            'email' => 'admin@zylu.com',
            'password' => Hash::make('zylu@2026'),
            'role' => 'admin',
        ]);

        $this->postJson('/api/login', [
            'email' => 'admin@zylu.com',
            'password' => 'wrong',
        ])->assertUnauthorized();

        $login = $this->postJson('/api/login', [
            'email' => 'admin@zylu.com',
            'password' => 'zylu@2026',
        ])->assertOk()
            ->assertJsonPath('success', true)
            ->assertJsonPath('data.user.email', 'admin@zylu.com');

        $token = $login->json('data.token');

        $this->withToken($token)->getJson('/api/profile')
            ->assertOk()
            ->assertJsonPath('data.name', 'Zylu HR Admin');

        $this->withToken($token)->postJson('/api/logout')
            ->assertOk();
    }

    public function test_employee_creation_validation_and_duplicate_handling(): void
    {
        Sanctum::actingAs(User::factory()->create());

        // Missing required fields -> 422
        $this->postJson('/api/employees', [])->assertUnprocessable();

        $payload = [
            'employee_code' => 'EMP101',
            'full_name' => 'Divya Krishnan',
            'email' => 'divya@zylu.com',
            'phone' => '+91 9998887776',
            'designation' => 'Flutter Developer',
            'department' => 'Mobile Development',
            'joining_date' => '2020-01-10',
            'employment_status' => 'Active',
        ];

        $this->postJson('/api/employees', $payload)
            ->assertCreated()
            ->assertJsonPath('data.employee_code', 'EMP101')
            ->assertJsonPath('data.experience_years', 6)
            ->assertJsonPath('data.is_eligible_for_green_highlight', true);

        // Duplicate employee_code & email -> 422
        $this->postJson('/api/employees', $payload)->assertUnprocessable();
    }

    public function test_employee_crud_search_filters_dashboard_and_reports(): void
    {
        Sanctum::actingAs(User::factory()->create());

        $mobile = Department::create(['name' => 'Mobile Development']);
        $qa = Department::create(['name' => 'QA']);
        $dev = Designation::create(['title' => 'Flutter Developer']);
        $qaLead = Designation::create(['title' => 'QA Lead']);

        $e1 = Employee::create([
            'employee_code' => 'EMP201',
            'full_name' => 'Aarthi Karthikeyan',
            'email' => 'aarthi@zylu.com',
            'phone' => '+91 9876543210',
            'department_id' => $mobile->id,
            'designation_id' => $dev->id,
            'joining_date' => '2020-12-22', // 6 years -> Eligible
            'employment_status' => 'Active',
        ]);

        Employee::create([
            'employee_code' => 'EMP202',
            'full_name' => 'Suresh Babu',
            'email' => 'suresh@zylu.com',
            'phone' => '+91 9841223344',
            'department_id' => $qa->id,
            'designation_id' => $qaLead->id,
            'joining_date' => '2021-12-22', // exactly 5 years -> NOT Eligible
            'employment_status' => 'Active',
        ]);

        Employee::create([
            'employee_code' => 'EMP203',
            'full_name' => 'Vikram Singh',
            'email' => 'vikram@zylu.com',
            'phone' => '+91 9811233445',
            'department_id' => $qa->id,
            'designation_id' => $qaLead->id,
            'joining_date' => '2018-09-05', // >5 yrs but Inactive -> NOT Eligible
            'employment_status' => 'Inactive',
        ]);

        $this->getJson('/api/employees?search=EMP201')
            ->assertOk()
            ->assertJsonCount(1, 'data');

        $this->getJson('/api/employees?status=Inactive')
            ->assertOk()
            ->assertJsonCount(1, 'data');

        $this->getJson('/api/employees?eligible=true')
            ->assertOk()
            ->assertJsonCount(1, 'data')
            ->assertJsonPath('data.0.employee_code', 'EMP201');

        $this->getJson('/api/dashboard')
            ->assertOk()
            ->assertJsonPath('data.total_employees', 3)
            ->assertJsonPath('data.active_employees', 2)
            ->assertJsonPath('data.inactive_employees', 1)
            ->assertJsonPath('data.eligible_employees', 1);

        $this->getJson('/api/reports')
            ->assertOk()
            ->assertJsonPath('data.total_employees', 3)
            ->assertJsonPath('data.eligible_employees', 1);

        $this->putJson("/api/employees/{$e1->id}", ['employment_status' => 'Inactive'])
            ->assertOk()
            ->assertJsonPath('data.is_eligible_for_green_highlight', false);

        $this->deleteJson("/api/employees/{$e1->id}")->assertOk();
        $this->assertDatabaseMissing('employees', ['id' => $e1->id]);
    }
}
