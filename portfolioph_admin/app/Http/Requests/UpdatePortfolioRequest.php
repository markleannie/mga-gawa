<?php

namespace App\Http\Requests;

use Illuminate\Foundation\Http\FormRequest;

class UpdatePortfolioRequest extends FormRequest
{
    public function authorize(): bool
    {
        return $this->user()?->can('update', $this->route('portfolio')) ?? false;
    }

    public function rules(): array
    {
        $portfolioId = $this->route('portfolio')->getKey();

        return [
            'title' => ['sometimes', 'string', 'max:255'],
            'slug' => ['sometimes', 'string', 'max:255', "unique:portfolios,slug,{$portfolioId}"],
            'description' => ['nullable', 'string', 'max:1000'],
            'status' => ['sometimes', 'in:draft,pending'],
            'images' => ['nullable', 'array', 'max:10'],
            'revision' => ['sometimes', 'integer', 'min:1'],
        ];
    }
}
