from django.core.files.base import ContentFile
from django.core.management.base import BaseCommand
from django.utils.text import slugify

from api.models import Filme
from api.posters import gerar_poster

FILMES = [
    {
        "titulo": "O Poderoso Chefão",
        "genero": "Crime",
        "ano_lancamento": 1972,
        "sinopse": "A saga de uma família de imigrantes italianos que comanda o crime organizado em Nova York "
        "e precisa decidir quem herdará o poder quando o patriarca é atacado.",
    },
    {
        "titulo": "Cidade de Deus",
        "genero": "Crime",
        "ano_lancamento": 2002,
        "sinopse": "Nas favelas do Rio de Janeiro, um jovem fotógrafo em formação acompanha como a violência "
        "e o tráfico moldam o destino de toda uma geração de amigos de infância.",
    },
    {
        "titulo": "Interestelar",
        "genero": "Ficção Científica",
        "ano_lancamento": 2014,
        "sinopse": "Com a Terra à beira do colapso, um ex-piloto lidera uma missão espacial em busca de um novo "
        "lar para a humanidade, enfrentando o tempo e a distância da própria família.",
    },
    {
        "titulo": "A Origem",
        "genero": "Ficção Científica",
        "ano_lancamento": 2010,
        "sinopse": "Um ladrão especializado em invadir sonhos recebe a missão inversa: implantar uma ideia na "
        "mente de um herdeiro. Mas os sonhos têm camadas, e cada uma tem seus perigos.",
    },
    {
        "titulo": "Parasita",
        "genero": "Suspense",
        "ano_lancamento": 2019,
        "sinopse": "Uma família sem renda fixa se infiltra, um a um, na vida de uma família rica. A convivência "
        "improvável revela tensões de classe e segredos escondidos na casa.",
    },
    {
        "titulo": "Matrix",
        "genero": "Ficção Científica",
        "ano_lancamento": 1999,
        "sinopse": "Um programador descobre que a realidade que conhece é uma simulação e se une a um grupo de "
        "rebeldes para libertar a humanidade das máquinas.",
    },
    {
        "titulo": "O Senhor dos Anéis: A Sociedade do Anel",
        "genero": "Fantasia",
        "ano_lancamento": 2001,
        "sinopse": "Um jovem hobbit herda um anel capaz de destruir o mundo e parte em uma jornada perigosa, "
        "ao lado de um grupo improvável de aliados, para tentar eliminá-lo.",
    },
    {
        "titulo": "Central do Brasil",
        "genero": "Drama",
        "ano_lancamento": 1998,
        "sinopse": "Uma ex-professora que escreve cartas para analfabetos numa estação do Rio acaba levando um "
        "menino órfão em uma viagem pelo sertão em busca do pai dele.",
    },
    {
        "titulo": "Toy Story",
        "genero": "Animação",
        "ano_lancamento": 1995,
        "sinopse": "Quando um novo brinquedo chega ao quarto de Andy, o caubói Woody vê seu posto de favorito "
        "ameaçado. Os dois precisam se unir para voltar para casa.",
    },
    {
        "titulo": "Meu Amigo Totoro",
        "genero": "Animação",
        "ano_lancamento": 1988,
        "sinopse": "Duas irmãs se mudam para o campo para ficar perto da mãe doente e descobrem criaturas "
        "mágicas da floresta, entre elas o gentil e enorme Totoro.",
    },
    {
        "titulo": "Mad Max: Estrada da Fúria",
        "genero": "Ação",
        "ano_lancamento": 2015,
        "sinopse": "Num deserto pós-apocalíptico, uma guerreira foge de um tirano com um grupo de mulheres "
        "cativas e conta com a ajuda relutante de um andarilho solitário.",
    },
    {
        "titulo": "O Auto da Compadecida",
        "genero": "Comédia",
        "ano_lancamento": 2000,
        "sinopse": "No sertão nordestino, dois amigos espertos vivem de pequenos golpes e se metem em "
        "confusões que vão parar até no tribunal do céu.",
    },
]


class Command(BaseCommand):
    help = "Cadastra filmes de exemplo (com pôsteres gerados) no banco de dados."

    def add_arguments(self, parser):
        parser.add_argument(
            "--refazer-posters",
            action="store_true",
            help="Gera novamente as imagens, mesmo para filmes que já possuem pôster.",
        )

    def handle(self, *args, **opcoes):
        criados = 0
        for indice, dados in enumerate(FILMES, start=1):
            filme, novo = Filme.objects.update_or_create(
                titulo=dados["titulo"],
                defaults={
                    "sinopse": dados["sinopse"],
                    "genero": dados["genero"],
                    "ano_lancamento": dados["ano_lancamento"],
                },
            )
            criados += int(novo)

            if not filme.imagem or opcoes["refazer_posters"]:
                conteudo = gerar_poster(filme.titulo, filme.ano_lancamento, filme.genero, indice)
                filme.imagem.save(f"{slugify(filme.titulo)}.png", ContentFile(conteudo), save=True)

        self.stdout.write(
            self.style.SUCCESS(f"{len(FILMES)} filmes prontos ({criados} novos, {len(FILMES) - criados} atualizados).")
        )
