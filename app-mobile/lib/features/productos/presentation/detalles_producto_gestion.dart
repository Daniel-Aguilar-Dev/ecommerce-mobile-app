import 'package:ecommerce_app/core/layout/layout_externo.dart';
import 'package:ecommerce_app/core/layout/status_view.dart';
import 'package:ecommerce_app/core/ui/app_toast.dart';
import 'package:ecommerce_app/core/theme/colors.dart';
import 'package:ecommerce_app/features/inventario/presentation/widgets/entrada_individual_modal.dart';
import 'package:ecommerce_app/features/inventario/presentation/widgets/perdida_individual_modal.dart';
import 'package:ecommerce_app/features/productos/domain/producto.dart';
import 'package:ecommerce_app/features/productos/domain/producto_repository.dart';
import 'package:ecommerce_app/features/productos/presentation/widgets/detalles_section.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

class DetallesProductoGestion extends StatelessWidget {
  const DetallesProductoGestion({ super.key, required this.productoId });
  final int productoId;
  @override
  Widget build(BuildContext context) {
    return _DetallesView(productoId: productoId);
  }
}

class _DetallesView extends StatefulWidget{
  const _DetallesView({ required this.productoId });
  final int productoId;

  @override
  State<StatefulWidget> createState() => _DetallesViewState();
}

class _DetallesViewState extends State<_DetallesView> {
  Producto? _producto;
  bool _cargando = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _cargarProducto();
  }

  Future<void> _cargarProducto() async {
    setState(() {
      _cargando = true;
      _error = null;
    });
    try {
      final actualizado = await context
          .read<ProductoRepository>()
          .unoPorId(widget.productoId);
      if (mounted) setState(() => _producto = actualizado);
    } catch (error) {
      if (mounted) {
        setState(() => _error = error.toString());
        if (_producto != null) {
          AppToast.show(
            context,
            variant: ToastType.warning,
            title: 'Movimiento registrado',
            message: 'No se pudo actualizar el stock.',
          );
        }
      }
    } finally {
      if (mounted) setState(() => _cargando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBarExterno(title: "Detalles del producto"),
      body: Builder(builder: (context) {
          if (_cargando && _producto == null) {
            return Center(
              child: CircularProgressIndicator(
                strokeWidth: 4,
                color: AppColors.primario.c400,
                semanticsLabel: "Cargando...",
              ),
            );
          }

          if (_error != null && _producto == null) {
            return StatusView.error(message: _error!);
          }

          final prod = _producto;
          if (prod == null) {
            // HU-2.3: si no se encuentra, pantalla de registro no encontrado
            return StatusView.error(message: "Producto no encontrado");
          }

          return SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: DetallesSection(prod: prod),
                ),
                DecoratedBox(
                  decoration: BoxDecoration(
                    border: Border(top: BorderSide(color: AppColors.border, width: 1)),
                  ),
                  child: Padding(
                    padding: .all(16),
                    child: Row(
                      mainAxisSize: .min,
                      spacing: 8,
                      children: [
                        Expanded(child:
                        OutlinedButton(
                          onPressed: () async {
                            final registrada = await showDialog<bool>(
                              context: context,
                              builder: (context) => PerdidaIndividualModal(producto: prod),
                            );
                            if (registrada == true && mounted) await _cargarProducto();
                          },
                          style: ButtonStyle(
                            foregroundColor: WidgetStatePropertyAll(AppColors.primario.c400),
                            backgroundColor: const WidgetStatePropertyAll(Colors.white),
                            textStyle: const WidgetStatePropertyAll(
                              TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                            ),
                            side: WidgetStatePropertyAll(
                              BorderSide(color: AppColors.primario.c400, width: 2),
                            ),
                            shape: WidgetStatePropertyAll(
                              RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                          ),
                          child: Row(mainAxisAlignment: .center, spacing: 4, children: [const Icon(LucideIcons.packageMinus), const Text("Merma")]),
                        )
                        ),
                        Expanded(child:
                        FilledButton(
                          onPressed: () async {
                            final registrada = await showDialog<bool>(
                              context: context,
                              builder: (context) => EntradaIndividualModal(producto: prod),
                            );
                            if (registrada == true && mounted) await _cargarProducto();
                          },
                          style: ButtonStyle(
                            backgroundColor: WidgetStatePropertyAll(AppColors.primario.c400),
                            foregroundColor: WidgetStatePropertyAll(Colors.white),
                            textStyle: WidgetStatePropertyAll(
                              TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                            ),
                            shape: WidgetStatePropertyAll(
                              RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(8))),
                            ),
                          ),
                          child: Row(mainAxisAlignment: .center, spacing: 4, children: [const Icon(LucideIcons.packagePlus), const Text("Entrada")]),
                        )
                        )
                      ]
                    ),
                  )
                )
              ]
            ),
          );
        }),
    );
  }
}
