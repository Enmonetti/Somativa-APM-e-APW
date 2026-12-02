# MangeFlix — Frontend (Projeto 3 · Premium)

Interface em **Vue 3 (Vite)** + **Vue Router** + **Axios**, com menu lateral, tema claro/escuro,
modal de detalhes e testes **end-to-end com Playwright**.

## Como rodar

Com o backend rodando:

```bat
npm install
npm run dev
```

Abra `http://localhost:5173`. Para outra URL da API, copie `.env.example` para `.env` e ajuste `VITE_API_URL`.

## Testes end-to-end

```bat
npm run test:e2e:instalar     (só na primeira vez: baixa o Chromium)
npm run test:e2e
```

Os testes rodam em **desktop e celular (Pixel 5)** e usam uma API simulada (`e2e/api-falsa.js`),
então não precisam do backend nem alteram o banco. Cobrem: cadastro, login (sucesso e erro), proteção de rotas,
logout, catálogo, favoritar/remover, tela de favoritos vazia, busca e filtros, modal, layout responsivo e tema.

## Estrutura

```
src/
  main.js · App.vue · style.css (tema claro/escuro por variáveis CSS)
  router/index.js        rotas e proteção por login
  stores/auth.js         sessão (access, refresh, usuário)
  services/              api.js (Axios + renovação automática de token), filmesService.js, erros.js
  composables/           useToast.js (avisos), useTema.js (claro/escuro)
  components/            Navbar (menu lateral → barra inferior no celular), FilmeCard, FilmeModal,
                         SkeletonCard, EstadoVazio, AuthShell, SenhaInput, ToastHost, Icone
  views/                 LoginView, CadastroView, FilmesView, FavoritosView
e2e/                     testes Playwright + API simulada
Dockerfile · nginx.conf  (CI/CD: `.github/workflows/frontend.yml`, na raiz do repositório)
```

## Destaques de UX e acessibilidade

- **Menu lateral** no desktop que vira **barra de abas inferior** no celular.
- **Tema claro/escuro** (segue o sistema na primeira visita e é lembrado depois).
- **Skeleton loading**, estados vazios com ilustração e **modal** de detalhes (ESC fecha, foco no botão de fechar).
- Favorito = **coração preenchido com gradiente + borda rosa**; botões com `aria-label` e `aria-pressed`.
- Cadastro com **medidor de força da senha** e botão mostrar/ocultar senha.
- Busca com *debounce*, filtro por gênero e ordenação; respostas atrasadas são descartadas.
- Respeita `prefers-reduced-motion`.

## CI/CD (GitHub Actions)

`.github/workflows/frontend.yml` (raiz do repositório): **build** → **testes e2e** em todo push/PR para `main` e `dev`;
em push na `main`, publica a imagem Docker (nginx) no `ghcr.io`.
