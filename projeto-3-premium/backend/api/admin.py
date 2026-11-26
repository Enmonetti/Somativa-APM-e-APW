from django.contrib import admin

from .models import Favorito, Filme


@admin.register(Filme)
class FilmeAdmin(admin.ModelAdmin):
    list_display = ("titulo", "genero", "ano_lancamento", "duracao_minutos", "nota")
    list_filter = ("genero", "ano_lancamento", "nota")
    search_fields = ("titulo", "sinopse")


@admin.register(Favorito)
class FavoritoAdmin(admin.ModelAdmin):
    list_display = ("usuario", "filme", "data_favoritado")
    list_filter = ("filme",)
    search_fields = ("usuario__username", "filme__titulo")
