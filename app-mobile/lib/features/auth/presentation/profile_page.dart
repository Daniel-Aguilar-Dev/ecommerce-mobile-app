import 'package:ecommerce_app/features/auth/domain/role_enum.dart';
import 'package:ecommerce_app/features/carrito/presentation/viewmodel/carrito_view_model.dart';
import 'package:ecommerce_app/core/ui/app_toast.dart';
import 'package:ecommerce_app/core/network/authenticated_api_client.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/layout/layout_externo.dart';
import 'auth_view_model.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

//Este es para el perfil del empleado y admin porque tiene un appbar
class _ProfilePageState extends State<ProfilePage>{
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBarExterno(title: "Mi perfil"),
      body: ProfileScreen()
    );
  }
}

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

//Este es para el cliente, es lo mismo pero sin el appbar
class _ProfileScreenState extends State<ProfileScreen>{
  Future<void> _cambiarContrasena() async {
    final datos = await showDialog<List<String>>(
      context: context,
      builder: (_) => const _CambioContrasenaDialog(),
    );
    if (datos == null || !mounted) return;
    try {
      final result = await context.read<AuthenticatedApiClient>().requestJson('PUT', '/api/v1/auth/contrasena', body: {'contrasenaActual': datos[0], 'contrasenaNueva': datos[1]});
      if (!mounted) return;
      if (result['success'] == true) {
        AppToast.show(context, variant: ToastType.success, title: 'Contraseña actualizada');
      } else {
        AppToast.show(context, variant: ToastType.error, title: 'No se pudo cambiar la contraseña', message: result['message'] as String?);
      }
    } catch (e) {
      if (mounted) AppToast.show(context, variant: ToastType.error, title: 'No se pudo cambiar la contraseña', message: e.toString().replaceFirst('Exception: ', ''));
    }
  }
  Future<void> _salir(AuthViewModel authViewModel, CarritoViewModel carritoViewModel) async {
    final role = authViewModel.session?.usuario.rol;
    final isCliente = role == RoleEnum.CLIENTE.name;
    await authViewModel.cerrarSesion();
    await carritoViewModel.limpiarCarrito();
    if(!isCliente) {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final authViewModel = context.watch<AuthViewModel>();
    final carritoViewModel = context.read<CarritoViewModel>();
    return SafeArea(child:
      Padding(
        padding: .all(16),
        child: Column(
          children: [
            const Text("Mi perfil"),
            OutlinedButton.icon(onPressed: _cambiarContrasena, icon: const Icon(Icons.lock_reset), label: const Text('Cambiar contraseña')),
            FilledButton(onPressed: () => _salir(authViewModel, carritoViewModel), child: const Text("cerrar sesión"))
          ],
        )
      )
    );
  }
}

class _CambioContrasenaDialog extends StatefulWidget {
  const _CambioContrasenaDialog();

  @override
  State<_CambioContrasenaDialog> createState() => _CambioContrasenaDialogState();
}

class _CambioContrasenaDialogState extends State<_CambioContrasenaDialog> {
  final _form = GlobalKey<FormState>();
  final _actual = TextEditingController();
  final _nueva = TextEditingController();

  @override
  void dispose() {
    _actual.dispose();
    _nueva.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: const Text('Cambiar contraseña'),
        content: Form(
          key: _form,
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            TextFormField(controller: _actual, obscureText: true, decoration: const InputDecoration(labelText: 'Contraseña actual'), validator: (value) => value == null || value.isEmpty ? 'Requerida' : null),
            TextFormField(controller: _nueva, obscureText: true, decoration: const InputDecoration(labelText: 'Nueva contraseña'), validator: (value) => value == null || value.length < 8 ? 'Usa al menos 8 caracteres' : null),
          ]),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
          FilledButton(onPressed: () { if (_form.currentState!.validate()) Navigator.pop(context, [_actual.text, _nueva.text]); }, child: const Text('Guardar')),
        ],
      );
}
