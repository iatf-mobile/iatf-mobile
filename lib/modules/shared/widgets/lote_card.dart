import 'package:flutter/material.dart';
import '../colors/app_colors.dart';

/// Widget responsável por exibir as informações do lote
class LoteCardWidget extends StatefulWidget {
  final String titulo;
  final String subtitulo;
  final DateTime dataInicio;
  final DateTime dataIatf;
  final DateTime dataFim;
  final String diagnostico;
  final String observacoes;

  const LoteCardWidget({
    super.key,
    required this.titulo,
    required this.subtitulo,
    required this.dataInicio,
    required this.dataIatf,
    required this.dataFim,
    required this.diagnostico,
    required this.observacoes,
  });

  @override
  State<LoteCardWidget> createState() => _LoteCardWidgetState();
}

class _LoteCardWidgetState extends State<LoteCardWidget>
    with TickerProviderStateMixin {
  bool _expandido = false;

  /// Alterna estado do card
  void _toggleExpand() {
    setState(() {
      _expandido = !_expandido;
    });
  }

  /// Ação executada ao clicar no botão
  void _enviarParaInseminador() {}

  /// Formata datas
  String _formatarData(DateTime data) {
    const meses = [
      'JAN',
      'FEV',
      'MAR',
      'ABR',
      'MAI',
      'JUN',
      'JUL',
      'AGO',
      'SET',
      'OUT',
      'NOV',
      'DEZ',
    ];

    return '${data.day.toString().padLeft(2, '0')} ${meses[data.month - 1]}';
  }

  /// Verifica timeline baseado na data atual
  bool _isAtivo(DateTime data) {
    return DateTime.now().isAfter(data) ||
        DateTime.now().isAtSameMomentAs(data);
  }

  /// Títulos (Diagnóstico e Observações)
  final TextStyle _tituloInfoStyle = const TextStyle(
    color: Colors.grey,
    fontWeight: FontWeight.bold,
    fontSize: 14,
  );

  /// Texto principal (estado do animal e observações)
  final TextStyle _textoInfoStyle = const TextStyle(
    color: Colors.black87,
    fontSize: 14,
  );

  @override
  Widget build(BuildContext context) {
    final inicioAtivo = _isAtivo(widget.dataInicio);
    final iatfAtivo = _isAtivo(widget.dataIatf);
    final fimAtivo = _isAtivo(widget.dataFim);

    return AnimatedSize(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// ================= HEADER =================
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.titulo,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        widget.subtitulo,
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ),

                /// Status + botão expandir
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text(
                        'EM ANDAMENTO',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),

                    const SizedBox(width: 8),

                    /// Botão expandir
                    GestureDetector(
                      onTap: _toggleExpand,
                      child: AnimatedRotation(
                        duration: const Duration(milliseconds: 300),
                        turns: _expandido ? 0.5 : 0,
                        child: const Icon(Icons.keyboard_arrow_down),
                      ),
                    ),
                  ],
                ),
              ],
            ),

            const SizedBox(height: 20),

            /// ================= TIMELINE =================
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      _formatarData(widget.dataInicio),
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    Text(
                      _formatarData(widget.dataFim),
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),

                const SizedBox(height: 8),

                Row(
                  children: [
                    _TimelineDot(isActive: inicioAtivo),
                    const _TimelineLine(),
                    _TimelineDot(isActive: iatfAtivo),
                    const _TimelineLine(),
                    _TimelineDot(isActive: fimAtivo),
                  ],
                ),

                const SizedBox(height: 6),

                const Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('INÍCIO', style: TextStyle(color: Colors.grey)),
                    Text('IATF', style: TextStyle(color: Colors.grey)),
                    Text('FIM', style: TextStyle(color: Colors.grey)),
                  ],
                ),
              ],
            ),

            const SizedBox(height: 20),

            /// ================= BOTÃO =================
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                onPressed: _enviarParaInseminador,
                child: const Text(
                  'Enviar p/ Inseminador',
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ),

            /// ================= CONTEÚDO EXPANDIDO =================
            if (_expandido) ...[
              const SizedBox(height: 16),
              const Divider(),

              /// ================= DIAGNÓSTICO =================
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  children: [
                    Text('Diagnóstico: ', style: _tituloInfoStyle),
                    Text(
                      widget.diagnostico,
                      style: _textoInfoStyle.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 12),

              /// ================= OBSERVAÇÕES =================
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Observações:', style: _tituloInfoStyle),

                  const SizedBox(height: 4),

                  Text(
                    widget.observacoes.isEmpty ? '—' : widget.observacoes,
                    style: _textoInfoStyle,
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  /// Item de informação expandida
  Widget _infoItem(String titulo, String valor) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(titulo, style: const TextStyle(color: Colors.grey)),
          Text(valor, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}

/// Ponto da timeline
class _TimelineDot extends StatelessWidget {
  final bool isActive;

  const _TimelineDot({required this.isActive});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 10,
      height: 10,
      decoration: BoxDecoration(
        color: isActive ? AppColors.primary : Colors.grey.shade300,
        shape: BoxShape.circle,
      ),
    );
  }
}

/// Linha da timeline
class _TimelineLine extends StatelessWidget {
  const _TimelineLine();

  @override
  Widget build(BuildContext context) {
    return Expanded(child: Container(height: 2, color: Colors.grey.shade300));
  }
}

/// Observações com quebra de linha
Widget _infoObservacao(String titulo, String valor) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        titulo,
        style: const TextStyle(color: Colors.grey, fontWeight: FontWeight.w500),
      ),
      const SizedBox(height: 4),
      Text(valor.isEmpty ? '—' : valor, style: const TextStyle(fontSize: 14)),
    ],
  );
}
