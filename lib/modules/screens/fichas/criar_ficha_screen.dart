import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iatf_mobile/modules/model/fichas_model.dart';
import 'package:iatf_mobile/modules/provider/lotes_provider.dart';
import 'package:iatf_mobile/modules/shared/colors/app_colors.dart';
import 'package:intl/intl.dart';

class CriarFichaScreen extends ConsumerStatefulWidget {
  const CriarFichaScreen({super.key});

  @override
  ConsumerState<CriarFichaScreen> createState() => _CriarFichaScreenState();
}

///
/// Usamos SingleTickerProviderStateMixin
/// para permitir animações no popup de sucesso
///
class _CriarFichaScreenState extends ConsumerState<CriarFichaScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();

  /// Controllers dos campos
  final _loteController = TextEditingController();
  final _touroController = TextEditingController();
  final _obsController = TextEditingController();

  /// Estado da data
  DateTime? _dataInicio;

  /// Dropdowns
  String? _protocoloSelecionado;
  String? _diagnosticoSelecionado;

  /// Listas mock
  final protocolos = ['CE8 (Cipionato no DB)', 'Protocolo 2', 'Protocolo 3'];
  final diagnosticos = ['Prenha', 'Vazia', 'Repetição'];

  /// Controller da animação
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;

  /// ---------- INIT ----------
  @override
  void initState() {
    super.initState();

    /// Cria animação de escala (efeito "pop")
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );

    _scaleAnimation = Tween<double>(begin: 0.7, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOutBack),
    );
  }

  /// ---------- DISPOSE ----------
  @override
  void dispose() {
    _animationController.dispose();
    _loteController.dispose();
    _touroController.dispose();
    _obsController.dispose();
    super.dispose();
  }

  /// ---------- SELECIONAR DATA ----------
  Future<void> _selecionarData() async {
    final data = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );

    if (data != null) {
      setState(() => _dataInicio = data);
    }
  }

  /// ---------- SALVAR FICHA ----------
  void _salvarFicha() async {
    if (!_formKey.currentState!.validate()) return;

    if (_dataInicio == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Selecione a data')));
      return;
    }

    if (_protocoloSelecionado == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Selecione o protocolo')));
      return;
    }

    final config = protocolosConfig[_protocoloSelecionado];

    final dataIatf = _dataInicio!.add(Duration(days: config?['iatf'] ?? 0));

    final dataFim = _dataInicio!.add(Duration(days: config?['fim'] ?? 0));

    final novoLote = LoteModel(
      titulo: _loteController.text,
      subtitulo: _protocoloSelecionado ?? '',
      dataInicio: _dataInicio!,
      dataIatf: dataIatf,
      dataFim: dataFim,
      diagnostico: _diagnosticoSelecionado ?? 'Não informado',
      observacoes: _obsController.text.isEmpty
          ? 'Sem observações'
          : _obsController.text,
    );

    ref.read(lotesProvider.notifier).adicionarLote(novoLote);

    _animationController.forward(from: 0);

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) {
        return ScaleTransition(
          scale: _scaleAnimation,
          child: AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            content: Row(
              children: const [
                Icon(Icons.check_circle, color: AppColors.success, size: 60),
                SizedBox(width: 16),
                Expanded(
                  child: Text(
                    "Ficha criada com sucesso!",
                    style: TextStyle(fontSize: 16),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );

    await Future.delayed(const Duration(milliseconds: 1500));

    if (mounted) {
      Navigator.pop(context);
      Navigator.pop(context);
    }
  }

  /// ---------- FORMATA DATA ----------
  String _formatarData(DateTime? data) {
    if (data == null) return 'Selecione';
    return DateFormat('dd/MM/yyyy').format(data);
  }

  /// ---------- BUILD ----------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Nova Ficha'),

        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,

        shape: Border(bottom: BorderSide(color: Colors.white, width: 1)),
      ),

      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              _campoTexto('Nome Lote', _loteController, 'Ex: Lote 1'),
              const SizedBox(height: 16),

              _campoData(),
              const SizedBox(height: 16),

              _dropdown(
                label: 'Protocolo',
                value: _protocoloSelecionado,
                items: protocolos,
                onChanged: (v) => setState(() => _protocoloSelecionado = v),
              ),

              const SizedBox(height: 16),

              _campoTexto('Touro', _touroController, 'Ex: Touro 123'),
              const SizedBox(height: 16),

              _dropdown(
                label: 'Diagnóstico',
                value: _diagnosticoSelecionado,
                items: diagnosticos,
                onChanged: (v) => setState(() => _diagnosticoSelecionado = v),
              ),

              const SizedBox(height: 16),

              _campoObservacoes(),
              const SizedBox(height: 30),

              _destinoFicha(),
              const SizedBox(height: 20),

              /// Botão fixo respeitando botões do celular
              SafeArea(
                top: false,
                child: SizedBox(
                  height: 52,
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.success,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onPressed: _salvarFicha,
                    child: const Text(
                      'Criar e Enviar',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// ---------- COMPONENTES UI ----------

  Widget _campoTexto(
    String label,
    TextEditingController controller,
    String hint,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          decoration: InputDecoration(
            hintText: hint,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
          validator: (v) => v == null || v.isEmpty ? 'Obrigatório' : null,
        ),
      ],
    );
  }

  Widget _campoData() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Data Início'),
        const SizedBox(height: 6),
        InkWell(
          onTap: _selecionarData,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(_formatarData(_dataInicio)),
                const Icon(Icons.calendar_today),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _dropdown({
    required String label,
    required String? value,
    required List<String> items,
    required Function(String?) onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label),
        const SizedBox(height: 6),
        DropdownButtonFormField<String>(
          value: value,
          items: items
              .map((e) => DropdownMenuItem(value: e, child: Text(e)))
              .toList(),
          onChanged: onChanged,
          decoration: InputDecoration(
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
      ],
    );
  }

  Widget _campoObservacoes() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Observações'),
        const SizedBox(height: 6),
        TextFormField(
          controller: _obsController,
          maxLines: 4,
          decoration: InputDecoration(
            hintText: 'Observações adicionais...',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
      ],
    );
  }
}

/// ---------- DESTINO FICHA ----------
Widget _destinoFicha() {
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
    decoration: BoxDecoration(
      color: Colors.blue.shade50,
      borderRadius: BorderRadius.circular(12),
    ),
    child: Row(
      children: const [
        Icon(Icons.send, size: 18, color: Colors.blue),
        SizedBox(width: 8),
        Text('Ficha será enviada para: ', style: TextStyle(fontSize: 13)),
        Text(
          'FAZENDA JLC',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.bold,
            color: Colors.blue,
          ),
        ),
      ],
    ),
  );
}

final Map<String, Map<String, int>> protocolosConfig = {
  'CE8 (Cipionato no DB)': {'iatf': 8, 'fim': 24},
  'Protocolo 2': {'iatf': 9, 'fim': 26},
  'Protocolo 3': {'iatf': 7, 'fim': 22},
};
