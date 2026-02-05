class LoteModel {
  final String titulo;
  final String subtitulo;
  final DateTime dataInicio;
  final DateTime dataIatf;
  final DateTime dataFim;

  /// Novos campos
  final String diagnostico;
  final String observacoes;

  LoteModel({
    required this.titulo,
    required this.subtitulo,
    required this.dataInicio,
    required this.dataIatf,
    required this.dataFim,
    required this.diagnostico,
    required this.observacoes,
  });
}
