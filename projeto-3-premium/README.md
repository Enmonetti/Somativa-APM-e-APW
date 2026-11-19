# MangeFlix — Projeto 3 · Premium

Layout **moderno**: menu lateral (barra de abas no celular), tema claro/escuro, modal de detalhes,
skeletons e estados vazios. Também é o projeto que **cobre toda a rubrica de avaliação**.

```
backend/              Django + DRF + JWT (repositório próprio)
frontend/             Vue 3 + Vite (repositório próprio)
docker-compose.yml    sobe os dois juntos (opcional, para demonstração)
```

## Subir tudo (modo desenvolvimento)

1. `backend/README.md` → API em `:8000`
2. `frontend/README.md` → app em `:5173`

Ou com Docker: `copy .env.example .env`, edite a chave e rode `docker compose up --build`
(app em `http://localhost:8080`).

## Rubrica × onde está no projeto

| Critério | Onde |
|---|---|
| Separa responsabilidades do backend | `models` · `serializers` · `services` · `views` · `urls` |
| Domínio do framework | ViewSets, mixins, SimpleRouter, filtros do DRF, Simple JWT |
| Autenticação e autorização | JWT + `IsAuthenticated` padrão; consultas filtradas por `request.user` |
| Variáveis de ambiente | `.env` (ignorado pelo Git) + `.env.example`; sem `SECRET_KEY` no código |
| Projeto organizado | pastas e arquivos acima |
| Clean code | nomes claros, funções pequenas, comentários só onde explicam o “porquê” |
| Comunicação REST | Axios → API (`frontend/src/services`) |
| ORM | `models.py` + consultas em `services.py` (sem SQL manual) |
| Frontend responsivo | menu lateral ↔ barra inferior, grades adaptáveis; testado em desktop e celular |
| Pipeline CI/CD | `.github/workflows/ci-cd.yml` em cada repositório |
| Regras de negócio | sem favorito duplicado, favoritos por usuário, persistem após logout |
| Repositórios separados | `backend/` e `frontend/` são repos independentes |
| Branches `main`/`dev` | veja abaixo |
| Testes unitários (backend) | `backend/api/tests.py` |
| Testes end-to-end (frontend) | `frontend/e2e/` (Playwright) |
| Explicar o próprio código | leia os comentários e os READMEs antes da apresentação |

## Repositórios e branches

```bat
cd backend
git init -b main
git add .
git commit -m "feat: backend inicial"
git checkout -b dev
```

Repita em `frontend/`. Crie dois repositórios no GitHub e envie cada um:
`git remote add origin <url>` e `git push -u origin main dev`.
Para entregar, trabalhe sempre em `dev` e faça *merge* em `main`.
