<?php

namespace App\Enums;

enum ApplicationEnvironment: string
{
    case Development = 'development';
    case Staging = 'staging';
    case Production = 'production';
}
