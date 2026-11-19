from django.conf import settings
from django.db import models


class Filme(models.Model):
    titulo = models.CharField(max_length=150)
    sinopse = models.TextField()
    genero = models.CharField(max_length=60)
    ano_lancamento = models.PositiveSmallIntegerField()
    imagem = models.ImageField(upload_to="posters/", blank=True)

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
