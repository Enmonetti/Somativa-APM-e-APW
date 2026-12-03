"""Importa para o banco os filmes do JSON de referência da atividade.

    python manage.py importar_filmes            # baixa da internet (com cópia local de reserva)
    python manage.py importar_filmes --offline  # usa só a cópia local (api/dados/filmes_referencia.json)
"""
import json
import urllib.request
from pathlib import Path

from django.core.management.base import BaseCommand

from api.models import Filme
from api.services import horas_para_minutos

URL_JSON = "https://raw.githubusercontent.com/danielvieira95/DESM-2/master/filmes.json"
COPIA_LOCAL = Path(__file__).resolve().parents[2] / "dados" / "filmes_referencia.json"

# O JSON da atividade não traz gênero nem sinopse, que o catálogo web exibe. Completamos aqui.
COMPLEMENTOS = {
    "A Viagem de Chihiro": (
        "Animação",
        "Ao se mudar com os pais, uma menina entra por acaso num mundo de espíritos e precisa trabalhar "
        "numa casa de banhos mágica para salvar a família e voltar para casa.",
    ),
    "Ponyo": (
        "Animação",
        "Uma pequena peixinha mágica faz amizade com um menino que vive à beira-mar e decide virar humana, "
        "mesmo que isso desequilibre a natureza.",
    ),
    "Homem de ferro 3": (
        "Ação",
        "Abalado depois de uma batalha que quase o destruiu, Tony Stark precisa enfrentar um inimigo "
        "misterioso que ataca tudo o que ele ama.",
    ),
    "Vingadores": (
        "Ação",
        "Diante de uma ameaça vinda de outro mundo, heróis com personalidades muito diferentes precisam "
        "aprender a lutar como uma equipe para proteger a Terra.",
    ),
    "Eu sou o Rocky": (
        "Drama",
        "A trajetória de um lutador que sai do anonimato e encara o maior desafio da carreira, dentro e "
        "fora do ringue.",
    ),
    "A Forja": (
        "Drama",
        "Um jovem sem rumo depois da escola recebe a ajuda de uma mentora e descobre propósito, disciplina "
        "e fé enquanto aprende a ser um homem de caráter.",
    ),
    "Velozes e Furiosos 10": (
        "Ação",
        "Dom Toretto e sua família são caçados por um inimigo do passado que quer vingança e está disposto "
        "a destruir tudo o que eles construíram.",
    ),
}

# Fotos que no JSON estão fora do ar ou muito pequenas.
FOTOS = {
    "Homem de ferro 3": "https://upload.wikimedia.org/wikipedia/en/1/19/Iron_Man_3_poster.jpg",
    "A Forja": "https://upload.wikimedia.org/wikipedia/en/e/e4/The_Forge.jpg",
}


def carregar_json(offline=False):
    """Retorna (lista_de_filmes, origem)."""
    if not offline:
        try:
            with urllib.request.urlopen(URL_JSON, timeout=10) as resposta:
                return json.loads(resposta.read().decode("utf-8")), "internet"
        except (OSError, ValueError):
            pass  # sem internet ou JSON inválido: usa a cópia local
    return json.loads(COPIA_LOCAL.read_text(encoding="utf-8")), "cópia local"


class Command(BaseCommand):
    help = "Importa os filmes do JSON de referência (nome, imagem, duração, ano e nota) para o banco."

    def add_arguments(self, parser):
        parser.add_argument("--offline", action="store_true", help="Não tenta baixar; usa a cópia local.")

    def handle(self, *args, **opcoes):
        filmes, origem = carregar_json(opcoes["offline"])
        criados = 0
        for item in filmes:
            titulo = item["nome"].strip()
            genero, sinopse = COMPLEMENTOS.get(titulo, ("", ""))
            _, novo = Filme.objects.update_or_create(
                titulo=titulo,
                defaults={
                    "imagem_url": FOTOS.get(titulo) or item.get("imagem", ""),
                    "duracao_minutos": horas_para_minutos(item.get("duração")),
                    "ano_lancamento": int(item["ano de lançamento"]),
                    "nota": item.get("nota") or None,
                    "genero": genero,
                    "sinopse": sinopse,
                },
            )
            criados += int(novo)

        self.stdout.write(
            self.style.SUCCESS(
                f"{len(filmes)} filmes importados da {origem} ({criados} novos, {len(filmes) - criados} atualizados)."
            )
        )
