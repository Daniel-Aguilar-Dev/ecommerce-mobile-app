import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../domain/dashboard_reporte.dart';
import 'dashboard_view_model.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
        create: (context) => DashboardViewModel(repository: context.read())..cargar(),
        child: const _DashboardView(),
      );
}

class _DashboardView extends StatelessWidget {
  const _DashboardView();

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<DashboardViewModel>();
    final data = vm.data;
    final money = NumberFormat.currency(locale: 'es_MX', symbol: '\$');
    return RefreshIndicator(
      onRefresh: vm.cargar,
      child: ListView(padding: const EdgeInsets.all(16), children: [
        Wrap(spacing: 8, children: [for (final p in PeriodoReporte.values) ChoiceChip(label: Text(p.etiqueta), selected: vm.periodo == p, onSelected: (_) => vm.cambiarPeriodo(p))]),
        const SizedBox(height: 8),
        Row(children: [Expanded(child: Text(data == null ? 'Periodo: ${vm.periodo.etiqueta}' : '${DateFormat('dd/MM/yyyy').format(data.fechaInicio)} – ${DateFormat('dd/MM/yyyy').format(data.fechaFin)}')), IconButton(tooltip: 'Elegir fecha de referencia', onPressed: () async { final now = DateTime.now(); final date = await showDatePicker(context: context, initialDate: vm.referencia, firstDate: DateTime(2020), lastDate: DateTime(now.year + 1)); if (date != null) await vm.cambiarFecha(date); }, icon: const Icon(Icons.calendar_month))]),
        if (vm.cargando) const LinearProgressIndicator(),
        if (vm.error != null) Card(child: Padding(padding: const EdgeInsets.all(12), child: Text(vm.error!, style: TextStyle(color: Theme.of(context).colorScheme.error)))),
        if (data != null) ...[
          _Section(title: 'Resumen financiero', child: Column(children: [
            _Metric('Ingresos por ventas', money.format(data.ingresosVentas)),
            _Metric('Compras de mercancía', money.format(data.comprasMercancia)),
            _Metric('Costo de mercancía vendida', money.format(data.costoMercanciaVendida)),
            _Metric('Pérdidas por mermas', money.format(data.perdidasMermas)),
            const Divider(),
            _Metric('Utilidad estimada', money.format(data.utilidadEstimada), highlight: true),
          ])),
          _Section(title: 'Stock bajo (${data.stockBajo.length})', child: data.stockBajo.isEmpty ? const Text('No hay productos con stock bajo.') : Column(children: [for (final p in data.stockBajo) ListTile(contentPadding: EdgeInsets.zero, title: Text(p.nombre), subtitle: Text('Stock ${p.actual} · Mínimo ${p.minimo}'), leading: const Icon(Icons.warning_amber_rounded))])),
          _Section(title: 'Adeudos · ${money.format(data.totalAdeudos)}', child: data.adeudosPorCliente.isEmpty ? const Text('No hay adeudos pendientes.') : Column(children: [for (final a in data.adeudosPorCliente) ListTile(contentPadding: EdgeInsets.zero, title: Text(a.cliente), subtitle: Text(a.fechaPagoEsperada == null ? 'Sin fecha estimada' : 'Fecha estimada ${DateFormat('dd/MM/yyyy').format(a.fechaPagoEsperada!)}'), trailing: Text(money.format(a.monto), style: TextStyle(color: a.fechaPagoEsperada != null && a.fechaPagoEsperada!.isBefore(DateUtils.dateOnly(DateTime.now())) ? Colors.red : null, fontWeight: FontWeight.w600)))])),
        ],
      ]),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child});
  final String title;
  final Widget child;
  @override
  Widget build(BuildContext context) => Card(margin: const EdgeInsets.only(top: 14), child: Padding(padding: const EdgeInsets.all(14), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: Theme.of(context).textTheme.titleMedium), const SizedBox(height: 8), child])));
}

class _Metric extends StatelessWidget {
  const _Metric(this.label, this.value, {this.highlight = false});
  final String label;
  final String value;
  final bool highlight;
  @override
  Widget build(BuildContext context) => Padding(padding: const EdgeInsets.symmetric(vertical: 5), child: Row(children: [Expanded(child: Text(label)), Text(value, style: TextStyle(fontWeight: FontWeight.w600, color: highlight && value.startsWith('-') ? Colors.red : null))]));
}
