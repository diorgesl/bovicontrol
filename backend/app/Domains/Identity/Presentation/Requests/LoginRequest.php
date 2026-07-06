<?php
declare(strict_types=1);
namespace App\Domains\Identity\Presentation\Requests;
use Illuminate\Foundation\Http\FormRequest;
final class LoginRequest extends FormRequest
{
    public function rules(): array
    {
        return [
            'email' => ['required', 'email', 'max:255'],
            'password' => ['required', 'string', 'min:8'],
            'tenant_slug' => ['required', 'string', 'max:100'],
        ];
    }
}
