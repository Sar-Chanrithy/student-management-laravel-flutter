<?php

namespace Database\Seeders;

use App\Models\Course;
use App\Models\Enrollment;
use App\Models\Student;
use Illuminate\Database\Seeder;

class EnrollmentSeeder extends Seeder
{
    /**
     * Seed sample enrollments linking students and courses.
     */
    public function run(): void
    {
        $students = Student::orderBy('id')->get();
        $courses = Course::orderBy('id')->get();

        if ($students->isEmpty() || $courses->isEmpty()) {
            return;
        }

        $pairs = [
            [0, 0, '2026-09-01'],
            [0, 1, '2026-09-02'],
            [1, 0, '2026-09-01'],
            [1, 2, '2026-09-03'],
            [2, 1, '2026-09-04'],
            [2, 3, '2026-09-05'],
            [3, 2, '2026-09-06'],
            [4, 4, '2026-09-07'],
        ];

        foreach ($pairs as [$studentIndex, $courseIndex, $date]) {
            if (! isset($students[$studentIndex], $courses[$courseIndex])) {
                continue;
            }

            Enrollment::firstOrCreate(
                [
                    'student_id' => $students[$studentIndex]->id,
                    'course_id' => $courses[$courseIndex]->id,
                ],
                [
                    'enrollment_date' => $date,
                ]
            );
        }
    }
}
