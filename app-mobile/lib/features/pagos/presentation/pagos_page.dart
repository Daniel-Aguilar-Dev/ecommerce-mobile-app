import 'package:ecommerce_app/core/ui/app_toast.dart';
import 'package:ecommerce_app/features/auth/presentation/auth_view_model.dart';
import 'package:ecommerce_app/features/pagos/domain/pago_pendiente.dart';
import 'package:ecommerce_app/features/pagos/presentation/pagos_view_model.dart';
import 'package:ecommerce_app/ventas/domain/metodo_pago.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

class PagosPage extends StatelessWidget {
  const PagosPage({super.key});

  @override
  Widget build(BuildContext context) {
    final cliente = context.read<AuthViewModel>().session?.usuario.rol == 'CLIENTE';
    return ChangeNotifierProvider(
      create: (context) => PagosViewModel(repository: context.read())..cargar(cliente: cliente),
      child: _PagosView(cliente: cliente),
    );
  }
}

class _PagosView extends StatefulWidget {
  const _PagosView({required this.cliente});
  final bool cliente;
  @override
  State<_PagosView> createState() => _PagosViewState();
}

class _PagosViewState extends State<_PagosView> {
  final _clienteController = TextEditingController();
  @override
  void dispose() { _clienteController.dispose(); super.dispose(); }

  Future<void> _fecha(bool inicio, PagosViewModel vm) async {
    final hoy = DateTime.now();
    final fecha = await showDatePicker(context: context,
      initialDate: inicio ? (vm.desde ?? hoy) : (vm.hasta ?? hoy),
      firstDate: DateTime(2020), lastDate: DateTime(hoy.year + 10));
    if (fecha == null || !mounted) return;
    setState(() { if (inicio) { vm.desde = fecha; } else { vm.hasta = fecha; } });
    await vm.cargar(cliente: widget.cliente);
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<PagosViewModel>();
    final hoy = DateTime.now();
    return Column(children: [
      if (!widget.cliente) Padding(padding: const EdgeInsets.fromLTRB(16, 12, 16, 4), child: TextField(
        controller: _clienteController,
        decoration: InputDecoration(labelText: 'Filtrar por cliente', prefixIcon: const Icon(Icons.search),
          suffixIcon: IconButton(icon: const Icon(Icons.clear), onPressed: () { _clienteController.clear(); vm.setFiltroCliente(''); }),
          border: const OutlineInputBorder()),
        onChanged: vm.setFiltroCliente,
      )),
      Padding(padding: const EdgeInsets.symmetric(horizontal: 12), child: Wrap(spacing: 4, children: [
        TextButton.icon(onPressed: () => _fecha(true, vm), icon: const Icon(Icons.calendar_today),
          label: Text(vm.desde == null ? 'Desde vencimiento' : DateFormat('dd/MM/yy').format(vm.desde!))),
        TextButton.icon(onPressed: () => _fecha(false, vm), icon: const Icon(Icons.event),
          label: Text(vm.hasta == null ? 'Hasta vencimiento' : DateFormat('dd/MM/yy').format(vm.hasta!))),
        if (vm.desde != null || vm.hasta != null) TextButton(onPressed: () { setState(() { vm.desde = null; vm.hasta = null; }); vm.cargar(cliente: widget.cliente); }, child: const Text('Limpiar fechas')),
        IconButton(onPressed: vm.loading ? null : () => vm.cargar(cliente: widget.cliente), icon: const Icon(Icons.refresh), tooltip: 'Actualizar'),
      ])),
      if (vm.loading) const LinearProgressIndicator(),
      if (vm.error != null) Padding(padding: const EdgeInsets.all(12), child: Text(vm.error!, style: TextStyle(color: Theme.of(context).colorScheme.error))),
      Expanded(child: vm.loading && vm.pagos.isEmpty ? const Center(child: CircularProgressIndicator())
        : vm.filtrados.isEmpty ? const Center(child: Text('No hay pagos pendientes con estos filtros'))
        : ListView.builder(padding: const EdgeInsets.all(12), itemCount: vm.filtrados.length,
          itemBuilder: (context, index) {
            final pago = vm.filtrados[index];
            final vencido = pago.fechaPagoEsperada != null && pago.fechaPagoEsperada!.isBefore(DateTime(hoy.year, hoy.month, hoy.day));
            return Card(child: ListTile(
              title: Text(widget.cliente ? 'Venta #${pago.ventaId}' : pago.cliente, style: const TextStyle(fontWeight: FontWeight.w600)),
              subtitle: Text('Venta ${DateFormat('dd/MM/yyyy').format(pago.fechaVenta)} · Vence ${pago.fechaPagoEsperada == null ? 'Sin fecha' : DateFormat('dd/MM/yyyy').format(pago.fechaPagoEsperada!)}\n'
                  'Total \$${pago.total.toStringAsFixed(2)} · Pagado \$${pago.montoPagado.toStringAsFixed(2)} · Saldo \$${pago.saldoPendiente.toStringAsFixed(2)}',
                  style: TextStyle(color: vencido ? Colors.red.shade700 : null)),
              isThreeLine: true, trailing: Icon(vencido ? Icons.warning_amber : Icons.chevron_right, color: vencido ? Colors.red : null),
              onTap: () => _detalle(pago),
            ));
          })),
    ]);
  }

  Future<void> _detalle(PagoPendiente pago) async {
    await showDialog<void>(context: context, builder: (dialogContext) => AlertDialog(
      title: Text(widget.cliente ? 'Detalle de venta #${pago.ventaId}' : pago.cliente),
      content: SizedBox(width: 420, child: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Total \$${pago.total.toStringAsFixed(2)} · Pagado \$${pago.montoPagado.toStringAsFixed(2)} · Saldo \$${pago.saldoPendiente.toStringAsFixed(2)}'),
        const SizedBox(height: 16), const Text('Historial de pagos', style: TextStyle(fontWeight: FontWeight.bold)),
        if (pago.historial.isEmpty) const Text('Aún no hay abonos registrados.'),
        for (final abono in pago.historial) ListTile(contentPadding: EdgeInsets.zero,
          title: Text('\$${abono.monto.toStringAsFixed(2)} · ${_metodo(abono.metodo)}'),
          subtitle: Text('${DateFormat('dd/MM/yyyy HH:mm').format(abono.fecha)}${abono.registradoPor != null ? ' · ${abono.registradoPor}' : abono.registradoPorId == null ? '' : ' · Usuario #${abono.registradoPorId}'}')),
      ]))),
      actions: [
        if (!widget.cliente && pago.saldoPendiente > 0) TextButton(onPressed: () async {
          Navigator.pop(dialogContext);
          await _registrar(pago);
        }, child: const Text('Registrar abono')),
        TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Cerrar')),
      ],
    ));
  }

  Future<void> _registrar(PagoPendiente pago) async {
    final monto = TextEditingController(text: pago.saldoPendiente.toStringAsFixed(2));
    var metodo = MetodoPago.M_EFECTIVO;
    var liquidar = false;
    final ok = await showDialog<bool>(context: context, builder: (dialogContext) => StatefulBuilder(builder: (context, setDialogState) => AlertDialog(
      title: Text('Abonar a venta #${pago.ventaId}'),
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        TextField(controller: monto, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: const InputDecoration(labelText: 'Monto', prefixText: '\$ ')),
        DropdownButtonFormField<MetodoPago>(value: metodo, decoration: const InputDecoration(labelText: 'Método'),
          items: [for (final m in MetodoPago.values) DropdownMenuItem(value: m, child: Text(_metodo(m)))], onChanged: (v) { if (v != null) setDialogState(() => metodo = v); }),
        CheckboxListTile(value: liquidar, contentPadding: EdgeInsets.zero, title: const Text('Liquidar saldo completo'), onChanged: (v) => setDialogState(() => liquidar = v ?? false)),
      ]),
      actions: [TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancelar')),
        FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Guardar'))],
    )));
    if (ok == true && mounted) {
      final value = double.tryParse(monto.text);
      if (!liquidar && (value == null || value <= 0 || value > pago.saldoPendiente)) {
        AppToast.show(context, variant: ToastType.error, title: 'Ingresa un monto válido menor o igual al saldo');
      } else {
        final success = await context.read<PagosViewModel>().abonar(ventaId: pago.ventaId,
          monto: liquidar ? pago.saldoPendiente : value!, metodo: metodo, liquidar: liquidar, cliente: widget.cliente);
        if (mounted) AppToast.show(context, variant: success ? ToastType.success : ToastType.error,
          title: success ? 'Abono registrado' : context.read<PagosViewModel>().error ?? 'No se pudo registrar el abono');
      }
    }
    monto.dispose();
  }

  String _metodo(MetodoPago metodo) => switch (metodo) {
    MetodoPago.M_EFECTIVO => 'Efectivo', MetodoPago.M_TARJETA => 'Tarjeta', MetodoPago.M_TRANSFERENCIA => 'Transferencia',
  };
}
