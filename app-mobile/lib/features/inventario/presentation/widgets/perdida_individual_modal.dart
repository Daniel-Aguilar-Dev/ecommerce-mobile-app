import 'package:ecommerce_app/core/ui/app_toast.dart';
import 'package:ecommerce_app/core/theme/colors.dart';
import 'package:ecommerce_app/features/inventario/domain/salida_repository.dart';
import 'package:ecommerce_app/features/inventario/presentation/viewmodel/salida_view_model.dart';
import 'package:ecommerce_app/features/productos/domain/producto.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class PerdidaIndividualModal extends StatelessWidget {
  const PerdidaIndividualModal({super.key, required this.producto});
  final Producto producto;
  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
    create: (context) => SalidaViewModel(repository: context.read<SalidaRepository>()),
    child: _FormularioSalida(producto: producto),
  );
}

class _FormularioSalida extends StatefulWidget {
  const _FormularioSalida({required this.producto});
  final Producto producto;
  @override
  State<_FormularioSalida> createState() => _FormularioSalidaState();
}

class _FormularioSalidaState extends State<_FormularioSalida> {
  final _formKey = GlobalKey<FormState>();
  final _cantidad = TextEditingController();
  final _observaciones = TextEditingController();
  String? _motivo;
  static const _motivos = {
    'DANADO': 'Dañado', 'VENCIDO': 'Vencido', 'ROBO_EXTRAVIO': 'Robo/extravío',
    'ERROR_DE_CONTEO': 'Error de conteo', 'USO_INTERNO': 'Uso interno',
  };
  int get _disponible => widget.producto.stockActual - widget.producto.stockReservado;

  @override
  void dispose() { _cantidad.dispose(); _observaciones.dispose(); super.dispose(); }

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;
    final vm = context.read<SalidaViewModel>();
    final ok = await vm.registrar(productoId: widget.producto.id, cantidad: int.parse(_cantidad.text), motivo: _motivo!, observaciones: _observaciones.text);
    if (!mounted) return;
    if (ok) {
      AppToast.show(context, variant: ToastType.success, title: 'Merma registrada correctamente');
      Navigator.pop(context, true);
    } else if (vm.error != null) {
      AppToast.show(context, variant: ToastType.error, title: 'No se pudo registrar la merma', message: vm.error!);
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<SalidaViewModel>();
    final fecha = DateTime.now();
    return PopScope(canPop: !vm.guardando, child: AlertDialog(
      backgroundColor: Colors.white,
      titlePadding: const EdgeInsets.fromLTRB(18, 18, 14, 4),
      title: Row(children: [const Expanded(child: Text('Registrar salida', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 22, color: Color(0xFF344054)))), IconButton(onPressed: vm.guardando ? null : () => Navigator.pop(context), icon: const Icon(Icons.close))]),
      contentPadding: const EdgeInsets.fromLTRB(18, 0, 18, 8),
      content: SizedBox(width: 420, child: Form(key: _formKey, child: SingleChildScrollView(child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
        _label('Producto'), _read(widget.producto.nombre), const SizedBox(height: 8),
        Row(children: [Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [_label('Fecha'), _read('${fecha.day.toString().padLeft(2, '0')}/${fecha.month.toString().padLeft(2, '0')}/${fecha.year}') ])), const SizedBox(width: 8), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [_label('Cantidad', required: true), TextFormField(controller: _cantidad, decoration: _input(hint: 'Disponible: $_disponible'), keyboardType: TextInputType.number, validator: (value) { final amount = int.tryParse(value ?? ''); if (amount == null || amount <= 0) return 'Ingresa una cantidad mayor que cero'; if (amount > _disponible) return 'Supera el stock disponible ($_disponible)'; return null; })]))]),
        const SizedBox(height: 8), _label('Motivo', required: true), DropdownButtonFormField<String>(value: _motivo, decoration: _input(), items: _motivos.entries.map((e) => DropdownMenuItem(value: e.key, child: Text(e.value))).toList(), onChanged: vm.guardando ? null : (value) => setState(() => _motivo = value), validator: (value) => value == null ? 'Selecciona un motivo' : null),
        const SizedBox(height: 8), _label('Observaciones'), TextFormField(controller: _observaciones, decoration: _input(hint: 'Opcional'), maxLength: 500, maxLines: 2),
        const Text('* Campos obligatorios', style: TextStyle(color: Color(0xFFFF4D57), fontSize: 12)),
      ])))),
      actionsPadding: const EdgeInsets.fromLTRB(18, 4, 18, 18),
      actions: [OutlinedButton(onPressed: vm.guardando ? null : () => Navigator.pop(context), style: OutlinedButton.styleFrom(foregroundColor: Colors.grey, side: const BorderSide(color: Colors.grey), minimumSize: const Size(120, 44)), child: const Text('Cancelar')), FilledButton(onPressed: vm.guardando ? null : _guardar, style: FilledButton.styleFrom(backgroundColor: AppColors.primario.c400, minimumSize: const Size(120, 44)), child: vm.guardando ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Text('Confirmar'))],
    ));
  }

  Widget _label(String text, {bool required = false}) => Padding(padding: const EdgeInsets.only(bottom: 3), child: Text.rich(TextSpan(text: text, style: const TextStyle(fontSize: 12, color: Color(0xFF344054)), children: [if (required) const TextSpan(text: ' *', style: TextStyle(color: Color(0xFFFF4D57), fontWeight: FontWeight.bold))])));
  InputDecoration _input({String? hint}) => InputDecoration(hintText: hint, isDense: true, contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10), border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)), enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Color(0xFF475467))));
  Widget _read(String text) => InputDecorator(decoration: _input(), child: Text(text, style: const TextStyle(fontSize: 12, color: Color(0xFF475467))));
}
