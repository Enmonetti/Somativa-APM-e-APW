import { expect, test } from '@playwright/test'
import { EMAIL, mockarApi, SENHA_CORRETA } from './api-falsa.js'

async function entrar(page, senha = SENHA_CORRETA) {
  await page.goto('/login')
  await page.getByLabel('Usuário ou e-mail').fill(EMAIL)
  await page.getByLabel('Senha', { exact: true }).fill(senha)
  await page.getByRole('button', { name: 'Entrar' }).click()
}

test.beforeEach(async ({ page }) => {
  await mockarApi(page)
})

test.describe('Autenticação', () => {
  test('rotas protegidas redirecionam para o login', async ({ page }) => {
    await page.goto('/favoritos')
    await expect(page).toHaveURL(/\/login/)
  })

  test('mostra erros de validação quando o login está vazio', async ({ page }) => {
    await page.goto('/login')
    await page.getByRole('button', { name: 'Entrar' }).click()
    await expect(page.getByText('Informe seu usuário ou e-mail.')).toBeVisible()
    await expect(page.getByText('Informe sua senha.')).toBeVisible()
  })

  test('mostra mensagem de erro para credenciais inválidas', async ({ page }) => {
    await entrar(page, 'senha-errada')
    await expect(page.getByRole('alert')).toContainText('Usuário ou senha inválidos.')
    await expect(page).toHaveURL(/\/login/)
  })

  test('cadastro valida campos e leva ao login com mensagem de sucesso', async ({ page }) => {
    await page.goto('/cadastro')

    await page.getByRole('button', { name: 'Cadastrar' }).click()
    await expect(page.getByText('Informe seu nome.')).toBeVisible()

    await page.getByLabel('Nome').fill('Ana Teste')
    await page.getByLabel('E-mail').fill(EMAIL)
    await page.getByLabel('Senha', { exact: true }).fill(SENHA_CORRETA)
    await page.getByLabel('Confirmar senha').fill('outra-senha-123')
    await page.getByRole('button', { name: 'Cadastrar' }).click()
    await expect(page.getByText('As senhas não conferem.')).toBeVisible()

    await page.getByLabel('Confirmar senha').fill(SENHA_CORRETA)
    await page.getByRole('button', { name: 'Cadastrar' }).click()
    await expect(page.getByText('Conta criada com sucesso! Redirecionando')).toBeVisible()
    await expect(page).toHaveURL(/\/login\?cadastro=ok/)
    await expect(page.getByRole('status')).toContainText('Conta criada com sucesso!')
  })

  test('login leva ao catálogo e o logout volta ao login', async ({ page }) => {
    await entrar(page)
    await expect(page).toHaveURL(/\/filmes/)
    await expect(page.getByRole('heading', { name: /Olá, Ana/ })).toBeVisible()

    await page.getByRole('button', { name: 'Sair' }).click()
    await expect(page).toHaveURL(/\/login/)

    // depois do logout, o catálogo volta a exigir login
    await page.goto('/filmes')
    await expect(page).toHaveURL(/\/login/)
  })
})

test.describe('Catálogo e favoritos', () => {
  test.beforeEach(async ({ page }) => {
    await entrar(page)
    await expect(page.getByRole('button', { name: 'Ver detalhes de Matrix' })).toBeVisible()
  })

  test('exibe os filmes em cards', async ({ page }) => {
    await expect(page.getByRole('heading', { name: 'Matrix', level: 3 })).toBeVisible()
    await expect(page.getByRole('heading', { name: 'Mad Max', level: 3 })).toBeVisible()
    await expect(page.getByRole('heading', { name: 'Toy Story', level: 3 })).toBeVisible()
  })

  test('favoritar e remover pelo catálogo, com diferenciação visual', async ({ page }) => {
    const adicionar = page.getByRole('button', { name: 'Adicionar Matrix aos favoritos' })
    await adicionar.click()

    await expect(page.getByText('"Matrix" foi adicionado aos favoritos!')).toBeVisible()
    const remover = page.getByRole('button', { name: 'Remover Matrix dos favoritos' })
    await expect(remover).toHaveAttribute('aria-pressed', 'true')
    await expect(remover).toHaveClass(/ativo/)

    await remover.click()
    await expect(page.getByRole('button', { name: 'Adicionar Matrix aos favoritos' })).toHaveAttribute('aria-pressed', 'false')
  })

  test('a tela de favoritos lista os filmes e mostra mensagem quando está vazia', async ({ page }) => {
    await page.getByRole('link', { name: 'Meus favoritos', exact: true }).click()
    await expect(page.getByText('Você ainda não tem favoritos')).toBeVisible()

    await page.getByRole('link', { name: 'Catálogo', exact: true }).click()
    await page.getByRole('button', { name: 'Adicionar Mad Max aos favoritos' }).click()
    await expect(page.getByText('"Mad Max" foi adicionado aos favoritos!')).toBeVisible()

    await page.getByRole('link', { name: 'Meus favoritos', exact: true }).click()
    await expect(page.getByRole('heading', { name: 'Mad Max' })).toBeVisible()

    await page.getByRole('button', { name: 'Remover Mad Max dos favoritos' }).click()
    await expect(page.getByText('Você ainda não tem favoritos')).toBeVisible()
  })

  test('busca e filtro por gênero atualizam o catálogo', async ({ page }) => {
    await page.getByPlaceholder(/Buscar por título/).fill('toy')
    await expect(page.getByRole('heading', { name: 'Toy Story', level: 3 })).toBeVisible()
    await expect(page.getByRole('heading', { name: 'Matrix', level: 3 })).toHaveCount(0)

    await page.getByPlaceholder(/Buscar por título/).fill('')
    await page.getByRole('button', { name: 'Ação', exact: true }).click()
    await expect(page.getByRole('heading', { name: 'Mad Max', level: 3 })).toBeVisible()
    await expect(page.getByRole('heading', { name: 'Matrix', level: 3 })).toHaveCount(0)
  })

  test('o modal mostra os detalhes e fecha com ESC', async ({ page }) => {
    await page.getByRole('button', { name: 'Ver detalhes de Matrix' }).click()
    const modal = page.getByRole('dialog')
    await expect(modal).toBeVisible()
    await expect(modal).toContainText('Um programador descobre a simulação.')

    await modal.getByRole('button', { name: 'Adicionar aos favoritos' }).click()
    await expect(modal.getByRole('button', { name: 'Remover dos favoritos' })).toBeVisible()

    await page.keyboard.press('Escape')
    await expect(modal).toHaveCount(0)
  })
})

test.describe('Responsividade e tema', () => {
  test('no celular o menu vira uma barra inferior', async ({ page }) => {
    await page.setViewportSize({ width: 390, height: 800 })
    await entrar(page)
    const menu = page.getByRole('complementary')
    await expect(menu).toBeVisible()
    await expect(page.getByRole('navigation', { name: 'Navegação principal' })).toBeVisible()
    const caixa = await menu.boundingBox()
    expect(caixa.y).toBeGreaterThan(600)
  })

  test('no desktop o menu fica na lateral esquerda', async ({ page }) => {
    await page.setViewportSize({ width: 1280, height: 800 })
    await entrar(page)
    const caixa = await page.getByRole('complementary').boundingBox()
    expect(caixa.x).toBeLessThan(10)
    expect(caixa.y).toBeLessThan(10)
    expect(caixa.height).toBeGreaterThan(700)
  })

  test('alternar o tema muda o atributo do documento e é lembrado', async ({ page }) => {
    await entrar(page)
    const html = page.locator('html')
    const antes = await html.getAttribute('data-tema')
    await page.getByRole('button', { name: /Mudar para o tema/ }).click()
    const depois = await html.getAttribute('data-tema')
    expect(depois).not.toBe(antes)

    await page.reload()
    await expect(html).toHaveAttribute('data-tema', depois)
  })
})
