<?php

namespace Tests\Feature;

use App\Models\Student;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class StudentApiTest extends TestCase
{
    use RefreshDatabase;

    public function test_can_list_students_and_search(): void
    {
        Student::create([
            'name' => 'Alice Johnson',
            'gender' => 'Female',
            'email' => 'alice@example.com',
            'phone' => '012345678',
            'address' => 'Phnom Penh',
        ]);

        Student::create([
            'name' => 'Bob Smith',
            'gender' => 'Male',
            'email' => 'bob@example.com',
            'phone' => '098765432',
            'address' => 'Siem Reap',
        ]);

        $this->getJson('/api/students')
            ->assertOk()
            ->assertJsonPath('success', true)
            ->assertJsonCount(2, 'data');

        $this->getJson('/api/students?search=alice')
            ->assertOk()
            ->assertJsonCount(1, 'data')
            ->assertJsonPath('data.0.name', 'Alice Johnson');
    }

    public function test_can_create_show_update_and_delete_student(): void
    {
        $createResponse = $this->postJson('/api/students', [
            'name' => 'Sokha Dara',
            'gender' => 'Male',
            'email' => 'sokha@example.com',
            'phone' => '012999888',
            'address' => 'Toul Kork, Phnom Penh',
        ]);

        $createResponse
            ->assertCreated()
            ->assertJsonPath('success', true)
            ->assertJsonPath('data.name', 'Sokha Dara');

        $studentId = $createResponse->json('data.id');

        $this->getJson("/api/students/{$studentId}")
            ->assertOk()
            ->assertJsonPath('data.email', 'sokha@example.com');

        $this->putJson("/api/students/{$studentId}", [
            'name' => 'Sokha Dara Updated',
            'gender' => 'Male',
            'email' => 'sokha@example.com',
            'phone' => '012111222',
            'address' => 'Sen Sok, Phnom Penh',
        ])
            ->assertOk()
            ->assertJsonPath('data.name', 'Sokha Dara Updated');

        $this->deleteJson("/api/students/{$studentId}")
            ->assertOk()
            ->assertJsonPath('success', true);

        $this->assertDatabaseMissing('students', ['id' => $studentId]);
    }

    public function test_student_validation_and_not_found_errors(): void
    {
        $this->postJson('/api/students', [])
            ->assertStatus(422)
            ->assertJsonPath('success', false)
            ->assertJsonStructure(['errors' => ['name', 'gender', 'email', 'phone', 'address']]);

        $this->getJson('/api/students/999999')
            ->assertNotFound()
            ->assertJsonPath('success', false);
    }
}
