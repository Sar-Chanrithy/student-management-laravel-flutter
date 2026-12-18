<?php

namespace App\Http\Requests;

use App\Models\Student;
use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Validation\Rule;

class UpdateStudentRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    /**
     * Validation rules for updating an existing student.
     */
    public function rules(): array
    {
        $student = $this->route('student');
        $studentId = $student instanceof Student ? $student->id : $student;

        return [
            'name' => ['required', 'string', 'max:150'],
            'gender' => ['required', 'string', 'in:Male,Female,Other'],
            'email' => [
                'required',
                'email',
                'max:150',
                Rule::unique('students', 'email')->ignore($studentId),
            ],
            'phone' => ['required', 'string', 'max:30'],
            'address' => ['required', 'string', 'max:500'],
        ];
    }
}
