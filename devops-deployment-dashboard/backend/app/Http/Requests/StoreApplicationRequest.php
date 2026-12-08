<?php

namespace App\Http\Requests;

use App\Enums\ApplicationEnvironment;
use App\Models\Application;
use App\Services\PathGuard;
use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Validation\Rule;

class StoreApplicationRequest extends FormRequest
{
    public function authorize(): bool
    {
        return $this->user()?->can('create', Application::class) ?? false;
    }

    public function rules(): array
    {
        return [
            'name' => ['required', 'string', 'max:120'],
            'description' => ['nullable', 'string'],
            'repository_url' => ['nullable', 'url', 'max:255'],
            'repository_owner' => ['nullable', 'string', 'max:100'],
            'repository_name' => ['nullable', 'string', 'max:100'],
            'branch' => ['required', 'string', 'max:100', 'regex:/^[A-Za-z0-9._\\/-]+$/'],
            'environment' => ['required', Rule::enum(ApplicationEnvironment::class)],
            'docker_image' => ['nullable', 'string', 'max:200'],
            'image_repository' => [
                'nullable',
                'string',
                'max:200',
                'regex:/^[A-Za-z0-9][A-Za-z0-9._\/:@-]*$/',
                static function (string $attribute, mixed $value, \Closure $fail): void {
                    try {
                        PathGuard::imageRepository((string) $value);
                    } catch (\InvalidArgumentException) {
                        $fail('Image repository is not a valid Docker repository reference.');
                    }
                },
            ],
            'docker_container' => ['required', 'string', 'max:127', 'regex:/^[A-Za-z0-9][A-Za-z0-9_.-]*$/'],
            'docker_compose_file' => ['nullable', 'string', 'max:80', 'regex:/^[A-Za-z0-9._-]+\\.ya?ml$/'],
            'health_check_url' => ['nullable', 'url', 'max:255'],
            'health_check_method' => ['nullable', 'in:GET,HEAD'],
            'health_check_timeout' => ['nullable', 'integer', 'min:1', 'max:60'],
            'health_check_interval' => ['nullable', 'integer', 'min:15', 'max:3600'],
            'deployment_path' => [
                'required',
                'string',
                'max:255',
                static function (string $attribute, mixed $value, \Closure $fail): void {
                    self::guardDeploymentPath($value, $fail);
                },
            ],
            'port' => ['nullable', 'integer', 'min:1', 'max:65535'],
            'test_command' => ['nullable', 'in:composer test,php artisan test,npm test,vendor/bin/phpunit'],
            'server_id' => ['required', 'exists:servers,id'],
            'github_token' => ['nullable', 'string'],
            'webhook_secret' => ['nullable', 'string'],
            'assignee_ids' => ['nullable', 'array'],
            'assignee_ids.*' => ['integer', 'exists:users,id'],
        ];
    }

    protected static function guardDeploymentPath(mixed $value, \Closure $fail): void
    {
        try {
            PathGuard::deploymentPath((string) $value);
        } catch (\InvalidArgumentException) {
            $fail('Deployment path is outside the configured deploy root.');
        }
    }
}
