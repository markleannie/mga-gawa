<?php

namespace App\Http\Controllers;

use App\Services\GitHub\WebhookProcessor;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Log;
use RuntimeException;

class WebhookController extends Controller
{
    public function github(Request $request, WebhookProcessor $processor)
    {
        try {
            $processor->handle($request);
        } catch (RuntimeException $e) {
            Log::notice('webhook.rejected', ['reason' => $e->getMessage()]);
            $code = str_contains($e->getMessage(), 'Duplicate') ? 'WEBHOOK_REPLAY' : 'WEBHOOK_REJECTED';
            $status = $code === 'WEBHOOK_REPLAY' ? 409 : 403;

            return $this->fail('Webhook rejected.', $code, $status);
        }

        return $this->ok(null, 'Webhook accepted.');
    }
}
