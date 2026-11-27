/// Um filme do catálogo, como devolvido por `GET /api/filmes/`.
class Filme {
  const Filme({
    required this.id,
    required this.titulo,
    required this.anoLancamento,
    this.imagem,
    this.duracao = '',
    this.nota,
    this.genero = '',
    this.sinopse = '',
    this.favoritoId,
  });

  final int id;
  final String titulo;
  final int anoLancamento;
  final String? imagem;

  /// Duração já formatada pela API, ex.: "2h 18min".
  final String duracao;

  /// Nota de avaliação de 0 a 5 (pode não existir).
  final double? nota;
  final String genero;
  final String sinopse;

  /// id do favorito do usuário logado para este filme (null = não favoritado).
  final int? favoritoId;

  bool get favoritado => favoritoId != null;

  factory Filme.fromJson(Map<String, dynamic> json) {
    return Filme(
      id: json['id'] as int,
      titulo: json['titulo'] as String,
      anoLancamento: json['ano_lancamento'] as int,
      imagem: json['imagem'] as String?,
      duracao: (json['duracao'] as String?) ?? '',
      nota: (json['nota'] as num?)?.toDouble(),
      genero: (json['genero'] as String?) ?? '',
      sinopse: (json['sinopse'] as String?) ?? '',
      favoritoId: json['favorito_id'] as int?,
    );
  }

  /// Cópia do filme com outro estado de favorito.
  Filme comFavorito(int? novoFavoritoId) {
    return Filme(
      id: id,
      titulo: titulo,
      anoLancamento: anoLancamento,
      imagem: imagem,
      duracao: duracao,
      nota: nota,
      genero: genero,
      sinopse: sinopse,
      favoritoId: novoFavoritoId,
    );
  }

  /// "4.5" ou "5" (sem ".0").
  String get notaFormatada {
    final valor = nota;
    if (valor == null) return '–';
    return valor == valor.roundToDouble() ? valor.toInt().toString() : valor.toStringAsFixed(1);
  }
}

/// Um item de `GET /api/favoritos/`.
class Favorito {
  const Favorito({required this.id, required this.filme, required this.dataFavoritado});

  final int id;
  final Filme filme;
  final DateTime dataFavoritado;

  factory Favorito.fromJson(Map<String, dynamic> json) {
    return Favorito(
      id: json['id'] as int,
      filme: Filme.fromJson(json['filme'] as Map<String, dynamic>),
      dataFavoritado: DateTime.parse(json['data_favoritado'] as String).toLocal(),
    );
  }
}
