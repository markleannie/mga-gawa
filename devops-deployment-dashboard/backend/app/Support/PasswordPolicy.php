<?php

namespace App\Support;

use Illuminate\Validation\Rules\Password;

/**
 * One password rule set for every write path. A bare `min:12` accepts
 * "aaaaaaaaaaaa", so length alone is not treated as sufficient anywhere in the
 * codebase.
 */
final class PasswordPolicy
{
    /**
     * @return array<int, mixed>
     */
    public static function rules(): array
    {
        $password = Password::min(12)->letters()->mixedCase()->numbers()->symbols();

        if (config('devops.check_leaked_passwords')) {
            $password = $password->uncompromised();
        }

        return [$password];
    }
}
