<?php

namespace App\Repositories\Contracts;

use App\Models\Employee;
use Illuminate\Pagination\LengthAwarePaginator;
use Illuminate\Support\Collection;

interface EmployeeRepositoryInterface
{
    public function paginateFiltered(?string $search, ?string $status, bool $eligibleOnly, int $perPage, int $page): LengthAwarePaginator;

    public function findWithRelationsOrFail(int $id): Employee;

    public function createWithLookups(array $data): Employee;

    public function updateWithLookups(Employee $employee, array $data): Employee;

    public function delete(Employee $employee): void;

    public function allWithDepartment(): Collection;
}
