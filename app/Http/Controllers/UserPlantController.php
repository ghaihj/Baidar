<?php

namespace App\Http\Controllers;

use App\Models\UserPlant;
use App\Models\Plant;
use Illuminate\Http\Request;
use Dedoc\Scramble\Attributes\Endpoint;
use Dedoc\Scramble\Attributes\Group;
use Illuminate\Support\Facades\Auth;

#[Group(
    name: 'My Plants',
    description: 'Manage the user\'s personal garden (plants added by the user).'
)]
class UserPlantController extends Controller
{
    #[Endpoint(
        title: 'List my plants',
        description: 'Get all plants that the authenticated user has added to their personal garden.'
    )]
    public function index()
    {
        $userPlants = Auth::user()->userPlants()->with('plant.category')->get();

        return response()->json([
            'data' => $userPlants,
            'status' => 'success'
        ]);
    }

    #[Endpoint(
        title: 'Add plant to my garden',
        description: 'Add a specific plant to the user\'s garden with optional planting date and notes.'
    )]
    public function store(Request $request)
    {
        $validatedData = $request->validate([
            'plant_id' => 'required|exists:plants,id',
            'planted_at' => 'nullable|date|before_or_equal:today',
            'notes' => 'nullable|string|max:1000',
            'uuid' => 'nullable|uuid|unique:user_plants,uuid', // 1. منع تكرار المزامنة
        ]);

        $userId = Auth::id();

        // 2. منع المستخدم من إضافة نفس النبتة مرتين
        $exists = UserPlant::where('user_id', $userId)
            ->where('plant_id', $validatedData['plant_id'])
            ->exists();

        if ($exists) {
            return response()->json([
                'status' => 'error',
                'message' => 'هذه النبتة موجودة بالفعل في مزرعتك!'
            ], 422);
        }

        // إضافة معرف المستخدم
        $validatedData['user_id'] = $userId;

        // إنشاء السجل
        $userPlant = UserPlant::create($validatedData);

        return response()->json([
            'data' => $userPlant->load('plant.category'),
            'status' => 'success',
            'message' => 'تمت إضافة النبتة إلى مزرعتك بنجاح'
        ], 201);
    }

    public function update(Request $request, UserPlant $userPlant)
    {
        $validate = $request->validate([
            'planted_at' => 'nullable|date|before_or_equal:today',
            'notes' => 'nullable|string|max:1000',
        ]);

        $userPlant = UserPlant::where('id', $userPlant->id)->first();

        if (!$userPlant) {
            return response()->json(['message' => 'not Found!'], 404);
        }

        $userPlant->update($validate);

        return response()->json([$userPlant, 'status' => 'success']);
    }

    #[Endpoint(
        title: 'Remove plant from my garden',
        description: 'Remove a plant from the user\'s garden by its ID or UUID.'
    )]
    public function destroy($id)
    {
        $userPlant = UserPlant::where('user_id', Auth::id())
            ->where(function ($query) use ($id) {
                if (\Illuminate\Support\Str::isUuid($id)) {
                    $query->where('uuid', $id);
                } else {
                    $query->where('id', $id);
                }
            })->firstOrFail();

        $userPlant->delete();

        return response()->json([
            'status' => 'success',
            'message' => 'تم حذف النبتة من مزرعتك'
        ]);
    }
}
