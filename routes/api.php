<?php

use App\Http\Controllers\AuthController;
use App\Http\Controllers\CategoryController;
use App\Http\Controllers\PasswordResetController;
use App\Http\Controllers\PlantController;
use App\Http\Controllers\ProfileController;
use App\Http\Controllers\SyncController;
use App\Http\Controllers\UserPlantController; // سنحتاجه لاحقاً
use Illuminate\Support\Facades\Route;

// ==========================================
// 1. المسارات العامة (لا تحتاج تسجيل دخول)
// ==========================================

Route::post('/register', [AuthController::class, 'register']);
Route::post('/login', [AuthController::class, 'login']);
Route::get('/users', [AuthController::class, 'users']);

// مسارات نسيت كلمة المرور
Route::middleware('throttle:3,1')->group(function () {
    Route::post('/forgot-password', [PasswordResetController::class, 'forgotPassword']);
    Route::post('/verify-reset-code', [PasswordResetController::class, 'verifyResetCode']);
    Route::post('/reset-password', [PasswordResetController::class, 'resetPassword']);
});

// قراءة الفئات والنباتات (متاحة للجميع ليتصفحها الزائر)
Route::get('/categories', [CategoryController::class, 'index']);
Route::get('/categories/{category}/plants', [CategoryController::class, 'plantsCategory']);
Route::get('/plants', [PlantController::class, 'index']);
Route::get('/plants/{plant}', [PlantController::class, 'show']);


// ==========================================
// 2. المسارات المحمية (تتطلب تسجيل دخول)
// ==========================================

Route::middleware('auth:sanctum')->group(function () {

    // المصادقة
    // Route::get('/me', [AuthController::class, 'me']);
    Route::post('/logout', [AuthController::class, 'logout']);

    // الملف الشخصي
    Route::get('/profile', [ProfileController::class, 'index']);
    Route::get('/profile/{user}', [ProfileController::class, 'show']);
    Route::put('/profile/{user}', [ProfileController::class, 'update']);
    Route::patch('/profile/{user}/change-password', [ProfileController::class, 'updatePassword']);
    Route::delete('/profile/{user}', [ProfileController::class, 'destroy']);

    // إدارة النباتات (للمشرفين فقط أو المستخدمين المسجلين)
    Route::post('/plants', [PlantController::class, 'store']);
    Route::put('/plants/{plant}', [PlantController::class, 'update']); // أضفنا التعديل
    Route::delete('/plants/{plant}', [PlantController::class, 'destroy']); // أضفنا الحذف

    // إدارة الفئات
    Route::post('/categories', [CategoryController::class, 'store']);

    // --- نباتاتي (مزرعتي) ---
    Route::get('/my-plants', [UserPlantController::class, 'index']);
    Route::post('/my-plants/add', [UserPlantController::class, 'store']);
    Route::patch('/my-plants/{userPlant}', [UserPlantController::class, 'update']);
    Route::delete('/my-plants/{id}/remove', [UserPlantController::class, 'destroy']);

    // --- المزامنة (Sync) ---
    Route::post('/sync/push', [SyncController::class, 'push']);
    Route::get('/sync/pull', [SyncController::class, 'pull']);
});
