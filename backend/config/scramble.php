<?php
return [
    'api_path' => 'api/v1',
    'api_domain' => env('APP_URL', 'http://localhost:8080'),
    'ui' => ['enabled' => true, 'path' => 'docs/api'],
    'info' => [
        'title' => 'BoviControl API',
        'description' => 'Plataforma de inteligência financeira para pecuária de corte.',
        'version' => '1.0.0',
    ],
    'servers' => [
        'local' => ['url' => 'http://localhost:8080', 'description' => 'Local'],
        'production' => ['url' => 'https://api.bovicontrol.com.br', 'description' => 'Production'],
    ],
];
