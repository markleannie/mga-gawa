<?php

namespace App\Services;

use App\Models\Portfolio;
use App\Models\PortfolioItem;
use App\Models\User;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Gate;
use Illuminate\Validation\Rule;

class SyncService
{
    public function record(int $userId, string $entity, int $id, array $payload): void
    {
        DB::table('sync_events')->insert(['user_id' => $userId, 'entity' => $entity, 'entity_id' => $id, 'payload' => json_encode($payload, JSON_THROW_ON_ERROR), 'created_at' => now()]);
    }

    public function apply(User $user, array $op): array
    {
        return DB::transaction(function () use ($user, $op) {
            abort_unless(User::whereKey($user->id)->lockForUpdate()->firstOrFail()->is_active, 403, 'Account inactive.');
            $hash = hash('sha256', json_encode($op, JSON_THROW_ON_ERROR));
            $receipt = DB::table('sync_receipts')->where('user_id', $user->id)->where('operation_id', $op['operation_id'])->first();
            if ($receipt) {
                abort_unless(hash_equals($receipt->request_hash, $hash), 409, 'Operation ID reused with different content.');

                return json_decode($receipt->response, true);
            }
            $entity = $op['entity'];
            $action = $op['action'];
            $data = $op['payload'] ?? [];
            if ($entity === 'resume') {
                $result = $this->document($user, $op);
            } else {
                if ($entity === 'portfolio') {
                    $model = isset($op['entity_id']) ? Portfolio::withTrashed()->findOrFail($op['entity_id']) : new Portfolio;
                    if ($model->exists) {
                        Gate::forUser($user)->authorize($action === 'restore' ? 'restore' : 'update', $model);
                    }
                    $validated = validator($data, ['title' => ($action === 'create' ? 'required' : 'sometimes').'|string|max:255', 'slug' => 'nullable|string|max:255', 'description' => 'nullable|string|max:1000', 'status' => 'sometimes|in:draft,pending', 'images' => 'nullable|array|max:10', 'client_id' => 'sometimes|uuid', 'template_id' => 'nullable|string|max:255', 'is_public' => 'sometimes|boolean', 'custom_url' => 'nullable|url|max:255'])->validate();
                    if (isset($validated['slug'])) {
                        validator(['slug' => $validated['slug']], ['slug' => [Rule::unique('portfolios', 'slug')->ignore($model->id)]])->validate();
                    }
                    if ($action === 'create') {
                        $model->forceFill(['user_id' => $user->id, 'client_id' => $data['client_id'] ?? $op['operation_id']]);
                    }
                } else {
                    $parent = Portfolio::findOrFail($data['portfolio_id'] ?? 0);
                    Gate::forUser($user)->authorize('update', $parent);
                    $model = isset($op['entity_id']) ? PortfolioItem::withTrashed()->where('portfolio_id', $parent->id)->where('type', 'project')->findOrFail($op['entity_id']) : new PortfolioItem;
                    $validated = validator($data, ['content' => ($action === 'create' ? 'required' : 'sometimes').'|array', 'position' => 'sometimes|integer|min:0', 'client_id' => 'sometimes|uuid'])->validate();
                    if (isset($validated['content'])) {
                        validator($validated['content'], ['title' => 'required|string|max:255', 'description' => 'nullable|string|max:10000'])->validate();
                    }
                    if ($action === 'create') {
                        $model->forceFill(['portfolio_id' => $parent->id, 'type' => 'project', 'client_id' => $data['client_id'] ?? $op['operation_id']]);
                    }
                }
                if ($model->exists && isset($validated['client_id'])) {
                    abort_unless($validated['client_id'] === $model->client_id, 422, 'Client identity cannot change.');
                    unset($validated['client_id']);
                }
                if ($action === 'create') {
                    abort_if($model->exists, 409, 'Already exists.');
                    $duplicate = $entity === 'portfolio' ? Portfolio::withTrashed()->where('user_id', $user->id)->where('client_id', $model->client_id)->exists() : PortfolioItem::withTrashed()->where('portfolio_id', $parent->id)->where('client_id', $model->client_id)->exists();
                    abort_if($duplicate, 409, 'This client record already exists. Pull its current revision.');
                    $model->fill($validated);
                    $model->revision = 1;
                    $model->save();
                } else {
                    abort_unless(isset($op['revision']) && (int) $op['revision'] === $model->revision, 409, 'Revision conflict. Pull remote changes before retrying.');
                    $model->revision++;
                    if ($action === 'delete') {
                        abort_if($model->trashed(), 409, 'Already deleted.');
                        $model->save();
                        $model->delete();
                    } elseif ($action === 'restore') {
                        abort_unless($model->trashed(), 409, 'Not deleted.');
                        $model->restore();
                    } else {
                        abort_if($model->trashed(), 409, 'Record deleted.');
                        $model->fill($validated);
                        if ($entity === 'portfolio') {
                            $model->forceFill(['status' => $validated['status'] ?? 'draft', 'reviewed_at' => null, 'reviewer_id' => null, 'rejection_reason' => null]);
                        }
                        $model->save();
                    }
                }
                if ($entity === 'project' && $parent->status !== 'draft') {
                    $parent->forceFill(['status' => 'draft', 'reviewed_at' => null, 'reviewer_id' => null, 'rejection_reason' => null, 'revision' => $parent->revision + 1])->save();
                    $this->record($user->id, 'portfolio', $parent->id, $parent->fresh()->toArray());
                }
                $result = $model->fresh()->toArray();
                if ($entity === 'project') {
                    $result['_portfolio_revision'] = $parent->revision;
                }
            }
            $this->record($user->id, $entity, $result['id'], $result);
            DB::table('sync_receipts')->insert(['user_id' => $user->id, 'operation_id' => $op['operation_id'], 'request_hash' => $hash, 'response' => json_encode($result, JSON_THROW_ON_ERROR), 'created_at' => now(), 'updated_at' => now()]);

            return $result;
        });
    }

    private function document(User $user, array $op): array
    {
        abort_unless(in_array($op['action'], ['create', 'update']), 422, 'Resume supports create/update.');
        $content = validator($op['payload'] ?? [], ['content' => 'required|array:education,work_experience,certifications,skills,contacts,skills_tracker,reflections,achievements,essays,profile', 'content.education' => 'sometimes|array|max:200', 'content.work_experience' => 'sometimes|array|max:200', 'content.certifications' => 'sometimes|array|max:200', 'content.skills' => 'sometimes|array|max:200', 'content.contacts' => 'sometimes|array|max:200', 'content.skills_tracker' => 'sometimes|array|max:200', 'content.reflections' => 'sometimes|array|max:200', 'content.achievements' => 'sometimes|array|max:200', 'content.essays' => 'sometimes|array|max:200', 'content.profile' => 'sometimes|array:full_name,bio,phone_number,location,website_url', 'content.profile.full_name' => 'nullable|string|max:255', 'content.profile.bio' => 'nullable|string|max:500', 'content.profile.location' => 'nullable|string|max:255'])->validate()['content'];
        abort_if(strlen(json_encode($content)) > 1048576, 422, 'Resume payload exceeds 1 MB.');
        $rules = [
            'education' => ['institution' => 'required|string|max:255', 'degree' => 'required|string|max:255', 'field_of_study' => 'required|string|max:255'],
            'work_experience' => ['company' => 'required|string|max:255', 'job_title' => 'required|string|max:255'],
            'certifications' => ['name' => 'required|string|max:255', 'issuing_organization' => 'required|string|max:255'],
            'skills' => ['name' => 'required|string|max:255', 'category' => 'required|string|max:255'],
            'contacts' => ['platform' => 'required|string|max:255', 'url' => 'required|string|max:2000'],
            'skills_tracker' => ['name' => 'required|string|max:255', 'category' => 'required|string|max:255', 'date_added' => 'required|string'],
            'reflections' => ['title' => 'required|string|max:255', 'content' => 'required|string|max:100000', 'reflection_date' => 'required|string', 'project_client_id' => 'nullable|uuid'],
            'achievements' => ['title' => 'required|string|max:255', 'description' => 'required|string|max:10000', 'date_achieved' => 'required|string'],
            'essays' => ['title' => 'required|string|max:255', 'content' => 'required|string|max:100000', 'category' => 'required|string|max:255'],
        ];
        foreach ($rules as $table => $required) {
            foreach ($content[$table] ?? [] as $row) {
                validator($row, $required + ['sync_key' => 'required|uuid', 'created_at' => 'required|string', 'updated_at' => 'required|string'])->validate();
            }
        }

        $row = DB::table('account_documents')->where('user_id', $user->id)->where('kind', 'resume')->first();
        if ($row) {
            abort_unless(($op['revision'] ?? null) === $row->revision, 409, 'Revision conflict.');
        } else {
            abort_unless($op['action'] === 'create', 404, 'Resume not found.');
        }
        $revision = ($row->revision ?? 0) + 1;
        if ($row) {
            DB::table('account_documents')->where('id', $row->id)->update(['content' => json_encode($content), 'revision' => $revision, 'updated_at' => now()]);
        } else {
            $id = DB::table('account_documents')->insertGetId(['user_id' => $user->id, 'kind' => 'resume', 'content' => json_encode($content), 'revision' => $revision, 'created_at' => now(), 'updated_at' => now()]);
        }

        return ['id' => $row->id ?? $id, 'user_id' => $user->id, 'content' => $content, 'revision' => $revision];
    }

    public function pull(User $user, int $cursor, int $limit): array
    {
        return DB::transaction(function () use ($user, $cursor, $limit) {
            abort_unless(User::whereKey($user->id)->lockForUpdate()->firstOrFail()->is_active, 403, 'Account inactive.');
            // Bootstrap existing records once, inside the same account lock as writes.
            if (! DB::table('sync_events')->where('user_id', $user->id)->exists()) {
                foreach (Portfolio::withTrashed()->where('user_id', $user->id)->get() as $p) {
                    $this->record($user->id, 'portfolio', $p->id, $p->toArray());
                    foreach (PortfolioItem::withTrashed()->where('portfolio_id', $p->id)->where('type', 'project')->get() as $item) {
                        $this->record($user->id, 'project', $item->id, $item->toArray());
                    }
                }
            }
            $rows = DB::table('sync_events')->where('user_id', $user->id)->where('id', '>', $cursor)->orderBy('id')->limit($limit + 1)->get();
            $more = $rows->count() > $limit;
            $rows = $rows->take($limit);

            return ['data' => $rows->map(fn ($r) => ['cursor' => $r->id, 'entity' => $r->entity, 'entity_id' => $r->entity_id, 'payload' => json_decode($r->payload, true)])->values(), 'cursor' => $rows->last()->id ?? $cursor, 'has_more' => $more];
        });
    }
}
