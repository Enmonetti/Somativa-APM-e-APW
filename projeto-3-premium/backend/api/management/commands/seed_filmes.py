import json
from pathlib import Path

from django.core.management import call_command
from django.core.management.base import BaseCommand
from django.utils.text import slugify

from api.models import Filme

ARQUIVO = Path(__file__).resolve().parents[2] / "dados" / "filmes_exemplo.json"
CAMPOS = ["sinopse", "genero", "ano_lancamento", "duracao_minutos", "nota", "imagem_url"]


def remover_posteres_gerados(titulos):
    """Versões antigas geravam "posters/<titulo>.png". Limpa só esses, para a foto real aparecer."""
    for filme in Filme.objects.filter(titulo__in=titulos).exclude(imagem=""):
        if filme.imagem.name.startswith(f"posters/{slugify(filme.titulo)}"):
            filme.imagem = ""
            filme.save(update_fields=["imagem"])


class Command(BaseCommand):
    help = "Cadastra os filmes de exemplo (com fotos) e importa os filmes do JSON da atividade."

    def add_arguments(self, parser):
        parser.add_argument("--offline", action="store_true", help="Importa o JSON da cópia local.")

    def handle(self, *args, **opcoes):
        filmes = json.loads(ARQUIVO.read_text(encoding="utf-8"))
        titulos = [dados["titulo"] for dados in filmes]
        existentes = Filme.objects.filter(titulo__in=titulos).count()

        # Uma única consulta cria ou atualiza todos, sem duplicar (o título é único).
        Filme.objects.bulk_create(
            [Filme(**dados) for dados in filmes],
            update_conflicts=True,
            unique_fields=["titulo"],
            update_fields=CAMPOS,
        )
        remover_posteres_gerados(titulos)

        self.stdout.write(
            self.style.SUCCESS(
                f"{len(filmes)} filmes prontos ({len(filmes) - existentes} novos, {existentes} atualizados)."
            )
        )

        # Filmes do JSON de referência (https://raw.githubusercontent.com/danielvieira95/DESM-2/master/filmes.json)
        call_command("importar_filmes", offline=opcoes["offline"], stdout=self.stdout)
