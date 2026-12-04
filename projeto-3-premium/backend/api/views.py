from rest_framework import mixins, status
from rest_framework.filters import OrderingFilter, SearchFilter
from rest_framework.permissions import AllowAny
from rest_framework.response import Response
from rest_framework.throttling import ScopedRateThrottle
from rest_framework.views import APIView
from rest_framework.viewsets import GenericViewSet, ReadOnlyModelViewSet
from rest_framework_simplejwt.tokens import RefreshToken

from . import services
from .serializers import (
    CadastroSerializer,
    FavoritoSerializer,
    FilmeSerializer,
    LoginSerializer,
    TokenSerializer,
    UsuarioSerializer,
)


def dados_com_tokens(usuario):
    """Gera o par de tokens JWT (access + refresh) junto com os dados do usuário."""
    token = RefreshToken.for_user(usuario)
    return {
        "access": str(token.access_token),
        "refresh": str(token),
        "usuario": UsuarioSerializer(usuario).data,
    }


def resposta_com_tokens(usuario):
    return Response(dados_com_tokens(usuario))


class RotaPublicaDeAutenticacao(APIView):
    """Base de cadastro/login: sem token, mas com limite de tentativas."""

    permission_classes = [AllowAny]
    authentication_classes = []
    throttle_classes = [ScopedRateThrottle]
    throttle_scope = "auth"


class CadastroView(RotaPublicaDeAutenticacao):
    """POST /api/cadastro/ (web) e POST /api/usuarios/cadastro/ (app mobile)

    Já devolve os tokens JWT, então quem se cadastra entra direto, sem precisar fazer login.
    """

    def post(self, request):
        serializer = CadastroSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        usuario = serializer.save()
        return Response(
            {"mensagem": "Conta criada com sucesso!", **dados_com_tokens(usuario)},
            status=status.HTTP_201_CREATED,
        )


class LoginView(RotaPublicaDeAutenticacao):
    """POST /api/login/ -> tokens JWT + dados do usuário."""

    def post(self, request):
        serializer = LoginSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        return resposta_com_tokens(serializer.validated_data["usuario"])


class TokenView(RotaPublicaDeAutenticacao):
    """POST /api/token/ -> {"username", "password"} no formato do Simple JWT (usado pelo app Flutter)."""

    def post(self, request):
        serializer = TokenSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        return resposta_com_tokens(serializer.validated_data["usuario"])


class SaudeView(APIView):
    """GET /api/saude/ - usado pelo Docker/CI para saber se a API está de pé."""

    permission_classes = [AllowAny]
    authentication_classes = []

    def get(self, request):
        return Response({"status": "ok"})


class GeneroListView(APIView):
    """GET /api/generos/"""

    def get(self, request):
        return Response(services.listar_generos())


class FilmeViewSet(ReadOnlyModelViewSet):
    """GET /api/filmes/ e GET /api/filmes/{id}/ (busca, filtro por gênero e ordenação)."""

    serializer_class = FilmeSerializer
    filter_backends = [SearchFilter, OrderingFilter]
    search_fields = ["titulo", "sinopse", "genero"]
    ordering_fields = ["titulo", "ano_lancamento"]

    def get_queryset(self):
        return services.filmes_do_catalogo(self.request.query_params.get("genero"))

    def get_serializer_context(self):
        contexto = super().get_serializer_context()
        contexto["favoritos_por_filme"] = services.mapa_favoritos(self.request.user)
        return contexto


class FavoritoViewSet(
    mixins.ListModelMixin,
    mixins.CreateModelMixin,
    mixins.DestroyModelMixin,
    GenericViewSet,
):
    """GET/POST /api/favoritos/ e DELETE /api/favoritos/{id}/ (sempre do usuário logado)."""

    serializer_class = FavoritoSerializer

    def get_queryset(self):
        return services.favoritos_do_usuario(self.request.user)
