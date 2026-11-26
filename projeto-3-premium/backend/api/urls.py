from django.urls import path
from rest_framework.routers import SimpleRouter
from rest_framework_simplejwt.views import TokenRefreshView

from . import views

router = SimpleRouter()
router.register("filmes", views.FilmeViewSet, basename="filme")
router.register("favoritos", views.FavoritoViewSet, basename="favorito")

urlpatterns = [
    path("saude/", views.SaudeView.as_view(), name="saude"),
    path("cadastro/", views.CadastroView.as_view(), name="cadastro"),
    path("usuarios/cadastro/", views.CadastroView.as_view(), name="usuarios-cadastro"),
    path("login/", views.LoginView.as_view(), name="login"),
    path("token/", views.TokenView.as_view(), name="token"),
    path("token/refresh/", TokenRefreshView.as_view(), name="token-refresh"),
    path("generos/", views.GeneroListView.as_view(), name="generos"),
    *router.urls,
]
