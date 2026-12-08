<?php

use Illuminate\Auth\Access\AuthorizationException;
use Illuminate\Auth\AuthenticationException;
use Illuminate\Foundation\Application;
use Illuminate\Foundation\Configuration\Exceptions;
use Illuminate\Foundation\Configuration\Middleware;
use Illuminate\Http\Request;
use Illuminate\Validation\ValidationException;
use Symfony\Component\HttpKernel\Exception\HttpExceptionInterface;
use Symfony\Component\HttpKernel\Exception\NotFoundHttpException;

return Application::configure(basePath: dirname(__DIR__))
    ->withRouting(
        web: __DIR__.'/../routes/web.php',
        api: __DIR__.'/../routes/api.php',
        commands: __DIR__.'/../routes/console.php',
        health: '/up',
    )
    ->withMiddleware(function (Middleware $middleware): void {
        // Only the nginx container may set X-Forwarded-* headers. Default to
        // loopback so `php artisan serve` still works on the host. Override with
        // TRUSTED_PROXIES (the Compose subnet) in .env.
        $middleware->trustProxies(
            at: array_values(array_filter(explode(',', (string) env('TRUSTED_PROXIES', '127.0.0.1,::1')))),
        );
        $middleware->statefulApi();
        // There is no `login` route to redirect a guest to: nginx serves the SPA,
        // which authenticates in the browser. Left at its default, Authenticate
        // resolves route('login') while building the exception, so any request
        // that does not send `Accept: application/json` got a 500 from the missing
        // route instead of the 401 envelope below. Returning null keeps every
        // unauthenticated response a 401.
        $middleware->redirectGuestsTo(fn (): ?string => null);
        $middleware->validateCsrfTokens(except: [
            'api/webhooks/*',
        ]);
        $middleware->throttleApi('60,1');
    })
    ->withExceptions(function (Exceptions $exceptions): void {
        $exceptions->shouldRenderJsonWhen(function (Request $request, Throwable $e) {
            return $request->is('api/*') || $request->expectsJson();
        });

        $exceptions->render(function (Throwable $e, Request $request) {
            if (! $request->is('api/*') && ! $request->expectsJson()) {
                return null;
            }

            if ($e instanceof ValidationException) {
                return response()->json([
                    'success' => false,
                    'message' => 'Validation failed.',
                    'code' => 'VALIDATION_ERROR',
                    'errors' => $e->errors(),
                ], 422);
            }

            if ($e instanceof AuthenticationException) {
                return response()->json([
                    'success' => false,
                    'message' => 'Unauthenticated.',
                    'code' => 'UNAUTHENTICATED',
                ], 401);
            }

            if ($e instanceof AuthorizationException) {
                return response()->json([
                    'success' => false,
                    'message' => 'This action is unauthorized.',
                    'code' => 'FORBIDDEN',
                ], 403);
            }

            if ($e instanceof NotFoundHttpException) {
                return response()->json([
                    'success' => false,
                    'message' => 'Resource not found.',
                    'code' => 'NOT_FOUND',
                ], 404);
            }

            $status = $e instanceof HttpExceptionInterface ? $e->getStatusCode() : 500;
            $message = $status >= 500
                ? 'An unexpected error occurred.'
                : ($e->getMessage() !== '' ? $e->getMessage() : 'Request failed.');

            if ($status >= 500) {
                report($e);
            }

            return response()->json([
                'success' => false,
                'message' => $message,
                'code' => $status >= 500 ? 'SERVER_ERROR' : 'HTTP_ERROR',
            ], $status);
        });
    })->create();
