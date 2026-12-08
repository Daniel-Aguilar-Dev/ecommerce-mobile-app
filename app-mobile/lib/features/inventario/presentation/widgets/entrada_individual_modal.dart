import 'package:ecommerce_app/core/ui/app_toast.dart';
import 'package:ecommerce_app/core/theme/colors.dart';
import 'package:ecommerce_app/features/inventario/domain/entrada_repository.dart';
import 'package:ecommerce_app/features/inventario/presentation/viewmodel/entrada_view_model.dart';
import 'package:ecommerce_app/features/productos/domain/producto.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class EntradaIndividualModal extends StatelessWidget {
  const EntradaIndividualModal({super.key, required this.producto});
  final Producto producto;

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
    create: (context) =>
        EntradaViewModel(repository: context.read<EntradaRepository>()),
    child: _FormularioEntrada(producto: producto),
  );
}

class _FormularioEntrada extends StatefulWidget {
  const _FormularioEntrada({required this.producto});
  final Producto producto;

  @override
  State<_FormularioEntrada> createState() => _FormularioEntradaState();
}

class _FormularioEntradaState extends State<_FormularioEntrada> {
  final _formKey = GlobalKey<FormState>();
  final _proveedor = TextEditingController();
  final _cantidad = TextEditingController();
  final _costo = TextEditingController();
  final _precioVenta = TextEditingController();
  DateTime _fecha = DateUtils.dateOnly(DateTime.now());

  @override
  void dispose() {
    _proveedor.dispose();
    _cantidad.dispose();
    _costo.dispose();
    _precioVenta.dispose();
    super.dispose();
  }

  String? _requerido(String? value) => value == null || value.trim().isEmpty
      ? 'Este campo es obligatorio'
      : null;

  String? _positivo(String? value) {
    final requerido = _requerido(value);
    if (requerido != null) return requerido;
    final numero = double.tryParse(value!.trim());
    return numero == null || numero <= 0
        ? 'Ingresa un valor mayor que cero'
        : null;
  }

  Future<void> _seleccionarFecha() async {
    final fecha = await showDatePicker(
      context: context,
      initialDate: _fecha,
      firstDate: DateTime(2000),
      lastDate: DateUtils.dateOnly(DateTime.now()),
    );
    if (fecha != null && mounted) setState(() => _fecha = fecha);
  }

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;
    final vm = context.read<EntradaViewModel>();
    vm.limpiarMensajes();
    final guardado = await vm.registrar(
      productoId: widget.producto.id,
      cantidad: int.parse(_cantidad.text.trim()),
      precioCompra: double.parse(_costo.text.trim()),
      precioVenta: double.parse(_precioVenta.text.trim()),
      proveedor: _proveedor.text,
      fecha: _fecha,
    );
    if (!mounted) return;
    if (guardado) {
      AppToast.show(
        context,
        variant: ToastType.success,
        title: 'Entrada registrada correctamente',
      );
      Navigator.of(context).pop(true);
    } else if (vm.error != null) {
      AppToast.show(
        context,
        variant: ToastType.error,
        title: 'No se pudo registrar la entrada',
        message: vm.error!,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<EntradaViewModel>();
    return PopScope(
      canPop: !vm.guardando,
      child: AlertDialog(
        backgroundColor: Colors.white,
        titlePadding: const EdgeInsets.fromLTRB(18, 18, 14, 4),
        title: Row(
          children: [
            const Expanded(
              child: Text(
                'Registrar entrada',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 22,
                  color: Color(0xFF344054),
                ),
              ),
            ),
            IconButton(
              onPressed: vm.guardando ? null : () => Navigator.pop(context),
              icon: const Icon(Icons.close, size: 20, color: Color(0xFF767778)),
            ),
          ],
        ),
        contentPadding: const EdgeInsets.fromLTRB(18, 0, 18, 8),
        content: SizedBox(
          width: 420,
          child: Form(
            key: _formKey,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  _label('Producto'),
                  _readonly(widget.producto.nombre),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _label('Fecha'),
                            _readonly(
                              '${_fecha.day.toString().padLeft(2, '0')}/${_fecha.month.toString().padLeft(2, '0')}/${_fecha.year}',
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _label('Cantidad', required: true),
                            TextFormField(
                              controller: _cantidad,
                              decoration: _decoration(
                                hint: widget.producto.unidadMedia,
                              ),
                              keyboardType: TextInputType.number,
                              validator: (value) {
                                final requerido = _requerido(value);
                                if (requerido != null) return requerido;
                                final cantidad = int.tryParse(value!.trim());
                                return cantidad == null || cantidad <= 0
                                    ? 'Ingresa una cantidad entera mayor que cero'
                                    : null;
                              },
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _label('Precio de compra', required: true),
                            TextFormField(
                              controller: _costo,
                              decoration: _decoration(),
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                    decimal: true,
                                  ),
                              validator: _positivo,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _label('Precio de venta', required: true),
                            TextFormField(
                              controller: _precioVenta,
                              decoration: _decoration(),
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                    decimal: true,
                                  ),
                              validator: _positivo,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  _label('Proveedor'),
                  TextFormField(
                    controller: _proveedor,
                    decoration: _decoration(hint: 'Opcional'),
                    textCapitalization: TextCapitalization.words,
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    '* Campos obligatorios',
                    style: TextStyle(color: Color(0xFFFF4D57), fontSize: 12),
                  ),
                ],
              ),
            ),
          ),
        ),
        actionsPadding: const EdgeInsets.fromLTRB(18, 4, 18, 18),
        actions: [
          OutlinedButton(
            onPressed: vm.guardando ? null : () => Navigator.pop(context),
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.grey,
              side: const BorderSide(color: Colors.grey),
              minimumSize: const Size(120, 44),
            ),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: vm.guardando ? null : _guardar,
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.primario.c400,
              minimumSize: const Size(120, 44),
            ),
            child: vm.guardando
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Text(
                    'Confirmar',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _label(String text, {bool required = false}) => Padding(
    padding: const EdgeInsets.only(bottom: 3),
    child: Text.rich(
      TextSpan(
        text: text,
        style: const TextStyle(fontSize: 12, color: Color(0xFF344054)),
        children: [
          if (required)
            const TextSpan(
              text: ' *',
              style: TextStyle(
                color: Color(0xFFFF4D57),
                fontWeight: FontWeight.bold,
              ),
            ),
        ],
      ),
    ),
  );

  InputDecoration _decoration({String? hint}) => InputDecoration(
    hintText: hint,
    hintStyle: const TextStyle(
      color: Color(0xFF98A2B3),
      fontStyle: FontStyle.italic,
    ),
    isDense: true,
    contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: const BorderSide(color: Color(0xFF475467)),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: BorderSide(color: AppColors.primario.c400),
    ),
  );

  Widget _readonly(String value) => InputDecorator(
    decoration: _decoration(),
    child: Text(
      value,
      style: const TextStyle(fontSize: 12, color: Color(0xFF475467)),
    ),
  );
}
