FROM python:3.12-slim

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1

WORKDIR /app

COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

COPY . .

# A chave abaixo existe só para o collectstatic durante o build; em produção use a variável real.
RUN DJANGO_SECRET_KEY=somente-para-build python manage.py collectstatic --noinput

EXPOSE 8000

CMD ["sh", "-c", "python manage.py migrate --noinput && python manage.py seed_filmes && gunicorn config.wsgi:application --bind 0.0.0.0:${PORT:-8000}"]
