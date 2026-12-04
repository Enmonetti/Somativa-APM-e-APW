# Banco na nuvem (Neon / PostgreSQL)

Por padrão o backend usa SQLite (`backend/db.sqlite3`). Se quiser usar um PostgreSQL
na nuvem, dá pra usar o Neon (tem plano gratuito).

## Como ligar

1. Criar um projeto em https://console.neon.tech
2. Clicar em **Connect** e copiar a connection string.
3. Colar no `backend/.env`:

```
DATABASE_URL=postgresql://usuario:SENHA@ep-xxxx-pooler.us-east-1.aws.neon.tech/neondb?sslmode=require
```

4. Rodar de novo:

```bat
python manage.py migrate
python manage.py seed_filmes
```

Pra voltar pro SQLite é só comentar a linha do `DATABASE_URL`.

## Observações

- O `settings.py` lê a variável com `dj-database-url`, e o driver é o `psycopg` (já está no `requirements.txt`).
- A URL com `-pooler` no host é a que passa pelo pool de conexões. Serve bem pro Django rodando normal.
  Se o `migrate` der erro estranho, testar com a URL sem `-pooler` (conexão direta).
- O `sslmode=require` é obrigatório, sem ele a conexão é recusada.
- No plano gratuito o banco "dorme" depois de um tempo parado, então a primeira requisição pode demorar alguns segundos.
- Nunca subir o `.env` com a senha pro GitHub (ele já está no `.gitignore`).
