import 'package:ecommerce_app/core/layout/layout_externo.dart';
import 'package:ecommerce_app/features/auth/presentation/auth_view_model.dart';
import 'package:ecommerce_app/features/inventario/domain/entrada.dart';
import 'package:ecommerce_app/features/inventario/domain/entrada_repository.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

class HistorialEntradasProducto extends StatefulWidget {
  const HistorialEntradasProducto({super.key, required this.productoId});

  final int productoId;

  @override
  State<HistorialEntradasProducto> createState() =>
      _HistorialEntradasProductoState();
}

class _HistorialEntradasProductoState extends State<HistorialEntradasProducto> {
  final _formatoFecha = DateFormat('dd/MM/yyyy · HH:mm');
  EntradaRepository? _repository;
  List<Entrada> _entradas = [];
  DateTime? _desde;
  DateTime? _hasta;
  bool _cargando = true;
  bool _inicializado = false;
  String? _error;

  bool get _esAdmin =>
      context.read<AuthViewModel>().session?.usuario.rol == 'ADMINISTRADOR';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _repository ??= context.read<EntradaRepository>();
    if (!_inicializado) {
      _inicializado = true;
      _cargar();
    }
  }

  Future<void> _cargar() async {
    if (_desde != null && _hasta != null && _desde!.isAfter(_hasta!)) {
      setState(() {
        _cargando = false;
        _error = 'La fecha inicial no puede ser posterior a la final.';
      });
      return;
    }
    if (!_cargando || _error != null) {
      setState(() {
        _cargando = true;
        _error = null;
      });
    }
    try {
      final entradas = await _repository!.historialProducto(
        widget.productoId,
        desde: _desde,
        hasta: _hasta,
      );
      if (mounted) setState(() => _entradas = entradas);
    } catch (error) {
      if (mounted) {
        setState(() => _error = error.toString().replaceFirst('Exception: ', ''));
      }
    } finally {
      if (mounted) setState(() => _cargando = false);
    }
  }

  Future<void> _seleccionarFecha({required bool inicio}) async {
    final hoy = DateUtils.dateOnly(DateTime.now());
    final seleccionada = await showDatePicker(
      context: context,
      initialDate: inicio ? (_desde ?? hoy) : (_hasta ?? hoy),
      firstDate: DateTime(2020),
      lastDate: hoy,
      locale: const Locale('es', 'MX'),
      helpText: inicio ? 'Fecha inicial' : 'Fecha final',
    );
    if (seleccionada == null || !mounted) return;
    setState(() {
      if (inicio) {
        _desde = seleccionada;
      } else {
        _hasta = seleccionada;
      }
    });
    await _cargar();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBarExterno(title: 'Historial de entradas'),
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
                child: Wrap(
                  spacing: 4,
                  children: [
                    TextButton.icon(
                      onPressed: () => _seleccionarFecha(inicio: true),
                      icon: const Icon(Icons.calendar_today),
                      label: Text(_desde == null
                          ? 'Desde'
                          : DateFormat('dd/MM/yy').format(_desde!)),
                    ),
                    TextButton.icon(
                      onPressed: () => _seleccionarFecha(inicio: false),
                      icon: const Icon(Icons.event),
                      label: Text(_hasta == null
                          ? 'Hasta'
                          : DateFormat('dd/MM/yy').format(_hasta!)),
                    ),
                    if (_desde != null || _hasta != null)
                      TextButton(
                        onPressed: () {
                          setState(() {
                            _desde = null;
                            _hasta = null;
                          });
                          _cargar();
                        },
                        child: const Text('Limpiar'),
                      ),
                    IconButton(
                      tooltip: 'Actualizar historial',
                      onPressed: _cargando ? null : _cargar,
                      icon: const Icon(Icons.refresh),
                    ),
                  ],
                ),
              ),
              if (_cargando) const LinearProgressIndicator(),
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Text(
                    _error!,
                    style: TextStyle(color: Theme.of(context).colorScheme.error),
                  ),
                ),
              Expanded(
                child: _cargando && _entradas.isEmpty
                    ? const Center(child: CircularProgressIndicator())
                    : _entradas.isEmpty
                        ? const Center(
                            child: Text(
                              'No se encontraron entradas con los filtros seleccionados.',
                              textAlign: TextAlign.center,
                            ),
                          )
                        : RefreshIndicator(
                            onRefresh: _cargar,
                            child: ListView.builder(
                              padding: const EdgeInsets.all(12),
                              itemCount: _entradas.length,
                              itemBuilder: (context, index) {
                                final entrada = _entradas[index];
                                final detalle = entrada.detalles
                                    .where((item) =>
                                        item.productoId == widget.productoId)
                                    .firstOrNull;
                                if (detalle == null) return const SizedBox.shrink();
                                return Card(
                                  child: ListTile(
                                    isThreeLine: true,
                                    leading: const CircleAvatar(
                                      child: Icon(Icons.inventory_2_outlined),
                                    ),
                                    title: Text(_formatoFecha.format(entrada.fecha)),
                                    subtitle: Text(
                                      'Cantidad: ${detalle.cantidad} · Proveedor: ${entrada.proveedor.isEmpty ? 'Sin proveedor' : entrada.proveedor}\n'
                                      'Registró: ${entrada.usuarioResponsable}'
                                      '${_esAdmin ? '\nCosto unitario: \$${detalle.precioUnitario.toStringAsFixed(2)} · Precio de venta: \$${detalle.precioVenta.toStringAsFixed(2)}' : ''}',
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
              ),
            ],
          ),
        ),
      );
}
