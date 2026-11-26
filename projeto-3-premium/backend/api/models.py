from django.conf import settings
from django.core.validators import MaxValueValidator, MinValueValidator
from django.db import models


class Filme(models.Model):
    titulo = models.CharField(max_length=150, unique=True)
    sinopse = models.TextField(blank=True)
    genero = models.CharField(max_length=60, blank=True)
    ano_lancamento = models.PositiveSmallIntegerField()
    duracao_minutos = models.PositiveSmallIntegerField(null=True, blank=True)
    nota = models.DecimalField(
        max_digits=3,
        decimal_places=1,
        null=True,
        blank=True,
        validators=[MinValueValidator(0), MaxValueValidator(5)],
        help_text="Nota de avaliação de 0 a 5.",
    )
    # Pôster enviado pelo admin OU link externo (usado pelos filmes importados do JSON).
    imagem = models.ImageField(upload_to="posters/", blank=True)
    imagem_url = models.URLField(max_length=500, blank=True)

    class Meta:
        ordering = ["titulo"]

    def __str__(self):
        return f"{self.titulo} ({self.ano_lancamento})"


class Favorito(models.Model):
    usuario = models.ForeignKey(
        settings.AUTH_USER_MODEL,
        on_delete=models.CASCADE,
        related_name="favoritos",
    )
    filme = models.ForeignKey(
        Filme,
        on_delete=models.CASCADE,
        related_name="favoritos",
    )
    data_favoritado = models.DateTimeField(auto_now_add=True)

    class Meta:
        ordering = ["-data_favoritado"]
        constraints = [
            models.UniqueConstraint(
                fields=["usuario", "filme"],
                name="favorito_unico_por_usuario_filme",
            )
        ]

    def __str__(self):
        return f"{self.usuario} ♥ {self.filme}"
