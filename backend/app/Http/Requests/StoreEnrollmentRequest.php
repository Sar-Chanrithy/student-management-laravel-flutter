<?php

namespace App\Http\Requests;

use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Validation\Rule;

class StoreEnrollmentRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    /**
     * Validation rules for enrolling a student in a course.
     * Ensures both foreign keys exist and prevents duplicate enrollments.
     */
    public function rules(): array
    {
        return [
            'student_id' => ['required', 'integer', 'exists:students,id'],
            'course_id' => [
                'required',
                'integer',
                'exists:courses,id',
                Rule::unique('enrollments')->where(function ($query) {
                    return $query->where('student_id', $this->input('student_id'));
                }),
            ],
            'enrollment_date' => ['required', 'date_format:Y-m-d'],
        ];
    }

    public function messages(): array
    {
        return [
            'student_id.exists' => 'The selected student does not exist.',
            'course_id.exists' => 'The selected course does not exist.',
            'course_id.unique' => 'This student is already enrolled in the selected course.',
            'enrollment_date.date_format' => 'Enrollment date must be in YYYY-MM-DD format.',
        ];
    }
}
