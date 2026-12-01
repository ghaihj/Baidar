<?php

namespace App\Http\Requests;

use Illuminate\Foundation\Http\FormRequest;

class PlantRequest extends FormRequest
{
    /**
     * تحديد ما إذا كان المستخدم مصرحاً له بهذا الطلب.
     */
    public function authorize(): bool
    {
        return true; // يمكنك تغييرها لاحقاً إذا أردت تقييد الإضافة للمشرفين فقط
    }

    /**
     * قواعد التحقق (Validation Rules).
     */
    public function rules(): array
    {
        // نتحقق مما إذا كان الطلب الحالي هو تحديث (PUT/PATCH) أم إنشاء (POST)
        $isUpdate = $this->isMethod('PUT') || $this->isMethod('PATCH');

        // في التحديث نستخدم أحياناً (sometimes)، وفي الإنشاء نستخدم (required)
        $requiredRule = $isUpdate ? 'sometimes' : 'required';

        return [
            // المعلومات الأساسية
            'name_ar' => "{$requiredRule}|string|max:150",
            'name_en' => 'nullable|string|max:150',
            'region_name_ar' => "{$requiredRule}|string|max:100",
            'region_name_en' => "{$requiredRule}|string|max:100",
            'season' => "{$requiredRule}|string|max:150",
            'category_id' => "{$requiredRule}|exists:categories,id",
            'description_ar' => 'nullable|string',
            'description_en' => 'nullable|string',
            'image' => 'nullable|image|max:2048',

            // التربة
            'soil_type_ar' => 'nullable|string|max:200',
            'soil_type_en' => 'nullable|string|max:200',
            'soil_ph_min' => 'nullable|numeric|min:0|max:14',
            'soil_ph_max' => 'nullable|numeric|min:0|max:14|gte:soil_ph_min',

            // المياه
            'water_amount_mm' => 'nullable|integer|min:0',
            'watering_frequency' => 'nullable|string|max:50',

            // الحرارة والرطوبة
            'temp_min_c' => 'nullable|numeric',
            'temp_max_c' => 'nullable|numeric|gte:temp_min_c',
            'humidity_min' => 'nullable|integer|min:0|max:100',
            'humidity_max' => 'nullable|integer|min:0|max:100|gte:humidity_min',

            // الشمس
            'sun_hours_min' => 'nullable|integer|min:0|max:24',
            'sun_hours_max' => 'nullable|integer|min:0|max:24|gte:sun_hours_min',

            // التقويم الزراعي
            'planting_start_month' => 'nullable|integer|min:1|max:12',
            'planting_end_month' => 'nullable|integer|min:1|max:12',
            'harvest_start_month' => 'nullable|integer|min:1|max:12',
            'harvest_end_month' => 'nullable|integer|min:1|max:12',

            // المسافات والنصوص
            'spacing_cm' => 'nullable|integer|min:0',
            'fertilization_notes' => 'nullable|string',
            'common_diseases' => 'nullable|string',
        ];
    }
}
