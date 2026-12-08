import { expect, test } from '@playwright/test';

test('sign in, deploy two versions, and restore the previous image', async ({ page }) => {
  await page.goto('/login');
  await page.getByLabel('Email', { exact: true }).fill('smoke@example.test');
  await page.getByLabel('Password', { exact: true }).fill('SmokeTestPass!2026');
  await page.getByRole('button', { name: 'Sign in', exact: true }).click();
  await expect(page.getByRole('heading', { name: 'Overview', exact: true })).toBeVisible();
  await page.getByRole('link', { name: 'Applications', exact: true }).click();
  await page.getByRole('link', { name: 'Smoke App', exact: true }).click();
  for (let i = 0; i < 2; i++) {
    await page.getByRole('button', { name: 'Deploy', exact: true }).click();
    const deployed = page.waitForResponse((response) => response.url().endsWith('/deploy') && response.request().method() === 'POST');
    await page.getByRole('button', { name: 'Deploy', exact: true }).last().click();
    expect((await deployed).status()).toBe(202);
    await expect(page.getByRole('heading', { name: 'Trigger deployment?' })).not.toBeVisible();
  }
  await page.getByRole('link', { name: 'Open deployments' }).click();
  await expect(page.getByText('success', { exact: true })).toHaveCount(2);
  await page.getByRole('link', { name: 'Smoke App', exact: true }).first().click();
  await page.getByRole('button', { name: 'Rollback previous success' }).click();
  const rolledBack = page.waitForResponse((response) => response.url().endsWith('/rollback') && response.request().method() === 'POST');
  await page.getByRole('button', { name: 'Rollback', exact: true }).click();
  expect((await rolledBack).status()).toBe(202);
  await page.getByRole('link', { name: 'Deployments', exact: true }).click();
  await expect(page.getByText('rolled_back', { exact: true })).toBeVisible();
  await page.getByRole('button', { name: 'Sign out' }).click();
  await expect(page.getByRole('heading', { name: 'Sign in' })).toBeVisible();
});

test('MFA login rejects a missing factor and consumes a recovery code once', async ({ page }) => {
  await page.goto('/login');
  await page.getByLabel('Email', { exact: true }).fill('mfa@example.test');
  await page.getByLabel('Password', { exact: true }).fill('SmokeTestPass!2026');
  await page.getByRole('button', { name: 'Sign in', exact: true }).click();
  await expect(page.getByText('Enter a valid authenticator code or unused recovery code.')).toBeVisible();
  await page.getByLabel('Authenticator or recovery code (if enabled)').fill('smoke-recovery-code');
  await page.getByRole('button', { name: 'Sign in', exact: true }).click();
  await expect(page.getByRole('heading', { name: 'Overview', exact: true })).toBeVisible();
  await page.getByRole('button', { name: 'Sign out' }).click();
  await page.getByLabel('Email', { exact: true }).fill('mfa@example.test');
  await page.getByLabel('Password', { exact: true }).fill('SmokeTestPass!2026');
  await page.getByLabel('Authenticator or recovery code (if enabled)').fill('smoke-recovery-code');
  await page.getByRole('button', { name: 'Sign in', exact: true }).click();
  await expect(page.getByText('Enter a valid authenticator code or unused recovery code.')).toBeVisible();
});
