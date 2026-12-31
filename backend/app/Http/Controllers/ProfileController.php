<?php

namespace App\Http\Controllers;

use Illuminate\Http\Request;
use Illuminate\Http\JsonResponse;
use Illuminate\Validation\ValidationException;
use Cloudinary\Cloudinary;
use Cloudinary\Configuration\Configuration;

class ProfileController extends Controller
{
    private function getCloudinary(): Cloudinary
    {
        return new Cloudinary(
            Configuration::instance([
                'cloud' => [
                    'cloud_name' => env('CLOUDINARY_CLOUD_NAME'),
                    'api_key'    => env('CLOUDINARY_API_KEY'),
                    'api_secret' => env('CLOUDINARY_API_SECRET'),
                ],
                'url' => ['secure' => true],
            ])
        );
    }

    /**
     * Update user profile
     */
    public function update(Request $request): JsonResponse
    {
        try {
            $user = $request->user();

            $validatedData = $request->validate([
                'full_name'     => 'sometimes|required|string|max:255',
                'phone'         => 'sometimes|nullable|string|max:20',
                'date_of_birth' => 'sometimes|nullable|date|before:today',
            ]);

            $user->update($validatedData);

            return response()->json([
                'status'  => 'success',
                'data'    => $user,
                'message' => 'Profile updated successfully',
            ]);
        } catch (ValidationException $e) {
            return response()->json([
                'status'  => 'error',
                'message' => 'Validation failed',
                'errors'  => $e->errors(),
            ], 422);
        } catch (\Exception $e) {
            return response()->json([
                'status'  => 'error',
                'message' => 'Failed to update profile',
                'error'   => $e->getMessage(),
            ], 500);
        }
    }

    /**
     * Upload profile avatar via Cloudinary
     */
    public function uploadAvatar(Request $request): JsonResponse
    {
        try {
            $request->validate([
                'avatar' => 'required|image|mimes:jpeg,png,jpg,gif,webp',
            ]);

            $user = $request->user();

            $cloudinary = $this->getCloudinary();

            // Delete old avatar from Cloudinary if it has a public_id stored
            if ($user->avatar_public_id) {
                try {
                    $cloudinary->uploadApi()->destroy($user->avatar_public_id);
                } catch (\Exception $e) {
                    // ignore delete error
                }
            }

            // Upload new avatar
            $result = $cloudinary->uploadApi()->upload(
                $request->file('avatar')->getRealPath(),
                [
                    'folder'         => 'shopmart/avatars',
                    'public_id'      => 'user_' . $user->id,
                    'overwrite'      => true,
                    'resource_type'  => 'image',
                    'transformation' => [
                        ['width' => 400, 'height' => 400, 'crop' => 'fill', 'gravity' => 'face'],
                    ],
                ]
            );

            $avatarUrl      = $result['secure_url'];
            $avatarPublicId = $result['public_id'];

            $user->update([
                'avatar'           => $avatarUrl,
                'avatar_public_id' => $avatarPublicId,
            ]);

            return response()->json([
                'status'  => 'success',
                'data'    => [
                    'avatar_url' => $avatarUrl,
                    'avatar'     => $avatarUrl,
                ],
                'message' => 'Avatar uploaded successfully',
            ]);
        } catch (ValidationException $e) {
            return response()->json([
                'status'  => 'error',
                'message' => 'Validation failed',
                'errors'  => $e->errors(),
            ], 422);
        } catch (\Exception $e) {
            return response()->json([
                'status'  => 'error',
                'message' => 'Failed to upload avatar',
                'error'   => $e->getMessage(),
            ], 500);
        }
    }

    /**
     * Delete profile avatar
     */
    public function deleteAvatar(Request $request): JsonResponse
    {
        try {
            $user = $request->user();

            if ($user->avatar_public_id) {
                try {
                    $this->getCloudinary()->uploadApi()->destroy($user->avatar_public_id);
                } catch (\Exception $e) {
                    // ignore
                }
            }

            $user->update(['avatar' => null, 'avatar_public_id' => null]);

            return response()->json([
                'status'  => 'success',
                'message' => 'Avatar deleted successfully',
            ]);
        } catch (\Exception $e) {
            return response()->json([
                'status'  => 'error',
                'message' => 'Failed to delete avatar',
                'error'   => $e->getMessage(),
            ], 500);
        }
    }

    /**
     * Update user password
     */
    public function updatePassword(Request $request): JsonResponse
    {
        try {
            $user = $request->user();

            $validatedData = $request->validate([
                'current_password'          => 'required|string',
                'new_password'              => 'required|string|min:8',
                'new_password_confirmation' => 'required|string|same:new_password',
            ]);

            if (!password_verify($validatedData['current_password'], $user->password_hash)) {
                return response()->json([
                    'status'  => 'error',
                    'message' => 'Current password is incorrect',
                    'errors'  => ['current_password' => ['Current password is incorrect']],
                ], 422);
            }

            $user->update(['password_hash' => bcrypt($validatedData['new_password'])]);

            $currentTokenId = $user->currentAccessToken()?->id;
            if ($currentTokenId) {
                $user->tokens()->where('id', '!=', $currentTokenId)->delete();
            } else {
                $user->tokens()->delete();
            }

            return response()->json([
                'status'  => 'success',
                'message' => 'Password updated successfully',
            ]);
        } catch (ValidationException $e) {
            return response()->json([
                'status'  => 'error',
                'message' => 'Validation failed',
                'errors'  => $e->errors(),
            ], 422);
        } catch (\Exception $e) {
            return response()->json([
                'status'  => 'error',
                'message' => 'Failed to update password',
                'error'   => $e->getMessage(),
            ], 500);
        }
    }
}
