import django.db.models.deletion
from django.conf import settings
from django.db import migrations, models


class Migration(migrations.Migration):

    initial = True

    dependencies = [
        migrations.swappable_dependency(settings.AUTH_USER_MODEL),
    ]

    operations = [
        migrations.CreateModel(
            name="Filme",
            fields=[
                ("id", models.BigAutoField(auto_created=True, primary_key=True, serialize=False, verbose_name="ID")),
                ("titulo", models.CharField(max_length=150)),
                ("sinopse", models.TextField()),
                ("genero", models.CharField(max_length=60)),
                ("ano_lancamento", models.PositiveSmallIntegerField()),
                ("imagem", models.ImageField(blank=True, upload_to="posters/")),
            ],
            options={
                "ordering": ["titulo"],
            },
        ),
        migrations.CreateModel(
            name="Favorito",
            fields=[
                ("id", models.BigAutoField(auto_created=True, primary_key=True, serialize=False, verbose_name="ID")),
                ("data_favoritado", models.DateTimeField(auto_now_add=True)),
                (
                    "filme",
                    models.ForeignKey(
                        on_delete=django.db.models.deletion.CASCADE,
                        related_name="favoritos",
                        to="api.filme",
                    ),
                ),
                (
                    "usuario",
                    models.ForeignKey(
                        on_delete=django.db.models.deletion.CASCADE,
                        related_name="favoritos",
                        to=settings.AUTH_USER_MODEL,
                    ),
                ),
            ],
            options={
                "ordering": ["-data_favoritado"],
            },
        ),
        migrations.AddConstraint(
            model_name="favorito",
            constraint=models.UniqueConstraint(
                fields=("usuario", "filme"),
                name="favorito_unico_por_usuario_filme",
            ),
        ),
    ]
