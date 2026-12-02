import 'package:ecommerce_app/core/theme/colors.dart';
import 'package:ecommerce_app/core/ui/app_toast.dart';
import 'package:ecommerce_app/features/productos/domain/producto.dart';
import 'package:ecommerce_app/features/auth/presentation/auth_view_model.dart';
import 'package:ecommerce_app/features/ventas/domain/venta.dart';
import 'package:ecommerce_app/features/ventas/presentation/venta_view_model.dart';
import 'package:ecommerce_app/ventas/domain/metodo_pago.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

class VentasPage extends StatelessWidget {
  const VentasPage({super.key});

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
        create: (context) => VentaViewModel(
          ventaRepository: context.read(),
          productoRepository: context.read(),
        )..cargar(),
        child: const _VentasView(),
      );
}

class _VentasView extends StatefulWidget {
  const _VentasView();

  @override
  State<_VentasView> createState() => _VentasViewState();
}

class _VentasViewState extends State<_VentasView>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs = TabController(length: 2, vsync: this);

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<VentaViewModel>();
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 12, 0),
          child: Row(
            children: [
              Expanded(
                child: TabBar(
                  controller: _tabs,
                  tabs: const [
                    Tab(text: 'Registrar venta'),
                    Tab(text: 'Historial'),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Actualizar ventas',
                onPressed: vm.isFetching ? null : vm.cargar,
                icon: const Icon(Icons.refresh),
              ),
            ],
          ),
        ),
        if (vm.isFetching) const LinearProgressIndicator(),
        if (vm.errorMessage != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Text(
              vm.errorMessage!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
        Expanded(
          child: TabBarView(
            controller: _tabs,
            children: [
              _RegistroVentaTab(onCreated: () => _tabs.animateTo(1)),
              const _HistorialVentasTab(),
            ],
          ),
        ),
      ],
    );
  }
}

class _RegistroVentaTab extends StatefulWidget {
  const _RegistroVentaTab({required this.onCreated});

  final VoidCallback onCreated;

  @override
  State<_RegistroVentaTab> createState() => _RegistroVentaTabState();
}

class _RegistroVentaTabState extends State<_RegistroVentaTab>
    with SingleTickerProviderStateMixin {
  late final TabController _steps = TabController(length: 2, vsync: this);
  final _searchController = TextEditingController();
  final _montoInicialController = TextEditingController();
  final Map<int, _LineaCarrito> _carrito = {};
  MetodoPago _metodoPago = MetodoPago.M_EFECTIVO;
  int? _clienteId;
  DateTime? _fechaPagoEsperada;
  bool _credito = false;
  bool _recibirMontoInicial = false;

  @override
  void dispose() {
    _steps.dispose();
    _searchController.dispose();
    _montoInicialController.dispose();
    super.dispose();
  }

  double get _total => _carrito.values.fold(
        0,
        (total, linea) => total + linea.producto.precioVenta * linea.cantidad,
      );

  void _agregar(Producto producto) {
    final disponible = producto.stockActual - producto.stockReservado;
    final actual = _carrito[producto.id]?.cantidad ?? 0;
    if (actual >= disponible) {
      AppToast.show(
        context,
        variant: ToastType.warning,
        title: 'No hay más unidades disponibles',
      );
      return;
    }
    setState(() {
      _carrito[producto.id] = _LineaCarrito(producto, actual + 1);
    });
  }

  void _cambiarCantidad(Producto producto, int diferencia) {
    final actual = _carrito[producto.id]?.cantidad ?? 0;
    final nueva = actual + diferencia;
    if (nueva <= 0) {
      setState(() => _carrito.remove(producto.id));
      return;
    }
    final disponible = producto.stockActual - producto.stockReservado;
    if (nueva > disponible) return;
    setState(() => _carrito[producto.id] = _LineaCarrito(producto, nueva));
  }

  Future<void> _elegirFecha() async {
    final hoy = DateUtils.dateOnly(DateTime.now());
    final fecha = await showDatePicker(
      context: context,
      initialDate: _fechaPagoEsperada ?? hoy,
      firstDate: hoy,
      lastDate: DateTime(hoy.year + 10),
      helpText: 'Fecha estimada de pago',
      cancelText: 'Cancelar',
      confirmText: 'Seleccionar',
    );
    if (fecha != null && mounted) {
      setState(() => _fechaPagoEsperada = fecha);
    }
  }

  Future<void> _confirmarVenta() async {
    if (_carrito.isEmpty) {
      _mensaje('Agrega al menos un producto');
      _steps.animateTo(0);
      return;
    }
    if (_credito && _clienteId == null) {
      _mensaje('Selecciona el cliente que solicita la venta a crédito');
      return;
    }
    if (_credito && _fechaPagoEsperada == null) {
      _mensaje('Selecciona la fecha estimada de pago');
      return;
    }

    final montoInicial = _credito && _recibirMontoInicial
        ? double.tryParse(_montoInicialController.text.trim())
        : null;
    if (_recibirMontoInicial && (montoInicial == null || montoInicial <= 0)) {
      _mensaje('Ingresa un monto inicial mayor a cero');
      return;
    }
    if (montoInicial != null && montoInicial > _total) {
      _mensaje('El monto inicial no puede superar el total');
      return;
    }

    final vm = context.read<VentaViewModel>();
    final venta = await vm.crear(
      items: _carrito.values
          .map((linea) => {
                'productoId': linea.producto.id,
                'cantidad': linea.cantidad,
              })
          .toList(),
      metodoPago: _metodoPago,
      credito: _credito,
      clienteId: _credito ? _clienteId : null,
      fechaPagoEsperada: _credito ? _fechaPagoEsperada : null,
      montoInicial: montoInicial,
    );
    if (!mounted) return;
    if (venta == null) {
      AppToast.show(
        context,
        variant: ToastType.error,
        title: vm.errorMessage ?? 'No fue posible registrar la venta',
      );
      return;
    }

    setState(() {
      _carrito.clear();
      _credito = false;
      _clienteId = null;
      _fechaPagoEsperada = null;
      _recibirMontoInicial = false;
      _montoInicialController.clear();
      _metodoPago = MetodoPago.M_EFECTIVO;
    });
    await vm.cargar();
    if (!mounted) return;
    AppToast.show(
      context,
      variant: ToastType.success,
      title: 'Venta #${venta.id} registrada correctamente',
    );
    widget.onCreated();
  }

  void _mensaje(String texto) {
    AppToast.show(
      context,
      variant: ToastType.warning,
      title: texto,
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<VentaViewModel>();
    final query = _searchController.text.trim().toLowerCase();
    final productos = vm.productos.where((producto) {
      if (producto.estado.name != 'PROD_ACTIVO') return false;
      final stock = producto.stockActual - producto.stockReservado;
      if (stock <= 0) return false;
      return query.isEmpty ||
          producto.nombre.toLowerCase().contains(query) ||
          producto.marca.toLowerCase().contains(query) ||
          (producto.sku?.toLowerCase().contains(query) ?? false);
    }).toList();

    return Column(
      children: [
        TabBar(
          controller: _steps,
          tabs: const [
            Tab(text: 'Productos'),
            Tab(text: 'Pago'),
          ],
        ),
        Expanded(
          child: TabBarView(
            controller: _steps,
            children: [
              _productosTab(productos),
              _pagoTab(vm),
            ],
          ),
        ),
      ],
    );
  }

  Widget _productosTab(List<Producto> productos) => Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              controller: _searchController,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: 'Buscar un producto',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Limpiar búsqueda',
                        onPressed: () {
                          _searchController.clear();
                          setState(() {});
                        },
                        icon: const Icon(Icons.close),
                      ),
                border: const OutlineInputBorder(),
              ),
            ),
          ),
          if (_carrito.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.shopping_basket_outlined),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              '${_carrito.length} productos seleccionados',
                              style: const TextStyle(fontWeight: FontWeight.w600),
                            ),
                          ),
                          Text('\$${_total.toStringAsFixed(2)}'),
                        ],
                      ),
                      const Divider(height: 16),
                      for (final linea in _carrito.values)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  linea.producto.nombre,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              _CantidadControl(
                                cantidad: linea.cantidad,
                                onMenos: () => _cambiarCantidad(linea.producto, -1),
                                onMas: () => _cambiarCantidad(linea.producto, 1),
                              ),
                              IconButton(
                                tooltip: 'Quitar producto',
                                visualDensity: VisualDensity.compact,
                                onPressed: () => setState(
                                  () => _carrito.remove(linea.producto.id),
                                ),
                                icon: const Icon(Icons.delete_outline),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          Expanded(
            child: productos.isEmpty
                ? const Center(child: Text('No hay productos con stock disponible'))
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                    itemCount: productos.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 4),
                    itemBuilder: (context, index) {
                      final producto = productos[index];
                      final disponible =
                          producto.stockActual - producto.stockReservado;
                      final cantidad = _carrito[producto.id]?.cantidad ?? 0;
                      return Card(
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: AppColors.primario.c100,
                            child: const Icon(Icons.inventory_2_outlined),
                          ),
                          title: Text(
                            producto.nombre,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          subtitle: Text(
                            '${producto.marca} · \$${producto.precioVenta.toStringAsFixed(2)} · Disponible: $disponible',
                          ),
                          trailing: cantidad > 0
                              ? Text('× $cantidad')
                              : IconButton.filledTonal(
                                  tooltip: 'Agregar al carrito',
                                  onPressed: () => _agregar(producto),
                                  icon: const Icon(Icons.add),
                                ),
                        ),
                      );
                    },
                  ),
          ),
          _TotalBar(
            total: _total,
            label: 'Continuar al pago',
            enabled: _carrito.isNotEmpty,
            onPressed: () => _steps.animateTo(1),
          ),
        ],
      );

  Widget _pagoTab(VentaViewModel vm) => Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(
                  'Fecha ${DateFormat('dd/MM/yyyy').format(DateTime.now())}',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 4),
                Text('Encargado ${context.read<AuthViewModel>().session?.usuario.nombre ?? 'Personal'}'),
                const SizedBox(height: 8),
                Text('Productos ${_carrito.values.fold<int>(0, (n, linea) => n + linea.cantidad)}'),
                const SizedBox(height: 16),
                const Text('Método de pago'),
                const SizedBox(height: 8),
                _SelectorMetodo(
                  value: _metodoPago,
                  onChanged: (value) => setState(() => _metodoPago = value),
                ),
                const SizedBox(height: 16),
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Se realizará venta a crédito'),
                  value: _credito,
                  onChanged: (value) => setState(() {
                    _credito = value;
                    if (!value) {
                      _clienteId = null;
                      _fechaPagoEsperada = null;
                      _recibirMontoInicial = false;
                      _montoInicialController.clear();
                    }
                  }),
                ),
                if (_credito) ...[
                  const SizedBox(height: 8),
                  DropdownButtonFormField<int>(
                    value: _clienteId,
                    decoration: const InputDecoration(
                      labelText: 'Cliente que solicita la venta *',
                      border: OutlineInputBorder(),
                    ),
                    items: [
                      for (final cliente in vm.clientes)
                        DropdownMenuItem(
                          value: cliente.id,
                          child: Text(
                            cliente.nombre,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                    ],
                    onChanged: (value) => setState(() => _clienteId = value),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: _elegirFecha,
                    icon: const Icon(Icons.calendar_month_outlined),
                    label: Text(_fechaPagoEsperada == null
                        ? 'Fecha estimada de pago *'
                        : 'Pagar antes del ${DateFormat('dd/MM/yyyy').format(_fechaPagoEsperada!)}'),
                  ),
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Se recibe un monto inicial'),
                    value: _recibirMontoInicial,
                    onChanged: (value) => setState(() {
                      _recibirMontoInicial = value ?? false;
                      if (!_recibirMontoInicial) _montoInicialController.clear();
                    }),
                  ),
                  if (_recibirMontoInicial)
                    TextField(
                      controller: _montoInicialController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(
                        labelText: 'Monto inicial',
                        prefixText: '\$ ',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  const SizedBox(height: 8),
                  Text(
                    'Campos obligatorios marcados con *',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.error,
                        ),
                  ),
                ],
              ],
            ),
          ),
          _TotalBar(
            total: _total,
            label: vm.isLoading ? 'Registrando…' : 'Confirmar venta',
            enabled: _carrito.isNotEmpty && !vm.isLoading,
            onPressed: _confirmarVenta,
          ),
        ],
      );
}

class _LineaCarrito {
  const _LineaCarrito(this.producto, this.cantidad);

  final Producto producto;
  final int cantidad;
}

class _HistorialVentasTab extends StatelessWidget {
  const _HistorialVentasTab();

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<VentaViewModel>();
    if (vm.isFetching && vm.ventas.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (vm.ventas.isEmpty) {
      return const Center(child: Text('Todavía no hay ventas registradas'));
    }
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: vm.ventas.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final venta = vm.ventas[index];
        return Card(
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () => _mostrarDetalle(context, venta),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Venta ${venta.id.toString().padLeft(5, '0')}',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ),
                      _EstadoVentaChip(venta: venta),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(DateFormat('dd/MM/yyyy · HH:mm').format(venta.fechaVenta)),
                  if (venta.cliente != null) Text('Cliente: ${venta.cliente}'),
                  const SizedBox(height: 8),
                  for (final linea in venta.detalles.take(3))
                    Text('${linea.cantidad} × ${linea.productoNombre} · \$${linea.subtotal.toStringAsFixed(2)}'),
                  if (venta.detalles.length > 3)
                    Text('+ ${venta.detalles.length - 3} productos más'),
                  const Divider(height: 18),
                  Row(
                    children: [
                      Expanded(child: Text('Total: \$${venta.total.toStringAsFixed(2)}')),
                      Text(
                        'Saldo: \$${venta.saldoPendiente.toStringAsFixed(2)}',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: venta.saldoPendiente > 0
                              ? Theme.of(context).colorScheme.error
                              : AppColors.primario.c500,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _mostrarDetalle(BuildContext context, Venta venta) async {
    final debeActualizar = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Venta ${venta.id.toString().padLeft(5, '0')}'),
        content: SizedBox(
          width: 360,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(DateFormat('dd/MM/yyyy · HH:mm').format(venta.fechaVenta)),
                Text('Encargado: ${venta.responsable}'),
                if (venta.cliente != null) Text('Cliente: ${venta.cliente}'),
                const Divider(height: 24),
                for (final linea in venta.detalles)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: Text('${linea.cantidad} × ${linea.productoNombre}')),
                        Text('\$${linea.subtotal.toStringAsFixed(2)}'),
                      ],
                    ),
                  ),
                const Divider(height: 16),
                Text('Total: \$${venta.total.toStringAsFixed(2)}'),
                Text('Pagado: \$${venta.pagado.toStringAsFixed(2)}'),
                Text('Saldo pendiente: \$${venta.saldoPendiente.toStringAsFixed(2)}'),
                if (venta.estaAnulada) ...[
                  const SizedBox(height: 8),
                  Text(
                    'Venta anulada${venta.fechaAnulacion == null ? '' : ' el ${DateFormat('dd/MM/yyyy · HH:mm').format(venta.fechaAnulacion!)}'}',
                    style: TextStyle(
                      color: Theme.of(dialogContext).colorScheme.error,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (venta.motivoAnulacion?.isNotEmpty == true)
                    Text('Motivo: ${venta.motivoAnulacion}'),
                ],
                if (venta.credito && venta.fechaPagoEsperada != null)
                  Text('Fecha estimada de pago: ${DateFormat('dd/MM/yyyy').format(venta.fechaPagoEsperada!)}'),
                const SizedBox(height: 12),
                Text('Historial de abonos', style: Theme.of(dialogContext).textTheme.titleSmall),
                if (venta.pagos.isEmpty)
                  const Text('Sin abonos registrados')
                else
                  for (final pago in venta.pagos)
                    Text('${DateFormat('dd/MM/yyyy').format(pago.fechaPago)} · ${_metodoNombre(pago.metodo)} · \$${pago.monto.toStringAsFixed(2)}'),
              ],
            ),
          ),
        ),
        actions: [
          if (!venta.estaAnulada && venta.credito && venta.saldoPendiente > 0)
            FilledButton.tonal(
              onPressed: () async {
                Navigator.pop(dialogContext, true);
                await _mostrarAbono(context, venta);
              },
              child: const Text('Registrar abono'),
            ),
          if (!venta.estaAnulada)
            TextButton.icon(
              onPressed: () async {
                Navigator.pop(dialogContext, true);
                await _mostrarAnulacion(context, venta);
              },
              icon: const Icon(Icons.cancel_outlined),
              label: const Text('Anular venta'),
            ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );
    if (debeActualizar == true && context.mounted) {
      await context.read<VentaViewModel>().cargar();
    }
  }

  Future<void> _mostrarAnulacion(BuildContext context, Venta venta) async {
    final motivoController = TextEditingController();
    final motivo = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Anular venta'),
        content: SizedBox(
          width: 340,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'La venta ${venta.id.toString().padLeft(5, '0')} se conservará en el historial y se repondrán sus existencias.',
              ),
              const SizedBox(height: 14),
              TextField(
                controller: motivoController,
                maxLength: 300,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Motivo de anulación *',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Volver'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(dialogContext).colorScheme.error,
            ),
            onPressed: () {
              final value = motivoController.text.trim();
              if (value.isEmpty) {
                AppToast.show(
                  dialogContext,
                  variant: ToastType.warning,
                  title: 'Escribe el motivo de anulación',
                );
                return;
              }
              Navigator.pop(dialogContext, value);
            },
            child: const Text('Confirmar anulación'),
          ),
        ],
      ),
    );
    motivoController.dispose();
    if (motivo == null || !context.mounted) return;

    final vm = context.read<VentaViewModel>();
    final actualizada = await vm.anular(ventaId: venta.id, motivo: motivo);
    if (!context.mounted) return;
    if (actualizada == null) {
      AppToast.show(
        context,
        variant: ToastType.error,
        title: vm.errorMessage ?? 'No fue posible anular la venta',
      );
      return;
    }
    AppToast.show(
      context,
      variant: ToastType.success,
      title: 'Venta anulada y existencias repuestas',
    );
  }

  Future<void> _mostrarAbono(BuildContext context, Venta venta) async {
    final montoController = TextEditingController();
    var liquidar = false;
    var metodo = MetodoPago.M_EFECTIVO;
    final registrado = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) => AlertDialog(
          title: const Text('Registrar abono a venta'),
          content: SizedBox(
            width: 340,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Folio de venta ${venta.id.toString().padLeft(5, '0')}'),
                if (venta.cliente != null) Text('Cliente responsable ${venta.cliente}'),
                Text('Saldo pendiente \$${venta.saldoPendiente.toStringAsFixed(2)}'),
                const SizedBox(height: 16),
                TextField(
                  controller: montoController,
                  enabled: !liquidar,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(
                    labelText: 'Monto a abonar *',
                    prefixText: '\$ ',
                    border: OutlineInputBorder(),
                  ),
                ),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Liquidar deuda'),
                  value: liquidar,
                  onChanged: (value) => setDialogState(() => liquidar = value ?? false),
                ),
                const Text('Método de pago'),
                const SizedBox(height: 6),
                _SelectorMetodo(
                  value: metodo,
                  onChanged: (value) => setDialogState(() => metodo = value),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () async {
                final monto = liquidar
                    ? venta.saldoPendiente
                    : double.tryParse(montoController.text.trim());
                if (monto == null || monto <= 0 || monto > venta.saldoPendiente) {
                  AppToast.show(
                    dialogContext,
                    variant: ToastType.warning,
                    title: 'Ingresa un monto válido para el saldo pendiente',
                  );
                  return;
                }
                final vm = dialogContext.read<VentaViewModel>();
                final actualizada = await vm.registrarAbono(
                  ventaId: venta.id,
                  monto: monto,
                  metodoPago: metodo,
                  liquidar: liquidar,
                );
                if (!dialogContext.mounted) return;
                if (actualizada == null) {
                  AppToast.show(
                    dialogContext,
                    variant: ToastType.error,
                    title: vm.errorMessage ?? 'No fue posible registrar el abono',
                  );
                  return;
                }
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Guardar'),
            ),
          ],
        ),
      ),
    );
    montoController.dispose();
    if (registrado == true && context.mounted) {
      await context.read<VentaViewModel>().cargar();
    }
  }
}

class _EstadoVentaChip extends StatelessWidget {
  const _EstadoVentaChip({required this.venta});

  final Venta venta;

  @override
  Widget build(BuildContext context) {
    if (venta.estaAnulada) {
      final color = Theme.of(context).colorScheme.error;
      return Chip(
        visualDensity: VisualDensity.compact,
        label: const Text('Anulada'),
        avatar: Icon(Icons.cancel_outlined, size: 16, color: color),
        side: BorderSide(color: color.withValues(alpha: .25)),
        backgroundColor: color.withValues(alpha: .08),
      );
    }
    final estado = venta.estadoPago;
    final label = switch (estado) {
      EstadoPagoVenta.pendiente => 'Pendiente',
      EstadoPagoVenta.parcial => 'Parcial',
      EstadoPagoVenta.pagada => 'Pagada',
    };
    final liquidada = estado == EstadoPagoVenta.pagada;
    final color = liquidada ? AppColors.primario.c400 : Colors.orange.shade800;
    return Chip(
      visualDensity: VisualDensity.compact,
      label: Text(label),
      avatar: Icon(
        liquidada ? Icons.check_circle_outline : Icons.schedule,
        size: 16,
        color: color,
      ),
      side: BorderSide(color: color.withValues(alpha: .25)),
      backgroundColor: color.withValues(alpha: .08),
    );
  }
}

class _TotalBar extends StatelessWidget {
  const _TotalBar({
    required this.total,
    required this.label,
    required this.enabled,
    required this.onPressed,
  });

  final double total;
  final String label;
  final bool enabled;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => SafeArea(
        top: false,
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
          decoration: const BoxDecoration(
            color: Colors.white,
            border: Border(top: BorderSide(color: AppColors.border)),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('Total'),
                    Text(
                      '\$${total.toStringAsFixed(2)} MXN',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              ),
              FilledButton(
                onPressed: enabled ? onPressed : null,
                child: Text(label),
              ),
            ],
          ),
        ),
      );
}

class _CantidadControl extends StatelessWidget {
  const _CantidadControl({
    required this.cantidad,
    required this.onMenos,
    required this.onMas,
  });

  final int cantidad;
  final VoidCallback onMenos;
  final VoidCallback onMas;

  @override
  Widget build(BuildContext context) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            visualDensity: VisualDensity.compact,
            tooltip: 'Quitar una unidad',
            onPressed: onMenos,
            icon: const Icon(Icons.remove_circle_outline),
          ),
          Text('$cantidad'),
          IconButton(
            visualDensity: VisualDensity.compact,
            tooltip: 'Agregar una unidad',
            onPressed: onMas,
            icon: const Icon(Icons.add_circle_outline),
          ),
        ],
      );
}

class _SelectorMetodo extends StatelessWidget {
  const _SelectorMetodo({required this.value, required this.onChanged});

  final MetodoPago value;
  final ValueChanged<MetodoPago> onChanged;

  @override
  Widget build(BuildContext context) => Wrap(
        spacing: 8,
        runSpacing: 4,
        children: [
          for (final metodo in MetodoPago.values)
            ChoiceChip(
              label: Text(_metodoNombre(metodo)),
              selected: value == metodo,
              onSelected: (_) => onChanged(metodo),
            ),
        ],
      );
}

String _metodoNombre(MetodoPago metodo) => switch (metodo) {
      MetodoPago.M_EFECTIVO => 'Efectivo',
      MetodoPago.M_TARJETA => 'Tarjeta',
      MetodoPago.M_TRANSFERENCIA => 'Transferencia',
    };
