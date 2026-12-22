<?php

namespace Database\Seeders;

use App\Models\Department;
use App\Models\Designation;
use App\Models\Employee;
use App\Models\User;
use Carbon\Carbon;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\Hash;

class EmployeeSeeder extends Seeder
{
    public function run(): void
    {
        User::updateOrCreate(
            ['email' => 'admin@zylu.com'],
            [
                'name' => 'Zylu HR Admin',
                'password' => Hash::make('zylu@2026'),
                'role' => 'admin',
            ]
        );

        $today = Carbon::now()->startOfDay();

        $employees = [
            [
                'employee_code' => 'EMP001',
                'full_name' => 'Aarthi Karthikeyan',
                'email' => 'aarthi@zylu.com',
                'phone' => '+91 9876543210',
                'designation' => 'Flutter Developer',
                'department' => 'Mobile Development',
                'location' => 'Bangalore',
                'joining_date' => $today->copy()->subYears(6)->subMonths(3)->toDateString(),
                'employment_status' => Employee::STATUS_ACTIVE,
                'profile_image' => null,
            ],
            [
                'employee_code' => 'EMP002',
                'full_name' => 'Karthik Subramanian',
                'email' => 'karthik.s@zylu.com',
                'phone' => '+91 9790166778',
                'designation' => 'Tech Lead',
                'department' => 'Engineering',
                'location' => 'Chennai',
                'joining_date' => $today->copy()->subYears(8)->toDateString(),
                'employment_status' => Employee::STATUS_ACTIVE,
                'profile_image' => null,
            ],
            [
                'employee_code' => 'EMP003',
                'full_name' => 'Meera Krishnan',
                'email' => 'meera.k@zylu.com',
                'phone' => '+91 9840977889',
                'designation' => 'Product Manager',
                'department' => 'Product',
                'location' => 'Bangalore',
                'joining_date' => $today->copy()->subYears(6)->toDateString(),
                'employment_status' => Employee::STATUS_ACTIVE,
                'profile_image' => null,
            ],
            [
                'employee_code' => 'EMP004',
                'full_name' => 'Suresh Babu',
                'email' => 'suresh.babu@zylu.com',
                'phone' => '+91 9841223344',
                'designation' => 'Senior QA Lead',
                'department' => 'QA',
                'location' => 'Chennai',
                'joining_date' => $today->copy()->subYears(5)->toDateString(),
                'employment_status' => Employee::STATUS_ACTIVE,
                'profile_image' => null,
            ],
            [
                'employee_code' => 'EMP005',
                'full_name' => 'Rahul Sharma',
                'email' => 'rahul.sharma@zylu.com',
                'phone' => '+91 9845011223',
                'designation' => 'UI/UX Designer',
                'department' => 'Design',
                'location' => 'Bangalore',
                'joining_date' => $today->copy()->subYears(2)->subMonths(4)->toDateString(),
                'employment_status' => Employee::STATUS_ACTIVE,
                'profile_image' => null,
            ],
            [
                'employee_code' => 'EMP006',
                'full_name' => 'Priya Nair',
                'email' => 'priya.nair@zylu.com',
                'phone' => '+91 9884022334',
                'designation' => 'Backend Developer',
                'department' => 'IT',
                'location' => 'Chennai',
                'joining_date' => $today->copy()->subYears(3)->toDateString(),
                'employment_status' => Employee::STATUS_ACTIVE,
                'profile_image' => null,
            ],
            [
                'employee_code' => 'EMP007',
                'full_name' => 'Sneha Reddy',
                'email' => 'sneha.reddy@zylu.com',
                'phone' => '+91 9940155667',
                'designation' => 'QA Engineer',
                'department' => 'QA',
                'location' => 'Coimbatore',
                'joining_date' => $today->copy()->subYears(1)->subMonths(6)->toDateString(),
                'employment_status' => Employee::STATUS_ACTIVE,
                'profile_image' => null,
            ],
            [
                'employee_code' => 'EMP008',
                'full_name' => 'Vikram Singh',
                'email' => 'vikram.singh@zylu.com',
                'phone' => '+91 9811233445',
                'designation' => 'DevOps Engineer',
                'department' => 'Cloud',
                'location' => 'Chennai',
                'joining_date' => $today->copy()->subYears(7)->toDateString(),
                'employment_status' => Employee::STATUS_INACTIVE,
                'profile_image' => null,
            ],
            [
                'employee_code' => 'EMP009',
                'full_name' => 'Deepa Venkat',
                'email' => 'deepa.v@zylu.com',
                'phone' => '+91 9791234567',
                'designation' => 'Business Analyst',
                'department' => 'Product',
                'location' => 'Bangalore',
                'joining_date' => $today->copy()->subYears(6)->toDateString(),
                'employment_status' => Employee::STATUS_INACTIVE,
                'profile_image' => null,
            ],
            [
                'employee_code' => 'EMP010',
                'full_name' => 'Arjun Menon',
                'email' => 'arjun.menon@zylu.com',
                'phone' => '+91 9789088990',
                'designation' => 'HR Specialist',
                'department' => 'People Ops',
                'location' => 'Coimbatore',
                'joining_date' => $today->copy()->subYears(3)->subMonths(2)->toDateString(),
                'employment_status' => Employee::STATUS_INACTIVE,
                'profile_image' => null,
            ],
        ];

        foreach ($employees as $item) {
            $dept = Department::firstOrCreate(['name' => $item['department']]);
            $desig = Designation::firstOrCreate(['title' => $item['designation']]);

            Employee::updateOrCreate(
                ['employee_code' => $item['employee_code']],
                [
                    'full_name' => $item['full_name'],
                    'email' => $item['email'],
                    'phone' => $item['phone'],
                    'department_id' => $dept->id,
                    'designation_id' => $desig->id,
                    'location' => $item['location'],
                    'joining_date' => $item['joining_date'],
                    'employment_status' => $item['employment_status'],
                    'profile_image' => $item['profile_image'],
                ]
            );
        }
    }
}
