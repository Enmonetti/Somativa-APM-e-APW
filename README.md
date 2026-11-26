# MangeFlix

Plataforma de filmes do Centro Universitário SENAI "Roberto Mange", feita para as atividades somativas de **APW** e **APM**:

- **Backend**: Django REST Framework + JWT + SQLite (`projeto-3-premium/backend/`)
- **Web**: Vue 3, com cadastro, login, catálogo e favoritos (`projeto-3-premium/frontend/`)
- **Mobile**: Flutter, com cadastro, login e catálogo de filmes (`projeto-3-premium/mobile/`)

Para começar, leia [`projeto-3-premium/README.md`](projeto-3-premium/README.md), que explica como rodar e mostra onde está cada requisito.
O passo a passo completo do backend e da integração com o Flutter está em [`projeto-3-premium/RELATORIO.md`](projeto-3-premium/RELATORIO.md).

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
