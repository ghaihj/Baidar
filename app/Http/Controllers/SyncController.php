<?php

namespace App\Http\Controllers;

use App\Http\Resources\PlantResource;
use App\Models\Plant;
use App\Models\UserPlant;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Facades\DB;
use Dedoc\Scramble\Attributes\Endpoint;
use Dedoc\Scramble\Attributes\Group;

#[Group(
    name: 'Sync',
    description: 'Offline-first synchronization endpoints.'
)]
class SyncController extends Controller
{
    #[Endpoint(
        title: 'Push local changes',
        description: 'Receive offline changes (add, update, delete) from the mobile app and apply them to the server.'
    )]
    public function push(Request $request)
    {
        $validatedData = $request->validate([
            // مصفوفة للنباتات المضافة أو المعدلة
            'user_plants' => 'nullable|array',
            'user_plants.*.uuid' => 'required|uuid',
            'user_plants.*.plant_id' => 'required|exists:plants,id',
            'user_plants.*.planted_at' => 'nullable|date',
            'user_plants.*.notes' => 'nullable|string|max:1000',

            // مصفوفة للـ uuid التي تم حذفها
            'deleted_uuids' => 'nullable|array',
            'deleted_uuids.*' => 'uuid',
        ]);

        $user_id = Auth::id();
        $syncedUuids = [];
        $deletedUuids = [];

        DB::transaction(function () use ($validatedData, $user_id, &$syncedUuids, &$deletedUuids) {
            if (!empty($validatedData['user_plants'])) {
                foreach ($validatedData['user_plants'] as $item) {
                    UserPlant::updateOrCreate(
                        ['uuid' => $item['uuid'], 'user_id' => $user_id],
                        [
                            'plant_id' => $item['plant_id'],
                            'planted_at' => $item['planted_at'] ?? null,
                            'notes' => $item['notes'] ?? null
                        ]
                    );
                    $syncedUuids[] = $item['uuid'];
                }
            }

            // معالجة الحذف
            if (!empty($validatedData['deleted_uuids'])) {
                UserPlant::where('user_id', $user_id)
                    ->whereIn('uuid', $validatedData['deleted_uuids'])
                    ->delete();

                $deletedUuids[] = $validatedData['deleted_uuids'];
            }
        });

        return response()->json([
            'status' => 'success',
            'message' => 'تمت مزامنة البيانات بنجاح',
            'data' => [
                'synced_uuids' => $syncedUuids,
                'deleted_uuids' => $deletedUuids,
            ]
        ]);
    }

    #[Endpoint(
        title: 'Pull server changes',
        description: 'Get all plant catalog changes (new or updated) since the last sync time.'
    )]
    public function pull(Request $request)
    {
        // التحقق من الوقت المرسل من التطبيق
        $request->validate([
            'last_synced_at' => 'nullable|date',
        ]);

        $lastSync = $request->input('last_synced_at');

        // جلب النباتات التي تم تحديثها أو إضافتها بعد وقت المزامنة الأخير
        $plants = Plant::query()
            ->with('category')
            ->when($lastSync, function ($query) use ($lastSync) {
                $query->where('updated_at', '>', $lastSync);
            })
            ->get();

        // إرجاع البيانات باستخدام PlantResource
        return response()->json([
            'status' => 'success',
            'server_time' => now()->toDateTimeString(), // التطبيق سيحفظ هذا الوقت للمزامنة القادمة
            'data' => PlantResource::collection($plants),
        ]);
    }
}
