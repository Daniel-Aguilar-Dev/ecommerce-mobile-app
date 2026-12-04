import 'package:ecommerce_app/core/layout/status_view.dart';
import 'package:ecommerce_app/core/ui/app_toast.dart';
import 'package:ecommerce_app/features/carrito/domain/carrito.dart';
import 'package:ecommerce_app/features/carrito/presentation/viewmodel/carrito_view_model.dart';
import 'package:ecommerce_app/features/carrito/presentation/widgets/carrito_card.dart';
import 'package:ecommerce_app/features/productos/data/models/stock_linea_response_dto.dart';
import 'package:ecommerce_app/features/pedidos/presentation/viewmodel/pedido_view_model.dart';
import 'package:ecommerce_app/features/auth/presentation/login_view.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

class CarritoPage extends StatefulWidget {
  const CarritoPage({super.key, this.guest = false});

  final bool guest;

  @override
  State<StatefulWidget> createState() => _CarritoPageState();
}

class _CarritoPageState extends State<CarritoPage> {
  Carrito carrito = Carrito.vacio();
  List<StockLineaResponseDto> carritoErrors = [];

  Future<void> _confirmarPedido({
    required CarritoViewModel carritoVm,
    required PedidoViewModel pedidoVm,
    required Carrito carrito,
  }) async {
    if (carritoVm.isLoading || pedidoVm.isLoading) return;
    if (widget.guest) {
      await Navigator.of(context).push<bool>(
        MaterialPageRoute(
          builder: (_) => const LoginView(returnOnSuccess: true),
        ),
      );
      return;
    }

    final totalAnterior = carrito.total;
    final cambiosPrecio = await carritoVm.actualizarCarritoDesdeServidor(
      carrito,
    );
    if (!mounted) return;
    if (cambiosPrecio == null) {
      AppToast.show(
        context,
        variant: ToastType.error,
        title:
            carritoVm.errorMessage ??
            'No se pudieron actualizar los productos.',
      );
      return;
    }

    if (cambiosPrecio.isNotEmpty) {
      final carritoActualizado = carritoVm.obtenerCarrito();
      final confirmarNuevoPrecio = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Cambió el precio de algunos productos'),
          content: Text(
            '${cambiosPrecio.join('\n')}\n\n'
            'Total anterior: \$${totalAnterior.toStringAsFixed(2)} MXN\n'
            'Nuevo total: \$${carritoActualizado.total.toStringAsFixed(2)} MXN\n\n'
            '¿Quieres continuar con el nuevo total?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Revisar carrito'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Aceptar precio'),
            ),
          ],
        ),
      );
      if (!mounted || confirmarNuevoPrecio != true) return;
    }

    final carritoActualizado = carritoVm.obtenerCarrito();
    final erroresStock = await carritoVm.checarStockCarrito(carritoActualizado);
    if (!mounted) return;
    if (erroresStock == null) {
      AppToast.show(
        context,
        variant: ToastType.error,
        title:
            carritoVm.errorMessage ??
            'No se pudo verificar el stock. Intenta de nuevo.',
      );
      return;
    }
    final lineasInsuficientes = erroresStock
        .where((linea) => !linea.suficiente)
        .toList();
    if (lineasInsuficientes.isNotEmpty) {
      setState(() => carritoErrors = lineasInsuficientes);
      AppToast.show(
        context,
        variant: ToastType.error,
        title: carritoVm.errorMessage ?? 'Revisa las cantidades disponibles.',
      );
      return;
    }
    if (carritoErrors.isNotEmpty) setState(() => carritoErrors = []);

    final pedido = await pedidoVm.crear(carritoActualizado);
    if (!mounted) return;
    if (pedido == null) {
      AppToast.show(
        context,
        variant: ToastType.error,
        title: pedidoVm.errorMessage ?? 'No se pudo generar el pedido',
      );
      return;
    }

    carritoVm.vaciarCarrito();
    setState(() => carritoErrors = []);
    AppToast.show(
      context,
      variant: ToastType.success,
      title: 'Pedido ${pedido.textPedido} registrado',
      message: 'Estado: pendiente',
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final vm = context.watch<CarritoViewModel>();
    final pedidoVm = context.watch<PedidoViewModel>();
    carrito = vm.obtenerCarrito();
    final total = carrito.items.fold(
      0.0,
      (sum, item) => sum + (item.producto.precio * item.cantidad),
    );
    return Scaffold(
      body: Padding(
        padding: .all(16),
        child: carrito.estaVacio
            ? StatusView(
                title: "Tu carrito está vacío",
                subtitle: "Empieza a agregar tus productos favoritos.",
                icon: LucideIcons.shoppingCart,
              )
            : Column(
                spacing: 16,
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        children: [
                          for (final i in carrito.items)
                            CarritoCard(
                              item: i,
                              onUpdate: (cantidad) {
                                final list = List<CarritoItem>.from(
                                  carrito.items,
                                );
                                final index = list.indexOf(i);
                                final carritoItem = CarritoItem(
                                  producto: i.producto,
                                  cantidad: cantidad,
                                );
                                list[index] = carritoItem;
                                final copy = Carrito(
                                  items: list,
                                  cantidad: carrito.cantidad,
                                );
                                vm.actualizarCarrito(copy);
                              },
                              deleteFunction: () =>
                                  vm.removerDelCarrito(i.producto),
                              stockResponse: carritoErrors
                                  .where((e) => e.productoId == i.producto.id)
                                  .firstOrNull,
                            ),
                        ],
                      ),
                    ),
                  ),
                  Row(
                    crossAxisAlignment: .center,
                    mainAxisAlignment: .spaceBetween,
                    children: [
                      Column(
                        mainAxisSize: .min,
                        mainAxisAlignment: .center,
                        crossAxisAlignment: .start,
                        children: [
                          Text(
                            "Total",
                            style: theme.textTheme.labelLarge!.copyWith(
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          Text(
                            "\$ ${total.toStringAsFixed(2)} MXN",
                            style: theme.textTheme.titleLarge!.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      FilledButton(
                        onPressed: vm.isLoading || pedidoVm.isLoading
                            ? null
                            : () => _confirmarPedido(
                                carritoVm: vm,
                                pedidoVm: pedidoVm,
                                carrito: carrito,
                              ),
                        style: ButtonStyle(
                          shape: WidgetStatePropertyAll(
                            RoundedRectangleBorder(
                              borderRadius: BorderRadius.all(
                                Radius.circular(8),
                              ),
                            ),
                          ),
                        ),
                        child: vm.isLoading || pedidoVm.isLoading
                            ? const SizedBox.square(
                                dimension: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : Text(
                                widget.guest
                                    ? "Iniciar sesión para confirmar"
                                    : "Confirmar",
                              ),
                      ),
                    ],
                  ),
                ],
              ),
      ),
    );
  }
}
