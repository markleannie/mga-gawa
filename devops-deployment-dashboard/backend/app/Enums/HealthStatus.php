<?php

namespace App\Enums;

enum HealthStatus: string
{
    case Healthy = 'healthy';
    case Unhealthy = 'unhealthy';
    case Unknown = 'unknown';
}
