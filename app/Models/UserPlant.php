<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Support\Str;

class UserPlant extends Model
{
    protected $fillable = [
        'uuid',
        'user_id',
        'plant_id',
        'planted_at',
        'notes',
    ];

    protected $casts = [
        'planted_at' => 'date',
    ];

    // توليد uuid تلقائياً إذا لم يُرسل من التطبيق
    protected static function booted(): void
    {
        static::creating(function ($model) {
            if (empty($model->uuid)) {
                $model->uuid = (string) Str::uuid();
            }
        });
    }

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }

    public function plant(): BelongsTo
    {
        return $this->belongsTo(Plant::class);
    }
}
