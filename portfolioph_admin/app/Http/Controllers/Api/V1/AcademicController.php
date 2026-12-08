<?php

namespace App\Http\Controllers\Api\V1;

use App\Models\User;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;

class AcademicController
{
    public function index(Request $r)
    {
        abort_unless(in_array($r->user()->role, ['admin', 'teacher', 'coordinator'], true), 403, 'Staff permission required.');
        $students = User::where('role', 'user')->where('is_active', true)->orderBy('id')->paginate(50);
        $documents = DB::table('account_documents')->whereIn('user_id', $students->pluck('id'))->where('kind', 'resume')->get()->keyBy('user_id');

        return response()->json(['data' => $students->map(function ($user) use ($documents) {
            $content = isset($documents[$user->id]) ? json_decode($documents[$user->id]->content, true) : [];

            return ['id' => $user->id, 'name' => $user->name, 'email' => $user->email, 'section' => $content['profile']['location'] ?? null, 'reflections_count' => count($content['reflections'] ?? []), 'skills_count' => count($content['skills_tracker'] ?? []), 'essays_count' => count($content['essays'] ?? []), 'achievements_count' => count($content['achievements'] ?? [])];
        })->values(), 'next_page' => $students->hasMorePages() ? $students->currentPage() + 1 : null]);
    }
}
