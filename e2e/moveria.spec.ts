import { expect, test } from '@playwright/test';

test('abre o painel e não apresenta erro de inicialização do banco', async ({ page }) => {
  const errors: string[] = [];
  page.on('pageerror', (error) => errors.push(error.message));

  await page.goto('/');
  await expect(page.getByText('Painel Moveria', { exact: true })).toBeVisible();
  await expect(page.getByText(/databaseFactory not initialized/i)).toHaveCount(0);
  await expect(page.getByText(/não foi possível carregar/i)).toHaveCount(0);
  expect(errors).toEqual([]);
});

test('cria uma ficha, adiciona um exercício e mantém a ficha após recarregar', async ({ page }) => {
  const errors: string[] = [];
  page.on('pageerror', (error) => errors.push(error.message));

  await page.goto('/');
  await page.getByText('Treinos', { exact: true }).first().click();
  await page.getByRole('button', { name: 'Montar treino' }).click();

  await page.getByLabel(/Nome da ficha/i).fill('QA Treino E2E');
  await page.getByRole('button', { name: 'Adicionar' }).click();
  await page.getByLabel(/Nome do exercício/i).fill('QA Supino E2E');
  await page.getByRole('button', { name: /Adicionar à ficha/i }).click();
  await expect(page.getByText('QA Supino E2E', { exact: true })).toBeVisible();

  await page.getByRole('button', { name: 'Salvar', exact: true }).click();
  await expect(page.getByText('QA Treino E2E', { exact: true })).toBeVisible();
  await page.reload();
  await page.getByText('Treinos', { exact: true }).first().click();
  await expect(page.getByText('QA Treino E2E', { exact: true })).toBeVisible();
  expect(errors).toEqual([]);
});

test('abre os módulos principais sem exceções JavaScript', async ({ page }) => {
  const errors: string[] = [];
  page.on('pageerror', (error) => errors.push(error.message));
  await page.goto('/');

  for (const module of ['Treinos', 'Recuperação', 'Corrida']) {
    await page.getByText(module, { exact: true }).first().click();
    await expect(page.getByText(module, { exact: true }).first()).toBeVisible();
  }

  expect(errors).toEqual([]);
});
