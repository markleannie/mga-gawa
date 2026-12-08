<?php

namespace App\Http\Requests;

class UpdateApplicationRequest extends StoreApplicationRequest
{
    public function authorize(): bool
    {
        $application = $this->route('application');

        return $this->user()?->can('update', $application) ?? false;
    }

    public function rules(): array
    {
        $rules = parent::rules();
        $rules['name'] = ['sometimes', 'string', 'max:120'];
        $rules['branch'] = ['sometimes', 'string', 'max:100', 'regex:/^[A-Za-z0-9._\\/-]+$/'];
        $rules['docker_container'] = ['sometimes', 'string', 'max:127', 'regex:/^[A-Za-z0-9][A-Za-z0-9_.-]*$/'];
        $rules['deployment_path'] = [
            'sometimes',
            'string',
            'max:255',
            static function (string $attribute, mixed $value, \Closure $fail): void {
                self::guardDeploymentPath($value, $fail);
            },
        ];
        $rules['server_id'] = ['sometimes', 'exists:servers,id'];
        $rules['environment'] = ['sometimes', $rules['environment'][1]];

        return $rules;
    }
}
