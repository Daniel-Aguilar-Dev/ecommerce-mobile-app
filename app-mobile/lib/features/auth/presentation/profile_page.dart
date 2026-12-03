import 'package:ecommerce_app/features/auth/domain/role_enum.dart';
import 'package:ecommerce_app/features/carrito/presentation/viewmodel/carrito_view_model.dart';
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
    final actual = TextEditingController(), nueva = TextEditingController();
    final form = GlobalKey<FormState>();
    final datos = await showDialog<List<String>>(context: context, builder: (dialog) => AlertDialog(
      title: const Text('Cambiar contraseña'),
      content: Form(key: form, child: Column(mainAxisSize: MainAxisSize.min, children: [
        TextFormField(controller: actual, obscureText: true, decoration: const InputDecoration(labelText: 'Contraseña actual'), validator: (v) => v == null || v.isEmpty ? 'Requerida' : null),
        TextFormField(controller: nueva, obscureText: true, decoration: const InputDecoration(labelText: 'Nueva contraseña'), validator: (v) => v == null || v.length < 8 ? 'Usa al menos 8 caracteres' : null),
      ])),
      actions: [TextButton(onPressed: () => Navigator.pop(dialog), child: const Text('Cancelar')), FilledButton(onPressed: () { if (form.currentState!.validate()) Navigator.pop(dialog, [actual.text, nueva.text]); }, child: const Text('Guardar'))],
    ));
    actual.dispose(); nueva.dispose();
    if (datos == null || !mounted) return;
    try {
      final result = await context.read<AuthenticatedApiClient>().requestJson('PUT', '/api/v1/auth/contrasena', body: {'contrasenaActual': datos[0], 'contrasenaNueva': datos[1]});
      if (!mounted) return;
      if (result['success'] == true) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Contraseña actualizada')));
      } else {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(result['message'] as String? ?? 'No se pudo cambiar la contraseña')));
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))));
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
