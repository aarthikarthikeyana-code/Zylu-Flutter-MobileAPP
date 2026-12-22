<?php

namespace App\Repositories;

use App\Models\Department;
use App\Models\Designation;
use App\Models\Employee;
use App\Repositories\Contracts\EmployeeRepositoryInterface;
use Carbon\Carbon;
use Illuminate\Pagination\LengthAwarePaginator;
use Illuminate\Support\Collection;

class EloquentEmployeeRepository implements EmployeeRepositoryInterface
{
    public function paginateFiltered(?string $search, ?string $status, bool $eligibleOnly, int $perPage, int $page): LengthAwarePaginator
    {
        $query = Employee::with(['department', 'designation'])->orderByDesc('id');

        if ($search !== null && trim($search) !== '') {
            $term = trim($search);
            $query->where(function ($q) use ($term) {
                $q->where('full_name', 'like', "%{$term}%")
                    ->orWhere('employee_code', 'like', "%{$term}%");
            });
        }

        if ($status === 'Active' || $status === 'active') {
            $query->where('employment_status', Employee::STATUS_ACTIVE);
        } elseif ($status === 'Inactive' || $status === 'inactive') {
            $query->where('employment_status', Employee::STATUS_INACTIVE);
        }

        if ($eligibleOnly) {
            $cutoffDate = Carbon::now()->subYears(6)->toDateString();
            $query->where('employment_status', Employee::STATUS_ACTIVE)
                ->whereDate('joining_date', '<=', $cutoffDate);
        }

        return $query->paginate($perPage, ['*'], 'page', $page);
    }

    public function findWithRelationsOrFail(int $id): Employee
    {
        return Employee::with(['department', 'designation'])->findOrFail($id);
    }

    public function createWithLookups(array $data): Employee
    {
        $payload = $this->resolveLookups($data);
        $employee = Employee::create($payload);
        return $employee->load(['department', 'designation']);
    }

    public function updateWithLookups(Employee $employee, array $data): Employee
    {
        $payload = $this->resolveLookups($data);
        $employee->update($payload);
        return $employee->fresh(['department', 'designation']);
    }

    public function delete(Employee $employee): void
    {
        $employee->delete();
    }

    public function allWithDepartment(): Collection
    {
        return Employee::with('department')->get();
    }

    private function resolveLookups(array $data): array
    {
        if (isset($data['department'])) {
            $dept = Department::firstOrCreate(['name' => trim($data['department'])]);
            $data['department_id'] = $dept->id;
            unset($data['department']);
        }

        if (isset($data['designation'])) {
            $desig = Designation::firstOrCreate(['title' => trim($data['designation'])]);
            $data['designation_id'] = $desig->id;
            unset($data['designation']);
        }

        return $data;
    }
}
