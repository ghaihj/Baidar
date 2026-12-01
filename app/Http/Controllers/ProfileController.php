<?php

namespace App\Http\Controllers;

use App\Models\User;
use Dedoc\Scramble\Attributes\Endpoint;
use Dedoc\Scramble\Attributes\Group;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Facades\Hash;
use Illuminate\Validation\ValidationException;

#[Group(
    name: 'Profile Management',
    description: 'Manage user profiles, inspect account details, and update or remove profile records.',
)]
class ProfileController extends Controller
{
    #[Endpoint(
        title: 'List profiles',
        description: 'Return all user profile records available to the authenticated request context.',
    )]
    public function index()
    {
        $users = User::all();
        return response()->json(['data' => $users, 'status' => 'success']);
    }

    #[Endpoint(
        title: 'Get profile details',
        description: 'Fetch a specific user profile by identifier and return the associated account information.',
    )]
    public function show(User $user)
    {
        $user = User::where('id', $user->id)->first();

        if (!$user) {
            return response()->json(['message' => 'User not found!'], 404);
        }

        return response()->json(['data' => $user, 'status' => 'success']);
    }

    #[Endpoint(
        title: 'Update a profile',
        description: 'Update the user name, location',
    )]
    public function update(Request $request, User $user)
    {
        $validate = $request->validate([
            'name' => 'sometimes|string|max:255',
            'location' => 'nullable|string|in:central,northern,coastal,southern,eastern',
        ]);

        $user = User::where('id', $user->id)->first();

        if (!$user) {
            return response()->json(['message' => 'User not Found!'], 404);
        }

        $user->update($validate);

        return response()->json([
            'data' => $user,
            'status' => 'success',
            'message' => 'تم تحديث البيانات بنجاح'
        ]);
    }

    public function updatePassword(Request $request, User $user)
    {
        $validated = $request->validate([
            'old_password' => 'required|string',
            'password' => 'required|string|min:8',
        ]);

        if (!Hash::check($request->old_password, $user->password)) {
            throw ValidationException::withMessages([
                'message' => ['كلمة المرور القديمة غير صحيحة.'],
            ]);
        }

        $user->update([
            'password' => Hash::make($validated['password'])
        ]);

        return response()->json([
            'status' => 'success',
            'message' => 'تم تغيير كلمة المرور بنجاح'
        ]);
    }

    #[Endpoint(
        title: 'Delete a profile',
        description: 'Remove a user profile record permanently from the system.',
    )]
    public function destroy(User $user)
    {
        $user->delete();
        return response()->json(['message' => 'User deleted successfully!'], 200);
    }

    public function updateSettings(Request $request)
    {
        $validated = $request->validate([
            'location' => 'nullable|in:central,northern,coastal,southern,eastern',
            'filter_by_location' => 'required|boolean',
        ]);

        $user = Auth::user();
        $user->update($validated);

        return response()->json([
            'status' => 'success',
            'message' => 'تم تحديث الإعدادات بنجاح',
            'user' => $user
        ]);
    }
}
