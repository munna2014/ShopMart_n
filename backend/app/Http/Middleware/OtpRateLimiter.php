<?php

namespace App\Http\Middleware;

use Closure;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\RateLimiter;

class OtpRateLimiter
{
    public function handle(Request $request, Closure $next, string $maxAttempts = '3', string $decayMinutes = '15')
    {
        $email = $request->input('email');
        
        if (!$email) {
            return response()->json(['message' => 'Email is required'], 422);
        }

        $emailKey = 'otp_request:' . strtolower(trim($email));
        $ipKey = 'otp_request_ip:' . $request->ip();
        $ipMaxAttempts = max((int) $maxAttempts * 3, 10);
        
        // Check if email or IP rate limit exceeded
        if (RateLimiter::tooManyAttempts($emailKey, (int)$maxAttempts)) {
            $seconds = RateLimiter::availableIn($emailKey);
            $minutes = ceil($seconds / 60);
            
            return response()->json([
                'message' => "Too many OTP requests. Please try again in {$minutes} minute(s).",
                'retry_after' => $seconds,
            ], 429);
        }

        if (RateLimiter::tooManyAttempts($ipKey, $ipMaxAttempts)) {
            $seconds = RateLimiter::availableIn($ipKey);
            $minutes = ceil($seconds / 60);
            
            return response()->json([
                'message' => "Too many OTP requests from this IP. Please try again in {$minutes} minute(s).",
                'retry_after' => $seconds,
            ], 429);
        }

        // Increment rate limiters
        RateLimiter::hit($emailKey, (int)$decayMinutes * 60);
        RateLimiter::hit($ipKey, (int)$decayMinutes * 60);

        return $next($request);
    }
}
