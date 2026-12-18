<?php

namespace Tests\Feature;

use App\Models\Course;
use App\Models\Student;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class EnrollmentApiTest extends TestCase
{
    use RefreshDatabase;

    public function test_can_create_list_and_delete_enrollment(): void
    {
        $student = Student::create([
            'name' => 'Channary Visal',
            'gender' => 'Female',
            'email' => 'channary@example.com',
            'phone' => '017123456',
            'address' => 'Phnom Penh',
        ]);

        $course = Course::create([
            'course_name' => 'Database Systems',
            'description' => 'PostgreSQL and relational design.',
        ]);

        $createResponse = $this->postJson('/api/enrollments', [
            'student_id' => $student->id,
            'course_id' => $course->id,
            'enrollment_date' => '2026-09-01',
        ]);

        $createResponse
            ->assertCreated()
            ->assertJsonPath('success', true)
            ->assertJsonPath('data.student.id', $student->id)
            ->assertJsonPath('data.course.id', $course->id);

        $enrollmentId = $createResponse->json('data.id');

        // Duplicate enrollment should be rejected
        $this->postJson('/api/enrollments', [
            'student_id' => $student->id,
            'course_id' => $course->id,
            'enrollment_date' => '2026-09-02',
        ])->assertStatus(422);

        $this->getJson('/api/enrollments')
            ->assertOk()
            ->assertJsonCount(1, 'data');

        $this->deleteJson("/api/enrollments/{$enrollmentId}")
            ->assertOk()
            ->assertJsonPath('success', true);

        $this->assertDatabaseMissing('enrollments', ['id' => $enrollmentId]);
    }

    public function test_rejects_invalid_foreign_keys(): void
    {
        $this->postJson('/api/enrollments', [
            'student_id' => 99999,
            'course_id' => 88888,
            'enrollment_date' => '2026-09-01',
        ])
            ->assertStatus(422)
            ->assertJsonPath('success', false)
            ->assertJsonStructure(['errors' => ['student_id', 'course_id']]);
    }
}
