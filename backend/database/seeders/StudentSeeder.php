<?php

namespace Database\Seeders;

use App\Models\Student;
use Illuminate\Database\Seeder;

class StudentSeeder extends Seeder
{
    /**
     * Seed sample university students for demo and presentation.
     */
    public function run(): void
    {
        $students = [
            [
                'name' => 'Sokha Dara',
                'gender' => 'Male',
                'email' => 'sokha.dara@university.edu',
                'phone' => '+855 12 345 678',
                'address' => 'Street 271, Toul Kork, Phnom Penh',
            ],
            [
                'name' => 'Channary Visal',
                'gender' => 'Female',
                'email' => 'channary.visal@university.edu',
                'phone' => '+855 17 890 123',
                'address' => 'Russian Blvd, Sen Sok, Phnom Penh',
            ],
            [
                'name' => 'Vannak Pich',
                'gender' => 'Male',
                'email' => 'vannak.pich@university.edu',
                'phone' => '+855 89 456 789',
                'address' => 'Norodom Blvd, Chamkarmon, Phnom Penh',
            ],
            [
                'name' => 'Sreynich Kim',
                'gender' => 'Female',
                'email' => 'sreynich.kim@university.edu',
                'phone' => '+855 96 234 567',
                'address' => 'Monivong Blvd, Daun Penh, Phnom Penh',
            ],
            [
                'name' => 'Rithy Sovann',
                'gender' => 'Male',
                'email' => 'rithy.sovann@university.edu',
                'phone' => '+855 77 654 321',
                'address' => 'Street 6A, Chroy Changvar, Phnom Penh',
            ],
            [
                'name' => 'Maly Nhem',
                'gender' => 'Female',
                'email' => 'maly.nhem@university.edu',
                'phone' => '+855 10 987 654',
                'address' => 'Street 310, Boeung Keng Kang, Phnom Penh',
            ],
        ];

        foreach ($students as $student) {
            Student::firstOrCreate(
                ['email' => $student['email']],
                $student
            );
        }
    }
}
