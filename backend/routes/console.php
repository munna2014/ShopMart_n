<?php

use Illuminate\Foundation\Inspiring;
use Illuminate\Support\Facades\Artisan;
use Illuminate\Support\Facades\Schedule;

Artisan::command('inspire', function () {
    $this->comment(Inspiring::quote());
})->purpose('Display an inspiring quote');

// Schedule OTP and pending-user cleanup every hour
Schedule::command('otp:cleanup')->hourly()->withoutOverlapping();
Schedule::command('users:cleanup-pending')->hourly()->withoutOverlapping();
