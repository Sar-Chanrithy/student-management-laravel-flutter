<?php

namespace App\Http\Requests;

use Illuminate\Foundation\Http\FormRequest;

class UpdateCourseRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    /**
     * Validation rules for updating a course.
     */
    public function rules(): array
    {
        return [
            'course_name' => ['required', 'string', 'max:150'],
            'description' => ['required', 'string', 'max:1000'],
        ];
    }
}
