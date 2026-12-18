<?php

namespace Tests\Feature;

use App\Models\Course;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class CourseApiTest extends TestCase
{
    use RefreshDatabase;

    public function test_can_perform_full_crud_on_courses(): void
    {
        $createResponse = $this->postJson('/api/courses', [
            'course_name' => 'Mobile App Development',
            'description' => 'Learn Flutter and Laravel REST APIs.',
        ]);

        $createResponse
            ->assertCreated()
            ->assertJsonPath('success', true)
            ->assertJsonPath('data.course_name', 'Mobile App Development');

        $courseId = $createResponse->json('data.id');

        $this->getJson('/api/courses')
            ->assertOk()
            ->assertJsonCount(1, 'data');

        $this->getJson("/api/courses/{$courseId}")
            ->assertOk()
            ->assertJsonPath('data.id', $courseId);

        $this->putJson("/api/courses/{$courseId}", [
            'course_name' => 'Advanced Mobile App Development',
            'description' => 'Updated course description.',
        ])
            ->assertOk()
            ->assertJsonPath('data.course_name', 'Advanced Mobile App Development');

        $this->deleteJson("/api/courses/{$courseId}")
            ->assertOk()
            ->assertJsonPath('success', true);

        $this->assertDatabaseMissing('courses', ['id' => $courseId]);
    }

    public function test_course_validation_errors(): void
    {
        $this->postJson('/api/courses', [])
            ->assertStatus(422)
            ->assertJsonPath('success', false)
            ->assertJsonStructure(['errors' => ['course_name', 'description']]);
    }
}
