<?php

namespace App\Http\Requests;

use App\Enums\ServerDriver;
use App\Models\Server;
use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Validation\Rule;

class StoreServerRequest extends FormRequest
{
    public function authorize(): bool
    {
        $server = $this->route('server');
        if ($server instanceof Server) {
            return $this->user()?->can('update', $server) ?? false;
        }

        return $this->user()?->can('create', Server::class) ?? false;
    }

    public function rules(): array
    {
        $creating = ! $this->route('server');
        $ssh = $this->input('driver') === ServerDriver::Ssh->value;

        return [
            'name' => ['required', 'string', 'max:120'],
            'host' => ['required', 'string', 'max:255'],
            'ssh_port' => ['nullable', 'integer', 'min:1', 'max:65535'],
            'ssh_user' => ['required', 'string', 'max:64'],
            'ssh_private_key' => [Rule::requiredIf($creating && $ssh), 'nullable', 'string'],
            'host_fingerprint' => [Rule::requiredIf($creating && $ssh), 'nullable', 'string', 'max:128'],
            'driver' => ['required', Rule::enum(ServerDriver::class)],
        ];
    }
}
