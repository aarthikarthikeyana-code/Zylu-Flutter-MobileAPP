<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Requests\StoreEmployeeRequest;
use App\Http\Requests\UpdateEmployeeRequest;
use App\Http\Resources\EmployeeResource;
use App\Models\Department;
use App\Models\Designation;
use App\Models\Employee;
use App\Services\EmployeeEligibilityService;
use Carbon\Carbon;
use Illuminate\Database\Eloquent\ModelNotFoundException;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Pagination\LengthAwarePaginator;
use Throwable;

class EmployeeController extends Controller
{
    public function __construct(
        private readonly EmployeeEligibilityService $eligibilityService
    ) {
    }

    public function index(Request $request): JsonResponse
    {
        $query = Employee::with(['department', 'designation'])->orderByDesc('id');

        if ($search = trim((string) $request->query('search', ''))) {
            $query->where(function ($q) use ($search) {
                $q->where('full_name', 'like', "%{$search}%")
                    ->orWhere('employee_code', 'like', "%{$search}%");
            });
        }

        $status = $request->query('status');
        if ($status === 'Active' || $status === 'active') {
            $query->where('employment_status', Employee::STATUS_ACTIVE);
        } elseif ($status === 'Inactive' || $status === 'inactive') {
            $query->where('employment_status', Employee::STATUS_INACTIVE);
        }

        if ($request->boolean('eligible')) {
            $cutoffDate = Carbon::now()->subYears(6)->toDateString();
            $query->where('employment_status', Employee::STATUS_ACTIVE)
                ->whereDate('joining_date', '<=', $cutoffDate);
        }

        $perPage = max(1, min(100, (int) $request->query('per_page', 15)));
        $page = max(1, (int) $request->query('page', 1));

        /** @var LengthAwarePaginator $paginator */
        $paginator = $query->paginate($perPage, ['*'], 'page', $page);

        return response()->json([
            'success' => true,
            'data' => EmployeeResource::collection($paginator->items()),
            'meta' => [
                'current_page' => $paginator->currentPage(),
                'per_page' => $paginator->perPage(),
                'total' => $paginator->total(),
                'last_page' => $paginator->lastPage(),
            ],
        ]);
    }

    public function show(int $id): JsonResponse
    {
        try {
            $employee = Employee::with(['department', 'designation'])->findOrFail($id);

            return response()->json([
                'success' => true,
                'data' => new EmployeeResource($employee),
            ]);
        } catch (ModelNotFoundException) {
            return response()->json([
                'success' => false,
                'message' => 'Employee not found.',
            ], 404);
        }
    }

    public function store(StoreEmployeeRequest $request): JsonResponse
    {
        try {
            $payload = $this->resolveLookupIds($request->validated());
            $employee = Employee::create($payload);
            $employee->load(['department', 'designation']);

            return response()->json([
                'success' => true,
                'message' => 'Employee created successfully.',
                'data' => new EmployeeResource($employee),
            ], 201);
        } catch (Throwable) {
            return response()->json([
                'success' => false,
                'message' => 'Unable to create employee at this time.',
            ], 500);
        }
    }

    public function update(UpdateEmployeeRequest $request, int $id): JsonResponse
    {
        try {
            $employee = Employee::findOrFail($id);
            $payload = $this->resolveLookupIds($request->validated());
            $employee->update($payload);
            $employee->load(['department', 'designation']);

            return response()->json([
                'success' => true,
                'message' => 'Employee updated successfully.',
                'data' => new EmployeeResource($employee->fresh(['department', 'designation'])),
            ]);
        } catch (ModelNotFoundException) {
            return response()->json([
                'success' => false,
                'message' => 'Employee not found.',
            ], 404);
        } catch (Throwable) {
            return response()->json([
                'success' => false,
                'message' => 'Unable to update employee at this time.',
            ], 500);
        }
    }

    public function destroy(int $id): JsonResponse
    {
        try {
            $employee = Employee::findOrFail($id);
            $employee->delete();

            return response()->json([
                'success' => true,
                'message' => 'Employee deleted successfully.',
            ]);
        } catch (ModelNotFoundException) {
            return response()->json([
                'success' => false,
                'message' => 'Employee not found.',
            ], 404);
        } catch (Throwable) {
            return response()->json([
                'success' => false,
                'message' => 'Unable to delete employee at this time.',
            ], 500);
        }
    }

    public function dashboard(): JsonResponse
    {
        $cutoffDate = Carbon::now()->subYears(6)->toDateString();

        $total = Employee::count();
        $active = Employee::where('employment_status', Employee::STATUS_ACTIVE)->count();
        $inactive = Employee::where('employment_status', Employee::STATUS_INACTIVE)->count();
        $eligible = Employee::where('employment_status', Employee::STATUS_ACTIVE)
            ->whereDate('joining_date', '<=', $cutoffDate)
            ->count();

        return response()->json([
            'success' => true,
            'data' => [
                'total_employees' => $total,
                'active_employees' => $active,
                'inactive_employees' => $inactive,
                'eligible_employees' => $eligible,
            ],
        ]);
    }

    private function resolveLookupIds(array $validated): array
    {
        if (isset($validated['department'])) {
            $department = Department::firstOrCreate(['name' => trim($validated['department'])]);
            $validated['department_id'] = $department->id;
            unset($validated['department']);
        }

        if (isset($validated['designation'])) {
            $designation = Designation::firstOrCreate(['title' => trim($validated['designation'])]);
            $validated['designation_id'] = $designation->id;
            unset($validated['designation']);
        }

        return $validated;
    }
}
