from pathlib import Path

from django.conf import settings
from django.contrib.auth import get_user_model
from django.contrib.auth.password_validation import validate_password
from django.core.exceptions import ValidationError as DjangoValidationError
from django.db.models import Q
from django.utils.text import slugify
from rest_framework import serializers

from . import services
from .models import Favorito, Filme

# Pôsteres guardados no próprio projeto, pelo título: "Matrix" -> posters/matrix.jpg
POSTERS_LOCAIS = {arquivo.stem for arquivo in (Path(__file__).resolve().parent / "static" / "posters").glob("*.jpg")}

User = get_user_model()


class UsuarioSerializer(serializers.ModelSerializer):
    nome = serializers.CharField(source="first_name", read_only=True)
    usuario = serializers.CharField(source="username", read_only=True)

    class Meta:
        model = User
        fields = ("id", "nome", "usuario", "email")


class CadastroSerializer(serializers.Serializer):
    nome = serializers.CharField(max_length=150)
    # Opcional: nome de usuário para login (o app mobile usa "usuário e senha").
    # Se não for enviado, o e-mail é usado como nome de usuário.
    usuario = serializers.RegexField(
        r"^[\w.@+-]+$",
        max_length=150,
        required=False,
        allow_blank=True,
        error_messages={"invalid": "Use apenas letras, números e @ . + - _ (sem espaços)."},
    )
    email = serializers.EmailField(max_length=150)
    senha = serializers.CharField(write_only=True, trim_whitespace=False)
    confirmar_senha = serializers.CharField(write_only=True, trim_whitespace=False)

    def validate_email(self, email):
        email = email.strip().lower()
        if User.objects.filter(Q(email__iexact=email) | Q(username__iexact=email)).exists():
            raise serializers.ValidationError("Já existe uma conta com este e-mail.")
        return email

    def validate_usuario(self, usuario):
        usuario = usuario.strip()
        if usuario and User.objects.filter(Q(username__iexact=usuario) | Q(email__iexact=usuario)).exists():
            raise serializers.ValidationError("Este nome de usuário já está em uso.")
        return usuario

    def validate(self, attrs):
        if attrs["senha"] != attrs["confirmar_senha"]:
            raise serializers.ValidationError({"confirmar_senha": "As senhas não conferem."})

        attrs["usuario"] = attrs.get("usuario") or attrs["email"]
        usuario_temporario = User(username=attrs["usuario"], email=attrs["email"], first_name=attrs["nome"])
        try:
            validate_password(attrs["senha"], user=usuario_temporario)
        except DjangoValidationError as erro:
            raise serializers.ValidationError({"senha": list(erro.messages)})
        return attrs

    def create(self, validated_data):
        return User.objects.create_user(
            username=validated_data["usuario"],
            email=validated_data["email"],
            password=validated_data["senha"],
            first_name=validated_data["nome"].strip(),
        )


class LoginSerializer(serializers.Serializer):
    identificador = serializers.CharField()
    senha = serializers.CharField(write_only=True, trim_whitespace=False)

    def validate(self, attrs):
        usuario = services.autenticar(attrs["identificador"], attrs["senha"])
        if usuario is None:
            raise serializers.ValidationError("Usuário ou senha inválidos.")

        attrs["usuario"] = usuario
        return attrs


class TokenSerializer(serializers.Serializer):
    """Corpo padrão do Simple JWT ({"username", "password"}), usado pelo app Flutter em /api/token/.

    O campo "username" aceita o nome de usuário ou o e-mail.
    """

    username = serializers.CharField()
    password = serializers.CharField(write_only=True, trim_whitespace=False)

    def validate(self, attrs):
        usuario = services.autenticar(attrs["username"], attrs["password"])
        if usuario is None:
            raise serializers.ValidationError("Usuário ou senha inválidos.")

        attrs["usuario"] = usuario
        return attrs


class FilmeSerializer(serializers.ModelSerializer):
    imagem = serializers.SerializerMethodField()
    duracao = serializers.SerializerMethodField()
    nota = serializers.DecimalField(max_digits=3, decimal_places=1, coerce_to_string=False, read_only=True)
    # id do favorito do usuário logado para este filme (ou null).
    favorito_id = serializers.SerializerMethodField()

    class Meta:
        model = Filme
        fields = (
            "id",
            "titulo",
            "sinopse",
            "genero",
            "ano_lancamento",
            "duracao",
            "duracao_minutos",
            "nota",
            "imagem",
            "favorito_id",
        )

    def get_imagem(self, filme):
        """Pôster enviado pelo admin; senão, a cópia em api/static/posters; senão, o link externo.

        A cópia local evita depender de outro site (a Wikimedia bloqueia muitos acessos seguidos).
        """
        if filme.imagem:
            caminho = filme.imagem.url
        elif slugify(filme.titulo) in POSTERS_LOCAIS:
            caminho = f"/{settings.STATIC_URL.strip('/')}/posters/{slugify(filme.titulo)}.jpg"
        else:
            return filme.imagem_url or None
        request = self.context.get("request")
        return request.build_absolute_uri(caminho) if request else caminho

    def get_duracao(self, filme):
        return services.formatar_duracao(filme.duracao_minutos)

    def get_favorito_id(self, filme):
        return self.context.get("favoritos_por_filme", {}).get(filme.id)


class FavoritoSerializer(serializers.ModelSerializer):
    filme = FilmeSerializer(read_only=True)
    filme_id = serializers.PrimaryKeyRelatedField(
        queryset=Filme.objects.all(), source="filme", write_only=True
    )

    class Meta:
        model = Favorito
        fields = ("id", "filme", "filme_id", "data_favoritado")
        read_only_fields = ("id", "data_favoritado")

    def create(self, validated_data):
        # O usuário vem SEMPRE do token, nunca do corpo da requisição.
        try:
            return services.adicionar_favorito(self.context["request"].user, validated_data["filme"])
        except services.FavoritoDuplicado:
            raise serializers.ValidationError("Este filme já está nos seus favoritos.")

    def to_representation(self, instance):
        dados = super().to_representation(instance)
        dados["filme"]["favorito_id"] = instance.id
        return dados
