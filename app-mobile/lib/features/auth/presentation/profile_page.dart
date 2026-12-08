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
  Map<String, dynamic>? _perfil;
  bool _cargandoPerfil = true;
  bool _guardandoPerfil = false;

  @override
  void initState() {
    super.initState();
    _cargarPerfil();
  }

  Future<void> _cargarPerfil() async {
    try {
      final response = await context.read<AuthenticatedApiClient>().getJson(
        '/api/v1/auth/perfil',
      );
      final perfil = Map<String, dynamic>.from(response['data'] as Map);
      if (mounted) setState(() => _perfil = perfil);
    } catch (error) {
      if (mounted) {
        AppToast.show(
          context,
          variant: ToastType.error,
          title: 'No se pudo cargar el perfil',
          message: error.toString().replaceFirst('Exception: ', ''),
        );
      }
    } finally {
      if (mounted) setState(() => _cargandoPerfil = false);
    }
  }

  Future<void> _editarPerfil() async {
    final perfil = _perfil;
    if (perfil == null || _guardandoPerfil) return;
    final datos = await showDialog<Map<String, String>>(
      context: context,
      builder: (_) => _EditarPerfilDialog(perfil: perfil),
    );
    if (datos == null || !mounted) return;

    setState(() => _guardandoPerfil = true);
    try {
      final response = await context
          .read<AuthenticatedApiClient>()
          .requestJson('PUT', '/api/v1/auth/perfil', body: datos);
      if (response['success'] != true) {
        throw Exception(response['message'] ?? 'No se pudo actualizar el perfil');
      }
      final actualizado = Map<String, dynamic>.from(response['data'] as Map);
      if (!mounted) return;
      setState(() => _perfil = actualizado);
      context.read<AuthViewModel>().actualizarDatosPerfil(
        nombre: actualizado['nombre'] as String,
        apellidos: actualizado['apellidos'] as String,
        correo: actualizado['correo'] as String,
        telefono: actualizado['telefono'] as String,
      );
      AppToast.show(
        context,
        variant: ToastType.success,
        title: 'Perfil actualizado',
        message: 'Tus datos se guardaron correctamente.',
      );
    } catch (error) {
      if (mounted) {
        AppToast.show(
          context,
          variant: ToastType.error,
          title: 'No se pudo actualizar el perfil',
          message: error.toString().replaceFirst('Exception: ', ''),
        );
      }
    } finally {
      if (mounted) setState(() => _guardandoPerfil = false);
    }
  }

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
    final perfil = _perfil;
    final nombreCompleto = perfil == null
        ? ''
        : '${perfil['nombre']} ${perfil['apellidos']}';
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Mi perfil', style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 20),
          if (_cargandoPerfil)
            const Center(child: CircularProgressIndicator())
          else if (perfil != null) ...[
            ListTile(
              leading: const Icon(Icons.person_outline),
              title: const Text('Nombre'),
              subtitle: Text(nombreCompleto),
            ),
            ListTile(
              leading: const Icon(Icons.email_outlined),
              title: const Text('Correo'),
              subtitle: Text(perfil['correo'] as String),
            ),
            ListTile(
              leading: const Icon(Icons.phone_outlined),
              title: const Text('Teléfono'),
              subtitle: Text(perfil['telefono'] as String),
            ),
            OutlinedButton.icon(
              onPressed: _guardandoPerfil ? null : _editarPerfil,
              icon: const Icon(Icons.edit_outlined),
              label: const Text('Modificar perfil'),
            ),
          ] else
            OutlinedButton.icon(
              onPressed: _cargarPerfil,
              icon: const Icon(Icons.refresh),
              label: const Text('Reintentar'),
            ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: _cambiarContrasena,
            icon: const Icon(Icons.lock_reset),
            label: const Text('Cambiar contraseña'),
          ),
          const SizedBox(height: 8),
          FilledButton(
            onPressed: () => _salir(authViewModel, carritoViewModel),
            child: const Text('Cerrar sesión'),
          ),
        ],
      ),
    );
  }
}

class _EditarPerfilDialog extends StatefulWidget {
  const _EditarPerfilDialog({required this.perfil});

  final Map<String, dynamic> perfil;

  @override
  State<_EditarPerfilDialog> createState() => _EditarPerfilDialogState();
}

class _EditarPerfilDialogState extends State<_EditarPerfilDialog> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _nombre;
  late final TextEditingController _apellidos;
  late final TextEditingController _correo;
  late final TextEditingController _telefono;

  @override
  void initState() {
    super.initState();
    _nombre = TextEditingController(text: widget.perfil['nombre'] as String);
    _apellidos = TextEditingController(text: widget.perfil['apellidos'] as String);
    _correo = TextEditingController(text: widget.perfil['correo'] as String);
    _telefono = TextEditingController(text: widget.perfil['telefono'] as String);
  }

  @override
  void dispose() {
    _nombre.dispose();
    _apellidos.dispose();
    _correo.dispose();
    _telefono.dispose();
    super.dispose();
  }

  String? _requerido(String? value) =>
      value == null || value.trim().isEmpty ? 'Este campo es obligatorio' : null;

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: const Text('Modificar perfil'),
        scrollable: true,
        content: Form(
          key: _form,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _nombre,
                decoration: const InputDecoration(labelText: 'Nombre'),
                maxLength: 50,
                validator: _requerido,
              ),
              TextFormField(
                controller: _apellidos,
                decoration: const InputDecoration(labelText: 'Apellidos'),
                maxLength: 100,
                validator: _requerido,
              ),
              TextFormField(
                controller: _correo,
                decoration: const InputDecoration(labelText: 'Correo electrónico'),
                keyboardType: TextInputType.emailAddress,
                maxLength: 255,
                validator: (value) {
                  final requiredError = _requerido(value);
                  if (requiredError != null) return requiredError;
                  return RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(value!.trim())
                      ? null
                      : 'Ingresa un correo válido';
                },
              ),
              TextFormField(
                controller: _telefono,
                decoration: const InputDecoration(labelText: 'Teléfono'),
                keyboardType: TextInputType.phone,
                maxLength: 15,
                validator: (value) {
                  final requiredError = _requerido(value);
                  if (requiredError != null) return requiredError;
                  return RegExp(r'^\+?[0-9]{10,15}$').hasMatch(value!.trim())
                      ? null
                      : 'Usa entre 10 y 15 dígitos; puedes incluir +';
                },
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () {
              if (!_form.currentState!.validate()) return;
              Navigator.pop(context, {
                'nombre': _nombre.text.trim(),
                'apellidos': _apellidos.text.trim(),
                'correo': _correo.text.trim(),
                'telefono': _telefono.text.trim(),
              });
            },
            child: const Text('Guardar'),
          ),
        ],
      );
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
