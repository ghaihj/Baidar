<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class PlantResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,

            // المعلومات الأساسية
            'name_ar' => $this->name_ar,
            'name_en' => $this->name_en,
            'season' => $this->season,
            'description_ar' => $this->description_ar,
            'description_en' => $this->description_en,

            // الصورة مع الرابط الكامل
            'image_url' => $this->image ? asset('storage/' . $this->image) : null,

            // المنطقة
            'region' => [
                'name_ar' => $this->region_name_ar,
                'name_en' => $this->region_name_en,
            ],

            // الفئة (تأتي من العلاقة with('category'))
            'category' => $this->whenLoaded('category', function () {
                return [
                    'id' => $this->category->id,
                    'name_ar' => $this->category->name_ar,
                    'name_en' => $this->category->name_en,
                    'image_url' => $this->category->image ? asset('storage/' . $this->category->image) : null,
                ];
            }),

            // بيانات التربة والمياه
            'soil' => [
                'type_ar' => $this->soil_type_ar,
                'type_en' => $this->soil_type_en,
                'ph_min' => $this->soil_ph_min,
                'ph_max' => $this->soil_ph_max,
            ],
            'water' => [
                'amount_mm' => $this->water_amount_mm,
                'frequency' => $this->watering_frequency,
            ],

            // الحرارة والرطوبة والشمس
            'temperature' => [
                'min_c' => $this->temp_min_c,
                'max_c' => $this->temp_max_c,
            ],
            'humidity' => [
                'min' => $this->humidity_min,
                'max' => $this->humidity_max,
            ],
            'sun_hours' => [
                'min' => $this->sun_hours_min,
                'max' => $this->sun_hours_max,
            ],

            // التقويم الزراعي
            'calendar' => [
                'planting_start_month' => $this->planting_start_month,
                'planting_end_month' => $this->planting_end_month,
                'harvest_start_month' => $this->harvest_start_month,
                'harvest_end_month' => $this->harvest_end_month,
                'spacing_cm' => $this->spacing_cm,
            ],

            // النصوص الحرة
            'fertilization_notes' => $this->fertilization_notes,
            'common_diseases' => $this->common_diseases,

            // تواريخ الإنشاء والتحديث
            'created_at' => $this->created_at->format('Y-m-d'),
            'updated_at' => $this->updated_at->format('Y-m-d'),
        ];
    }
}
