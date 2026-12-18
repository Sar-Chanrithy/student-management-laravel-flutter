<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Requests\StoreCourseRequest;
use App\Http\Requests\UpdateCourseRequest;
use App\Models\Course;
use App\Traits\ApiResponse;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class CourseController extends Controller
{
    use ApiResponse;

    /**
     * GET /api/courses
     * List all courses with optional search.
     */
    public function index(Request $request): JsonResponse
    {
        $query = Course::query()->withCount('enrollments')->latest('id');

        if ($search = trim((string) $request->query('search', ''))) {
            $pattern = '%'.strtolower($search).'%';
            $query->where(function ($builder) use ($pattern) {
                $builder
                    ->whereRaw('LOWER(course_name) LIKE ?', [$pattern])
                    ->orWhereRaw('LOWER(description) LIKE ?', [$pattern]);
            });
        }

        $courses = $query->get();

        return $this->successResponse($courses, 'Courses retrieved successfully.');
    }

    /**
     * GET /api/courses/{course}
     * Return a single course with enrolled students.
     */
    public function show(Course $course): JsonResponse
    {
        $course->load(['enrollments.student']);

        return $this->successResponse($course, 'Course retrieved successfully.');
    }

    /**
     * POST /api/courses
     * Create a new course.
     */
    public function store(StoreCourseRequest $request): JsonResponse
    {
        $course = Course::create($request->validated());

        return $this->successResponse($course, 'Course created successfully.', 201);
    }

    /**
     * PUT /api/courses/{course}
     * Update an existing course.
     */
    public function update(UpdateCourseRequest $request, Course $course): JsonResponse
    {
        $course->update($request->validated());

        return $this->successResponse($course->fresh(), 'Course updated successfully.');
    }

    /**
     * DELETE /api/courses/{course}
     * Delete a course (cascade deletes related enrollments).
     */
    public function destroy(Course $course): JsonResponse
    {
        $course->delete();

        return $this->successResponse(null, 'Course deleted successfully.');
    }
}
