import { defineConfig, devices } from '@playwright/test'

// Os testes end-to-end sobem o frontend e SIMULAM a API (veja e2e/api-falsa.js),
// então não precisam do backend rodando e nunca mexem no banco de verdade.
const PORTA = 5174

export default defineConfig({
  testDir: './e2e',
  timeout: 30_000,
  retries: process.env.CI ? 1 : 0,
  reporter: process.env.CI ? [['list'], ['html', { open: 'never' }]] : 'list',
  use: {
    baseURL: `http://localhost:${PORTA}`,
    trace: 'retain-on-failure',
  },
  projects: [
    { name: 'desktop', use: { ...devices['Desktop Chrome'] } },
    { name: 'celular', use: { ...devices['Pixel 5'] } },
  ],
  webServer: {
    command: `npm run dev -- --port ${PORTA} --strictPort`,
    url: `http://localhost:${PORTA}`,
    reuseExistingServer: false,
    timeout: 60_000,
    env: { VITE_API_URL: `http://localhost:${PORTA}/api` },
  },
})
