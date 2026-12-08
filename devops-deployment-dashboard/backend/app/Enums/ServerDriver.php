<?php

namespace App\Enums;

enum ServerDriver: string
{
    case Ssh = 'ssh';
    case Local = 'local';
    case Fake = 'fake';
}
