# MangeFlix - Frontend

Site em Vue 3 (Vite), Vue Router e Axios, com testes end-to-end no Playwright.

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

Os testes rodam em desktop e celular (Pixel 5) e usam uma API simulada (`e2e/api-falsa.js`),
então não precisam do backend.

## Estrutura

```
src/
  main.js, App.vue, style.css
  router/index.js        rotas e proteção por login
  stores/auth.js         sessão (access, refresh, usuário)
  services/              api.js (Axios + renovação automática de token), filmesService.js, erros.js
  composables/           useToast.js (avisos), useTema.js (claro/escuro)
  components/            Navbar, FilmeCard, FilmeModal,
                         SkeletonCard, EstadoVazio, AuthShell, SenhaInput, ToastHost, Icone
  views/                 LoginView, CadastroView, FilmesView, FavoritosView
e2e/                     testes Playwright + API simulada
Dockerfile, nginx.conf
```

## CI/CD

O workflow `.github/workflows/ci-cd.yml` faz o build e roda os testes e2e em todo push para `main` e `dev`.
Em push na `main` ele também publica a imagem Docker no `ghcr.io`.
