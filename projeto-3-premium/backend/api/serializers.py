from django.contrib.auth import get_user_model
from django.contrib.auth.password_validation import validate_password
from django.core.exceptions import ValidationError as DjangoValidationError
from django.db.models import Q
from rest_framework import serializers

from . import services
from .models import Favorito, Filme

User = get_user_model()


class UsuarioSerializer(serializers.ModelSerializer):
    nome = serializers.CharField(source="first_name", read_only=True)

    class Meta:
        model = User
        fields = ("id", "nome", "email")


class CadastroSerializer(serializers.Serializer):
    nome = serializers.CharField(max_length=150)
    email = serializers.EmailField(max_length=150)
    senha = serializers.CharField(write_only=True, trim_whitespace=False)
    confirmar_senha = serializers.CharField(write_only=True, trim_whitespace=False)

    def validate_email(self, email):
        email = email.strip().lower()
        if User.objects.filter(Q(email__iexact=email) | Q(username__iexact=email)).exists():
            raise serializers.ValidationError("Já existe uma conta com este e-mail.")
        return email

    def validate(self, attrs):
        if attrs["senha"] != attrs["confirmar_senha"]:
            raise serializers.ValidationError({"confirmar_senha": "As senhas não conferem."})

        usuario_temporario = User(username=attrs["email"], email=attrs["email"], first_name=attrs["nome"])
        try:
            validate_password(attrs["senha"], user=usuario_temporario)
        except DjangoValidationError as erro:
            raise serializers.ValidationError({"senha": list(erro.messages)})
        return attrs

    def create(self, validated_data):
        return User.objects.create_user(
            username=validated_data["email"],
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


class FilmeSerializer(serializers.ModelSerializer):
    # id do favorito do usuário logado para este filme (ou null).
    favorito_id = serializers.SerializerMethodField()

    class Meta:
        model = Filme
        fields = ("id", "titulo", "sinopse", "genero", "ano_lancamento", "imagem", "favorito_id")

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
