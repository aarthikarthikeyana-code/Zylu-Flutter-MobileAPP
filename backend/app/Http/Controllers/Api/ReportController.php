<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Department;
use App\Models\Employee;
use Carbon\Carbon;
use Illuminate\Http\JsonResponse;

class ReportController extends Controller
{
    public function index(): JsonResponse
    {
        $cutoffDate = Carbon::now()->subYears(6)->toDateString();

        $total = Employee::count();
        $active = Employee::where('employment_status', Employee::STATUS_ACTIVE)->count();
        $eligible = Employee::where('employment_status', Employee::STATUS_ACTIVE)
            ->whereDate('joining_date', '<=', $cutoffDate)
            ->count();

        $departments = Department::withCount('employees')
            ->orderByDesc('employees_count')
            ->get()
            ->map(fn (Department $dept) => [
                'department' => $dept->name,
                'count' => $dept->employees_count,
            ])
            ->values();

        return response()->json([
            'success' => true,
            'data' => [
                'total_employees' => $total,
                'active_employees' => $active,
                'eligible_employees' => $eligible,
                'active_rate_percent' => $total === 0 ? 0 : (int) round(($active / $total) * 100),
                'departments' => $departments,
            ],
        ]);
    }
}
