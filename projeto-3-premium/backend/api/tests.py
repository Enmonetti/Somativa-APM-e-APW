import os

from django.contrib.auth import get_user_model
from django.core.cache import cache
from django.db import IntegrityError, transaction
from django.test import TestCase
from django.urls import reverse
from rest_framework.test import APITestCase

from . import services
from .models import Favorito, Filme

User = get_user_model()
SENHA = "SenhaForte#2026"


def criar_usuario(email="ana@exemplo.com", nome="Ana"):
    return User.objects.create_user(username=email, email=email, password=SENHA, first_name=nome)


def criar_filme(titulo="Matrix", genero="Ficção Científica", ano=1999):
    return Filme.objects.create(titulo=titulo, sinopse=f"Sinopse de {titulo}.", genero=genero, ano_lancamento=ano)


class BaseAPITestCase(APITestCase):
    def setUp(self):
        cache.clear()  # zera os contadores do limite de tentativas entre os testes


# --------------------------------------------------------------------------- serviços (regras de negócio)
class ServicosTests(TestCase):
    def setUp(self):
        self.ana = criar_usuario()
        self.matrix = criar_filme()

    def test_autenticar_por_email_ignora_maiusculas(self):
        self.assertEqual(services.autenticar("ANA@exemplo.com", SENHA), self.ana)

    def test_autenticar_com_senha_errada_retorna_none(self):
        self.assertIsNone(services.autenticar("ana@exemplo.com", "errada"))

    def test_autenticar_usuario_inativo_retorna_none(self):
        self.ana.is_active = False
        self.ana.save()
        self.assertIsNone(services.autenticar("ana@exemplo.com", SENHA))

    def test_adicionar_favorito_duplicado_levanta_excecao(self):
        services.adicionar_favorito(self.ana, self.matrix)
        with self.assertRaises(services.FavoritoDuplicado):
            services.adicionar_favorito(self.ana, self.matrix)

    def test_mapa_favoritos_relaciona_filme_e_favorito(self):
        favorito = services.adicionar_favorito(self.ana, self.matrix)
        self.assertEqual(services.mapa_favoritos(self.ana), {self.matrix.id: favorito.id})

    def test_listar_generos_sem_repeticao(self):
        criar_filme("Interestelar", "Ficção Científica", 2014)
        criar_filme("Mad Max", "Ação", 2015)
        self.assertEqual(services.listar_generos(), ["Ação", "Ficção Científica"])


class ModeloTests(TestCase):
    def test_banco_impede_favorito_duplicado(self):
        ana, matrix = criar_usuario(), criar_filme()
        Favorito.objects.create(usuario=ana, filme=matrix)
        with self.assertRaises(IntegrityError), transaction.atomic():
            Favorito.objects.create(usuario=ana, filme=matrix)

    def test_str_do_filme(self):
        self.assertEqual(str(criar_filme()), "Matrix (1999)")


# --------------------------------------------------------------------------- API: autenticação
class AutenticacaoTests(BaseAPITestCase):
    def cadastrar(self, **extra):
        dados = {"nome": "Ana", "email": "ana@exemplo.com", "senha": SENHA, "confirmar_senha": SENHA, **extra}
        return self.client.post(reverse("cadastro"), dados)

    def test_cadastro_cria_usuario_com_email_minusculo(self):
        resposta = self.cadastrar(email="ANA@exemplo.com")
        self.assertEqual(resposta.status_code, 201)
        usuario = User.objects.get(email="ana@exemplo.com")
        self.assertEqual(usuario.first_name, "Ana")
        self.assertNotEqual(usuario.password, SENHA)  # guardada com hash

    def test_cadastro_rejeita_senhas_diferentes(self):
        resposta = self.cadastrar(confirmar_senha="outra")
        self.assertEqual(resposta.status_code, 400)
        self.assertIn("confirmar_senha", resposta.data)

    def test_cadastro_rejeita_senha_fraca(self):
        resposta = self.cadastrar(senha="12345678", confirmar_senha="12345678")
        self.assertEqual(resposta.status_code, 400)
        self.assertIn("senha", resposta.data)

    def test_cadastro_rejeita_email_repetido(self):
        criar_usuario()
        resposta = self.cadastrar()
        self.assertEqual(resposta.status_code, 400)
        self.assertIn("email", resposta.data)

    def test_cadastro_exige_campos(self):
        resposta = self.client.post(reverse("cadastro"), {})
        self.assertEqual(resposta.status_code, 400)
        self.assertEqual(set(resposta.data), {"nome", "email", "senha", "confirmar_senha"})

    def test_login_retorna_tokens_e_usuario(self):
        criar_usuario()
        resposta = self.client.post(reverse("login"), {"identificador": "ana@exemplo.com", "senha": SENHA})
        self.assertEqual(resposta.status_code, 200)
        self.assertIn("access", resposta.data)
        self.assertIn("refresh", resposta.data)
        self.assertEqual(resposta.data["usuario"]["nome"], "Ana")

    def test_login_com_credenciais_invalidas(self):
        criar_usuario()
        resposta = self.client.post(reverse("login"), {"identificador": "ana@exemplo.com", "senha": "errada"})
        self.assertEqual(resposta.status_code, 400)

    def test_refresh_gera_novo_access(self):
        criar_usuario()
        login = self.client.post(reverse("login"), {"identificador": "ana@exemplo.com", "senha": SENHA})
        resposta = self.client.post(reverse("token-refresh"), {"refresh": login.data["refresh"]})
        self.assertEqual(resposta.status_code, 200)
        self.assertIn("access", resposta.data)

    def test_access_token_permite_acessar_rotas_protegidas(self):
        criar_usuario()
        login = self.client.post(reverse("login"), {"identificador": "ana@exemplo.com", "senha": SENHA})
        self.client.credentials(HTTP_AUTHORIZATION=f"Bearer {login.data['access']}")
        self.assertEqual(self.client.get(reverse("filme-list")).status_code, 200)

    def test_login_tem_limite_de_tentativas(self):
        criar_usuario()
        respostas = [
            self.client.post(reverse("login"), {"identificador": "ana@exemplo.com", "senha": "errada"}).status_code
            for _ in range(25)
        ]
        self.assertIn(429, respostas)


# --------------------------------------------------------------------------- API: filmes e favoritos
class FilmesEFavoritosTests(BaseAPITestCase):
    def setUp(self):
        super().setUp()
        self.ana = criar_usuario("ana@exemplo.com", "Ana")
        self.bia = criar_usuario("bia@exemplo.com", "Bia")
        self.matrix = criar_filme("Matrix", "Ficção Científica", 1999)
        self.mad_max = criar_filme("Mad Max", "Ação", 2015)

    def test_saude_e_publica(self):
        self.assertEqual(self.client.get(reverse("saude")).data, {"status": "ok"})

    def test_rotas_exigem_login(self):
        rotas = [reverse("filme-list"), reverse("favorito-list"), reverse("generos"), reverse("filme-detail", args=[self.matrix.id])]
        for rota in rotas:
            self.assertEqual(self.client.get(rota).status_code, 401, rota)
        self.assertEqual(self.client.post(reverse("favorito-list"), {"filme_id": self.matrix.id}).status_code, 401)

    def test_detalhe_do_filme(self):
        self.client.force_authenticate(self.ana)
        resposta = self.client.get(reverse("filme-detail", args=[self.matrix.id]))
        self.assertEqual(resposta.status_code, 200)
        self.assertEqual(resposta.data["titulo"], "Matrix")

    def test_favoritar_e_listar(self):
        self.client.force_authenticate(self.ana)
        criado = self.client.post(reverse("favorito-list"), {"filme_id": self.matrix.id})
        self.assertEqual(criado.status_code, 201)
        self.assertEqual(criado.data["filme"]["favorito_id"], criado.data["id"])
        lista = self.client.get(reverse("favorito-list"))
        self.assertEqual([f["filme"]["titulo"] for f in lista.data], ["Matrix"])

    def test_nao_permite_favoritar_duas_vezes(self):
        self.client.force_authenticate(self.ana)
        self.client.post(reverse("favorito-list"), {"filme_id": self.matrix.id})
        repetido = self.client.post(reverse("favorito-list"), {"filme_id": self.matrix.id})
        self.assertEqual(repetido.status_code, 400)
        self.assertEqual(Favorito.objects.filter(usuario=self.ana).count(), 1)

    def test_favoritar_filme_inexistente(self):
        self.client.force_authenticate(self.ana)
        resposta = self.client.post(reverse("favorito-list"), {"filme_id": 9999})
        self.assertEqual(resposta.status_code, 400)

    def test_usuario_vem_do_token_e_nao_do_corpo(self):
        self.client.force_authenticate(self.ana)
        self.client.post(reverse("favorito-list"), {"filme_id": self.matrix.id, "usuario": self.bia.id})
        self.assertTrue(Favorito.objects.filter(usuario=self.ana, filme=self.matrix).exists())
        self.assertFalse(Favorito.objects.filter(usuario=self.bia).exists())

    def test_cada_usuario_ve_somente_seus_favoritos(self):
        Favorito.objects.create(usuario=self.bia, filme=self.mad_max)
        self.client.force_authenticate(self.ana)
        self.assertEqual(len(self.client.get(reverse("favorito-list")).data), 0)

    def test_nao_remove_favorito_de_outro_usuario(self):
        favorito_da_bia = Favorito.objects.create(usuario=self.bia, filme=self.mad_max)
        self.client.force_authenticate(self.ana)
        resposta = self.client.delete(reverse("favorito-detail", args=[favorito_da_bia.id]))
        self.assertEqual(resposta.status_code, 404)
        self.assertTrue(Favorito.objects.filter(id=favorito_da_bia.id).exists())

    def test_remove_proprio_favorito(self):
        favorito = Favorito.objects.create(usuario=self.ana, filme=self.matrix)
        self.client.force_authenticate(self.ana)
        resposta = self.client.delete(reverse("favorito-detail", args=[favorito.id]))
        self.assertEqual(resposta.status_code, 204)
        self.assertFalse(Favorito.objects.filter(id=favorito.id).exists())

    def test_favoritos_persistem_apos_novo_login(self):
        Favorito.objects.create(usuario=self.ana, filme=self.matrix)
        login = self.client.post(reverse("login"), {"identificador": "ana@exemplo.com", "senha": SENHA})
        self.client.credentials(HTTP_AUTHORIZATION=f"Bearer {login.data['access']}")
        self.assertEqual(len(self.client.get(reverse("favorito-list")).data), 1)

    def test_catalogo_marca_favorito_apenas_do_usuario_logado(self):
        favorito = Favorito.objects.create(usuario=self.ana, filme=self.matrix)
        Favorito.objects.create(usuario=self.bia, filme=self.mad_max)
        self.client.force_authenticate(self.ana)
        filmes = {f["titulo"]: f for f in self.client.get(reverse("filme-list")).data}
        self.assertEqual(filmes["Matrix"]["favorito_id"], favorito.id)
        self.assertIsNone(filmes["Mad Max"]["favorito_id"])

    def test_filtro_por_genero_busca_e_ordenacao(self):
        self.client.force_authenticate(self.ana)
        por_genero = self.client.get(reverse("filme-list"), {"genero": "Ação"})
        self.assertEqual([f["titulo"] for f in por_genero.data], ["Mad Max"])
        por_busca = self.client.get(reverse("filme-list"), {"search": "matrix"})
        self.assertEqual([f["titulo"] for f in por_busca.data], ["Matrix"])
        mais_recentes = self.client.get(reverse("filme-list"), {"ordering": "-ano_lancamento"})
        self.assertEqual([f["titulo"] for f in mais_recentes.data], ["Mad Max", "Matrix"])

    def test_lista_de_generos(self):
        self.client.force_authenticate(self.ana)
        self.assertEqual(self.client.get(reverse("generos")).data, ["Ação", "Ficção Científica"])


# --------------------------------------------------------------------------- rotas do app mobile (Flutter)
class RotasMobileTests(BaseAPITestCase):
    def test_cadastro_mobile_com_nome_de_usuario(self):
        dados = {"nome": "Caio", "usuario": "caio", "email": "caio@exemplo.com", "senha": SENHA, "confirmar_senha": SENHA}
        resposta = self.client.post(reverse("usuarios-cadastro"), dados)
        self.assertEqual(resposta.status_code, 201)
        self.assertEqual(resposta.data["usuario"]["usuario"], "caio")

    def test_cadastro_rejeita_nome_de_usuario_repetido(self):
        User.objects.create_user(username="caio", email="outro@exemplo.com", password=SENHA)
        dados = {"nome": "Caio", "usuario": "Caio", "email": "caio@exemplo.com", "senha": SENHA, "confirmar_senha": SENHA}
        resposta = self.client.post(reverse("usuarios-cadastro"), dados)
        self.assertEqual(resposta.status_code, 400)
        self.assertIn("usuario", resposta.data)

    def test_token_aceita_usuario_ou_email(self):
        User.objects.create_user(username="caio", email="caio@exemplo.com", password=SENHA)
        for identificador in ("caio", "caio@exemplo.com"):
            resposta = self.client.post(reverse("token"), {"username": identificador, "password": SENHA})
            self.assertEqual(resposta.status_code, 200, identificador)
            self.assertIn("access", resposta.data)

    def test_token_com_senha_errada(self):
        criar_usuario()
        resposta = self.client.post(reverse("token"), {"username": "ana@exemplo.com", "password": "errada"})
        self.assertEqual(resposta.status_code, 400)

    def test_filmes_trazem_duracao_nota_e_imagem_externa(self):
        Filme.objects.create(
            titulo="Filme Novo", ano_lancamento=2006, duracao_minutos=138, nota="3",
            imagem_url="https://exemplo.com/filme-novo.jpg",
        )
        login = self.client.post(reverse("token"), {"username": criar_usuario().email, "password": SENHA})
        self.client.credentials(HTTP_AUTHORIZATION=f"Bearer {login.data['access']}")
        filme = self.client.get(reverse("filme-list")).data[0]
        self.assertEqual(filme["duracao"], "2h 18min")
        self.assertEqual(filme["nota"], 3)
        self.assertEqual(filme["imagem"], "https://exemplo.com/filme-novo.jpg")


class ImportacaoTests(TestCase):
    def test_converte_horas_em_minutos(self):
        self.assertEqual(services.horas_para_minutos("2 horas"), 120)
        self.assertEqual(services.horas_para_minutos("2.3 horas"), 138)
        self.assertEqual(services.horas_para_minutos("2,8 horas"), 168)
        self.assertIsNone(services.horas_para_minutos("sem duração"))

    def test_formata_duracao(self):
        self.assertEqual(services.formatar_duracao(120), "2h")
        self.assertEqual(services.formatar_duracao(138), "2h 18min")
        self.assertEqual(services.formatar_duracao(None), "")

    def test_importa_json_local_sem_duplicar(self):
        from django.core.management import call_command

        call_command("importar_filmes", offline=True, stdout=open(os.devnull, "w"))
        call_command("importar_filmes", offline=True, stdout=open(os.devnull, "w"))
        self.assertEqual(Filme.objects.count(), 7)
        chihiro = Filme.objects.get(titulo="A Viagem de Chihiro")
        self.assertEqual((chihiro.ano_lancamento, chihiro.duracao_minutos, float(chihiro.nota)), (2004, 120, 5.0))
        self.assertTrue(chihiro.imagem_url.startswith("https://"))

    def test_seed_cadastra_com_foto_sem_duplicar_e_remove_poster_gerado(self):
        from django.core.management import call_command

        antigo = criar_filme("Matrix")
        antigo.imagem = "posters/matrix.png"
        antigo.save()
        do_admin = criar_filme("Duna")
        do_admin.imagem = "posters/foto-do-admin.png"
        do_admin.save()

        for _ in range(2):
            call_command("seed_filmes", offline=True, stdout=open(os.devnull, "w"))

        self.assertEqual(Filme.objects.count(), 43)
        self.assertFalse(Filme.objects.filter(imagem_url="").exists())
        antigo.refresh_from_db()
        do_admin.refresh_from_db()
        self.assertEqual(antigo.imagem.name, "")
        self.assertEqual(do_admin.imagem.name, "posters/foto-do-admin.png")

    def test_poster_local_tem_prioridade_sobre_o_link_externo(self):
        from api.serializers import FilmeSerializer

        com_copia = criar_filme("Matrix")
        com_copia.imagem_url = "https://exemplo.com/matrix.jpg"
        sem_copia = criar_filme("Filme Sem Copia")
        sem_copia.imagem_url = "https://exemplo.com/outro.jpg"

        self.assertEqual(FilmeSerializer(com_copia).data["imagem"], "/static/posters/matrix.jpg")
        self.assertEqual(FilmeSerializer(sem_copia).data["imagem"], "https://exemplo.com/outro.jpg")

