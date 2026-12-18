<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class Enrollment extends Model
{
    use HasFactory;

    protected $fillable = [
        'student_id',
        'course_id',
        'enrollment_date',
    ];

    protected $casts = [
        'enrollment_date' => 'date:Y-m-d',
    ];

    /**
     * Each enrollment belongs to one student.
     */
    public function student(): BelongsTo
    {
        return $this->belongsTo(Student::class);
    }

    /**
     * Each enrollment belongs to one course.
     */
    public function course(): BelongsTo
    {
        return $this->belongsTo(Course::class);
    }
}
