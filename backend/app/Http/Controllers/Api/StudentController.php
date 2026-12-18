<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Requests\StoreStudentRequest;
use App\Http\Requests\UpdateStudentRequest;
use App\Models\Student;
use App\Traits\ApiResponse;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class StudentController extends Controller
{
    use ApiResponse;

    /**
     * GET /api/students
     * List all students with optional case-insensitive search.
     */
    public function index(Request $request): JsonResponse
    {
        $query = Student::query()->withCount('enrollments')->latest('id');

        if ($search = trim((string) $request->query('search', ''))) {
            $pattern = '%'.strtolower($search).'%';
            $query->where(function ($builder) use ($pattern) {
                $builder
                    ->whereRaw('LOWER(name) LIKE ?', [$pattern])
                    ->orWhereRaw('LOWER(email) LIKE ?', [$pattern])
                    ->orWhereRaw('LOWER(phone) LIKE ?', [$pattern]);
            });
        }

        $students = $query->get();

        return $this->successResponse($students, 'Students retrieved successfully.');
    }

    /**
     * GET /api/students/{student}
     * Return a single student with their enrollments and courses.
     */
    public function show(Student $student): JsonResponse
    {
        $student->load(['enrollments.course']);

        return $this->successResponse($student, 'Student retrieved successfully.');
    }

    /**
     * POST /api/students
     * Create a new student record.
     */
    public function store(StoreStudentRequest $request): JsonResponse
    {
        $student = Student::create($request->validated());

        return $this->successResponse($student, 'Student created successfully.', 201);
    }

    /**
     * PUT /api/students/{student}
     * Update an existing student record.
     */
    public function update(UpdateStudentRequest $request, Student $student): JsonResponse
    {
        $student->update($request->validated());

        return $this->successResponse($student->fresh(), 'Student updated successfully.');
    }

    /**
     * DELETE /api/students/{student}
     * Delete a student (cascade deletes their enrollments).
     */
    public function destroy(Student $student): JsonResponse
    {
        $student->delete();

        return $this->successResponse(null, 'Student deleted successfully.');
    }
}
