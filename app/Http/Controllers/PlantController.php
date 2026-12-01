<?php

namespace App\Http\Controllers;

use App\Models\Plant;
use App\Http\Resources\PlantResource;
use App\Http\Requests\PlantRequest;
use Dedoc\Scramble\Attributes\Endpoint;
use Dedoc\Scramble\Attributes\Group;
use Illuminate\Support\Facades\Storage;

#[Group(
    name: 'Plants',
    description: 'Browse the plant catalog, inspect individual plant details, and manage plant records.'
)]
class PlantController extends Controller
{
    #[Endpoint(
        title: 'List plants',
        description: 'Return all plants with their category details and optional filters for search, region, season, and category.'
    )]
    public function index()
    {
        $plants = Plant::query()
            ->with('category')
            ->search(request('search', ''))
            ->byRegion(request('region', ''))
            ->bySeason(request('season', ''))
            ->when(request('category_id'), function ($query) {
                $query->where('category_id', request('category_id'));
            })
            // ✅ الفلترة الذكية حسب إعدادات المستخدم
            ->when(auth('sanctum')->check() && auth('sanctum')->user()->filter_by_location, function ($query) {
                $userLocation = auth('sanctum')->user()->location;

                // مطابقة موقع المستخدم (central) مع اسم المنطقة في النبات (Central)
                $regionMap = [
                    'central' => 'Central',
                    'northern' => 'Northern',
                    'coastal' => 'Coastal',
                    'southern' => 'Southern',
                    'eastern' => 'Eastern',
                ];

                $targetRegion = $regionMap[$userLocation] ?? null;

                if ($targetRegion) {
                    // هنا نستخدم الـ Scope الذي عدلناه
                    $query->byRegion($targetRegion);
                }
            })
            ->get();

        return response()->json([
            'data' => PlantResource::collection($plants),
            'status' => 'success'
        ]);
    }

    #[Endpoint(
        title: 'Get plant details',
        description: 'Retrieve a single plant record and resolve its full storage image URL for display.'
    )]
    public function show(Plant $plant)
    {
        $plant->load('category');

        return response()->json([
            'data' => new PlantResource($plant),
            'status' => 'success'
        ]);
    }

    #[Endpoint(
        title: 'Create a plant',
        description: 'Create a new plant record with localized names, growing requirements, and an optional uploaded image.'
    )]
    public function store(PlantRequest $request)
    {
        $validatedData = $request->validated();

        if ($request->hasFile('image')) {
            $validatedData['image'] = $request->file('image')->store('plants', 'public');
        }

        $plant = Plant::create($validatedData);

        $plant->load('category');

        return response()->json([
            'data' => new PlantResource($plant),
            'status' => 'success'
        ], 201);
    }

    #[Endpoint(
        title: 'Update a plant',
        description: 'Update an existing plant record and optionally replace its image.'
    )]
    public function update(PlantRequest $request, Plant $plant)
    {
        $validatedData = $request->validated();

        if ($request->hasFile('image')) {
            // حذف الصورة القديمة إذا وجدت
            if ($plant->image && Storage::disk('public')->exists($plant->image)) {
                Storage::disk('public')->delete($plant->image);
            }
            $validatedData['image'] = $request->file('image')->store('plants', 'public');
        }

        $plant->update($validatedData);

        // تحميل العلاقة لتظهر في الـ Resource بعد التحديث
        $plant->load('category');

        return response()->json([
            'data' => new PlantResource($plant),
            'status' => 'success',
            'message' => 'تم تحديث النبتة بنجاح'
        ]);
    }

    #[Endpoint(
        title: 'Delete a plant',
        description: 'Delete a plant record and its associated image from storage.'
    )]
    public function destroy(Plant $plant)
    {
        if ($plant->image && Storage::disk('public')->exists($plant->image)) {
            Storage::disk('public')->delete($plant->image);
        }

        $plant->delete();

        return response()->json([
            'status' => 'success',
            'message' => 'تم حذف النبتة بنجاح'
        ]);
    }
}
