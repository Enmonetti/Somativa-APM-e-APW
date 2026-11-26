"""Regras de negócio e acesso ao banco (ORM), fora das views e dos serializers.

Views cuidam de HTTP, serializers cuidam de validar/formatar dados,
e este módulo cuida de "o que o sistema faz".
"""
import re

from django.contrib.auth import get_user_model
from django.db.models import Q

from .models import Favorito, Filme

User = get_user_model()


class FavoritoDuplicado(Exception):
    """O usuário já favoritou este filme."""


def autenticar(identificador, senha):
    """Aceita e-mail ou nome de usuário. Retorna o usuário ou None."""
    identificador = (identificador or "").strip()
    usuario = User.objects.filter(
        Q(email__iexact=identificador) | Q(username__iexact=identificador)
    ).first()
    if usuario is None or not usuario.is_active or not usuario.check_password(senha):
        return None
    return usuario


def filmes_do_catalogo(genero=None):
    filmes = Filme.objects.all()
    if genero:
        filmes = filmes.filter(genero__iexact=genero)
    return filmes


def listar_generos():
    return list(Filme.objects.order_by("genero").values_list("genero", flat=True).distinct())


def favoritos_do_usuario(usuario):
    return Favorito.objects.filter(usuario=usuario).select_related("filme")


def mapa_favoritos(usuario):
    """{id_do_filme: id_do_favorito} do usuário, em uma única consulta."""
    return dict(Favorito.objects.filter(usuario=usuario).values_list("filme_id", "id"))


def horas_para_minutos(texto):
    """Converte '2 horas', '2.3 horas' ou '2,8 horas' em minutos (int). Retorna None se não entender."""
    numero = re.search(r"\d+(?:[.,]\d+)?", texto or "")
    if numero is None:
        return None
    return round(float(numero.group().replace(",", ".")) * 60)


def formatar_duracao(minutos):
    """138 -> '2h 18min'; 120 -> '2h'; None -> ''."""
    if not minutos:
        return ""
    horas, resto = divmod(minutos, 60)
    if horas and resto:
        return f"{horas}h {resto:02d}min"
    return f"{horas}h" if horas else f"{resto}min"


def adicionar_favorito(usuario, filme):
    # get_or_create + UniqueConstraint garantem que não haja duplicados nem em requisições simultâneas.
    favorito, criado = Favorito.objects.get_or_create(usuario=usuario, filme=filme)
    if not criado:
        raise FavoritoDuplicado()
    return favorito
