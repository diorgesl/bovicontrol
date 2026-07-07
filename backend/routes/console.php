<?php

use Illuminate\Foundation\Inspiring;
use Illuminate\Support\Facades\Artisan;

Artisan::command('inspire', function () {
    $this->comment(Inspiring::quote());
})->purpose('Display an inspiring quote');

Artisan::command('bovicontrol:version', function () {
    $this->info('BoviControl v0.1.0-alpha — MVP');
    $this->info('Laravel ' . app()->version() . ' / PHP ' . PHP_VERSION);
    $this->info('Environment: ' . app()->environment());
})->purpose('Show BoviControl version');
