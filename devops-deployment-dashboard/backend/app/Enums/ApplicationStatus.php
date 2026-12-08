<?php

namespace App\Enums;

enum ApplicationStatus: string
{
    case Online = 'online';
    case Offline = 'offline';
    case Unknown = 'unknown';
}
