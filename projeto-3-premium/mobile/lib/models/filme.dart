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
    );
  }

  /// "4.5" ou "5" (sem ".0").
  String get notaFormatada {
    final valor = nota;
    if (valor == null) return '–';
    return valor == valor.roundToDouble() ? valor.toInt().toString() : valor.toStringAsFixed(1);
  }
}
