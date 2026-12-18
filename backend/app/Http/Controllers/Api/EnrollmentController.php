<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Requests\StoreEnrollmentRequest;
use App\Models\Enrollment;
use App\Traits\ApiResponse;
use Illuminate\Http\JsonResponse;

class EnrollmentController extends Controller
{
    use ApiResponse;

    /**
     * GET /api/enrollments
     * List all enrollments with related student and course details.
     */
    public function index(): JsonResponse
    {
        $enrollments = Enrollment::with(['student', 'course'])
            ->latest('id')
            ->get();

        return $this->successResponse($enrollments, 'Enrollments retrieved successfully.');
    }

    /**
     * POST /api/enrollments
     * Enroll a student into a course.
     */
    public function store(StoreEnrollmentRequest $request): JsonResponse
    {
        $enrollment = Enrollment::create($request->validated());
        $enrollment->load(['student', 'course']);

        return $this->successResponse($enrollment, 'Enrollment created successfully.', 201);
    }

    /**
     * DELETE /api/enrollments/{enrollment}
     * Remove an enrollment record.
     */
    public function destroy(Enrollment $enrollment): JsonResponse
    {
        $enrollment->delete();

        return $this->successResponse(null, 'Enrollment deleted successfully.');
    }
}
