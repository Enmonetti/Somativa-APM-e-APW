# MangeFlix

Plataforma de filmes feita para as atividades somativas de APW e APM (SENAI "Roberto Mange").

- Backend: Django REST Framework + JWT + SQLite (`projeto-3-premium/backend/`)
- Web: Vue 3 (`projeto-3-premium/frontend/`)
- Mobile: Flutter (`projeto-3-premium/mobile/`)

Mais detalhes em [`projeto-3-premium/README.md`](projeto-3-premium/README.md) e no relatório
[`projeto-3-premium/RELATORIO.md`](projeto-3-premium/RELATORIO.md).

## Início rápido (Windows)

```bat
cd projeto-3-premium\backend
python -m venv .venv
.venv\Scripts\activate
pip install -r requirements.txt
copy .env.example .env
python manage.py migrate
python manage.py seed_filmes
python manage.py runserver
```

Em outro terminal, abra o site **ou** o app:

```bat
cd projeto-3-premium\frontend && npm install && npm run dev
cd projeto-3-premium\mobile && flutter pub get && flutter run
```
