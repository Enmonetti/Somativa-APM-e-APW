"""Gera pôsteres originais (arte abstrata + título) para os filmes de exemplo.

Assim o projeto funciona offline e sem usar imagens protegidas por direitos autorais.
Troque as imagens pelo Django Admin quando quiser usar pôsteres reais.
"""
import colorsys
import io
import random
import unicodedata

from PIL import Image, ImageDraw, ImageFont

LARGURA, ALTURA = 600, 900


# Fontes TrueType comuns (Windows, Linux, macOS) que suportam acentos.
FONTES_COM_ACENTO = [
    "arialbd.ttf",
    "arial.ttf",
    "segoeuib.ttf",
    "DejaVuSans-Bold.ttf",
    "DejaVuSans.ttf",
    "LiberationSans-Bold.ttf",
    "/Library/Fonts/Arial Bold.ttf",
]
_acentos_ok = True


def _fonte(tamanho):
    global _acentos_ok
    for nome in FONTES_COM_ACENTO:
        try:
            _acentos_ok = True
            return ImageFont.truetype(nome, tamanho)
        except OSError:
            continue
    # Sem TrueType disponível: usa a fonte padrão e remove os acentos do texto.
    _acentos_ok = False
    try:
        return ImageFont.load_default(size=tamanho)
    except TypeError:  # Pillow antigo, sem parâmetro size
        return ImageFont.load_default()


def _texto(valor):
    if _acentos_ok:
        return str(valor)
    normalizado = unicodedata.normalize("NFKD", str(valor))
    return "".join(c for c in normalizado if not unicodedata.combining(c))


def _cor(matiz, saturacao, brilho):
    r, g, b = colorsys.hsv_to_rgb(matiz % 1.0, saturacao, brilho)
    return int(r * 255), int(g * 255), int(b * 255)


def _quebrar_linhas(desenho, texto, fonte, largura_maxima):
    linhas, atual = [], ""
    for palavra in texto.split():
        tentativa = f"{atual} {palavra}".strip()
        if desenho.textlength(tentativa, font=fonte) <= largura_maxima or not atual:
            atual = tentativa
        else:
            linhas.append(atual)
            atual = palavra
    if atual:
        linhas.append(atual)
    return linhas


def gerar_poster(titulo, ano, genero, indice):
    """Retorna os bytes de um PNG 600x900."""
    aleatorio = random.Random(indice * 7919 + len(titulo))
    matiz = (indice * 0.618) % 1.0

    imagem = Image.new("RGB", (LARGURA, ALTURA))
    desenho = ImageDraw.Draw(imagem)

    # Fundo em degradê vertical
    topo, base = _cor(matiz, 0.75, 0.55), _cor(matiz + 0.12, 0.85, 0.12)
    for y in range(ALTURA):
        t = y / (ALTURA - 1)
        cor = tuple(int(topo[i] + (base[i] - topo[i]) * t) for i in range(3))
        desenho.line([(0, y), (LARGURA, y)], fill=cor)

    # Formas translúcidas
    camada = Image.new("RGBA", (LARGURA, ALTURA), (0, 0, 0, 0))
    forma = ImageDraw.Draw(camada)
    for _ in range(7):
        raio = aleatorio.randint(80, 260)
        x, y = aleatorio.randint(-50, LARGURA + 50), aleatorio.randint(60, 560)
        cor = _cor(matiz + aleatorio.uniform(-0.1, 0.2), 0.6, 1.0) + (aleatorio.randint(40, 90),)
        forma.ellipse([x - raio, y - raio, x + raio, y + raio], fill=cor)
    for i in range(-4, 8):
        forma.line([(i * 120, 0), (i * 120 + 420, 620)], fill=(255, 255, 255, 22), width=18)
    imagem = Image.alpha_composite(imagem.convert("RGBA"), camada).convert("RGB")
    desenho = ImageDraw.Draw(imagem)

    # Faixa escura para o texto
    faixa = Image.new("RGBA", (LARGURA, 330), (0, 0, 0, 150))
    imagem.paste(faixa, (0, ALTURA - 330), faixa)
    desenho = ImageDraw.Draw(imagem)

    # Gênero (topo)
    fonte_pequena = _fonte(26)
    desenho.text((36, 34), _texto(genero).upper(), font=fonte_pequena, fill=(255, 255, 255))
    desenho.line([(36, 74), (150, 74)], fill=(255, 255, 255), width=3)

    # Título
    titulo = _texto(titulo)
    fonte_titulo = _fonte(58)
    linhas = _quebrar_linhas(desenho, titulo, fonte_titulo, LARGURA - 72)
    if len(linhas) > 3:
        fonte_titulo = _fonte(44)
        linhas = _quebrar_linhas(desenho, titulo, fonte_titulo, LARGURA - 72)
    y = ALTURA - 300
    for linha in linhas[:5]:
        desenho.text((36, y), linha, font=fonte_titulo, fill=(255, 255, 255))
        y += int(getattr(fonte_titulo, "size", 54) * 1.2)

    # Ano (rodapé)
    desenho.text((36, ALTURA - 62), str(ano), font=_fonte(30), fill=(235, 235, 235))

    buffer = io.BytesIO()
    imagem.save(buffer, format="PNG", optimize=True)
    return buffer.getvalue()
