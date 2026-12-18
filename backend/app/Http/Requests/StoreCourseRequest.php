<?php

namespace App\Http\Requests;

use Illuminate\Foundation\Http\FormRequest;

class StoreCourseRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    /**
     * Validation rules for creating a course.
     */
    public function rules(): array
    {
        return [
            'course_name' => ['required', 'string', 'max:150'],
            'description' => ['required', 'string', 'max:1000'],
        ];
    }
}
