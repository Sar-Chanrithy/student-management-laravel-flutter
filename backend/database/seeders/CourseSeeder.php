<?php

namespace Database\Seeders;

use App\Models\Course;
use Illuminate\Database\Seeder;

class CourseSeeder extends Seeder
{
    /**
     * Seed sample university courses.
     */
    public function run(): void
    {
        $courses = [
            [
                'course_name' => 'Mobile Application Development',
                'description' => 'Cross-platform mobile app development using Flutter, Dart, Material Design 3, and REST APIs.',
            ],
            [
                'course_name' => 'Database Systems',
                'description' => 'Relational database design, SQL, normalization, indexing, and PostgreSQL administration.',
            ],
            [
                'course_name' => 'Web Engineering with Laravel',
                'description' => 'Building scalable backend web services and RESTful APIs using PHP and Laravel.',
            ],
            [
                'course_name' => 'Data Structures & Algorithms',
                'description' => 'Core data structures, algorithm complexity analysis, graphs, trees, and problem solving.',
            ],
            [
                'course_name' => 'Software Engineering',
                'description' => 'Agile methodologies, system architecture, version control, testing, and deployment.',
            ],
        ];

        foreach ($courses as $course) {
            Course::firstOrCreate(
                ['course_name' => $course['course_name']],
                $course
            );
        }
    }
}
