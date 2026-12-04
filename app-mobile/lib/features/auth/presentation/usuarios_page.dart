import 'package:ecommerce_app/core/ui/app_toast.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../data/usuario_interno_data_source.dart';
import 'usuarios_view_model.dart';

class UsuariosPage extends StatelessWidget {
  const UsuariosPage({super.key});
  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
        create: (_) => UsuariosViewModel(source: UsuarioInternoDataSource(api: context.read()))..cargar(),
        child: const _UsuariosView(),
      );
}

class _UsuariosView extends StatefulWidget {
  const _UsuariosView();
  @override
  State<_UsuariosView> createState() => _UsuariosViewState();
}

class _UsuariosViewState extends State<_UsuariosView> {
  final _search = TextEditingController();
  @override
  void dispose() { _search.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<UsuariosViewModel>();
    return Column(children: [
      Padding(padding: const EdgeInsets.all(12), child: Row(children: [
        Expanded(child: TextField(controller: _search, decoration: const InputDecoration(labelText: 'Buscar usuario', prefixIcon: Icon(Icons.search)), onSubmitted: (v) => vm.cargar(query: v))),
        IconButton(onPressed: () => vm.cargar(query: _search.text), icon: const Icon(Icons.refresh)),
        FilledButton.icon(onPressed: vm.loading ? null : () => _crear(context), icon: const Icon(Icons.person_add), label: const Text('Crear')),
      ])),
      if (vm.loading) const LinearProgressIndicator(),
      if (vm.error != null) Padding(padding: const EdgeInsets.all(12), child: Text(vm.error!, style: TextStyle(color: Theme.of(context).colorScheme.error))),
      Expanded(child: vm.usuarios.isEmpty ? const Center(child: Text('No hay usuarios internos')) : ListView.builder(itemCount: vm.usuarios.length, itemBuilder: (context, i) {
        final u = vm.usuarios[i];
        return Card(margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4), child: ListTile(
          leading: CircleAvatar(child: Text(u.nombre.isEmpty ? '?' : u.nombre[0].toUpperCase())),
          title: Text('${u.nombre} ${u.apellidos}'), subtitle: Text('${u.correo}\n${u.telefono} · ${u.rol} · ${u.activo ? 'Activo' : 'Inactivo'}'), isThreeLine: true,
          trailing: PopupMenuButton<String>(onSelected: (v) async {
            final ok = v == 'estado' ? await vm.cambiarEstado(u.id, !u.activo) : await vm.cambiarRol(u.id, u.rol == 'EMPLEADO' ? 'ADMINISTRADOR' : 'EMPLEADO');
            if (!ok && context.mounted) AppToast.show(context, variant: ToastType.error, title: 'No fue posible actualizar el usuario', message: vm.error);
          }, itemBuilder: (_) => [PopupMenuItem(value: 'estado', child: Text(u.activo ? 'Desactivar' : 'Activar')), const PopupMenuItem(value: 'rol', child: Text('Cambiar rol'))]),
        ));
      })),
    ]);
  }

  Future<void> _crear(BuildContext context) async {
    final vm = context.read<UsuariosViewModel>();
    final body = await showDialog<Map<String, Object?>>(
      context: context,
      builder: (_) => const _CrearUsuarioDialog(),
    );
    if (body == null || !context.mounted) return;
    final ok = await vm.crear(body);
    if (!ok && context.mounted) AppToast.show(context, variant: ToastType.error, title: 'No fue posible crear el usuario', message: vm.error);
  }
}

class _CrearUsuarioDialog extends StatefulWidget {
  const _CrearUsuarioDialog();

  @override
  State<_CrearUsuarioDialog> createState() => _CrearUsuarioDialogState();
}

class _CrearUsuarioDialogState extends State<_CrearUsuarioDialog> {
  final _form = GlobalKey<FormState>();
  final _nombre = TextEditingController();
  final _apellidos = TextEditingController();
  final _correo = TextEditingController();
  final _telefono = TextEditingController();
  final _password = TextEditingController();
  String _rol = 'EMPLEADO';

  @override
  void dispose() {
    _nombre.dispose();
    _apellidos.dispose();
    _correo.dispose();
    _telefono.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: const Text('Crear usuario interno'),
        content: SizedBox(
          width: 400,
          child: Form(
            key: _form,
            child: SingleChildScrollView(
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                _campo(_nombre, 'Nombre'),
                _campo(_apellidos, 'Apellidos'),
                _campo(_correo, 'Correo'),
                _campo(_telefono, 'Teléfono'),
                _campo(_password, 'Contraseña (mínimo 8)', secreto: true),
                DropdownButtonFormField<String>(
                  initialValue: _rol,
                  decoration: const InputDecoration(labelText: 'Rol'),
                  items: const [
                    DropdownMenuItem(value: 'EMPLEADO', child: Text('Empleado')),
                    DropdownMenuItem(value: 'ADMINISTRADOR', child: Text('Administrador')),
                  ],
                  onChanged: (value) => setState(() => _rol = value ?? _rol),
                ),
              ]),
            ),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
          FilledButton(
            onPressed: () {
              if (!_form.currentState!.validate()) return;
              Navigator.pop(context, <String, Object?>{
                'nombre': _nombre.text.trim(),
                'apellidos': _apellidos.text.trim(),
                'correo': _correo.text.trim(),
                'telefono': _telefono.text.trim(),
                'contrasena': _password.text,
                'rol': _rol,
              });
            },
            child: const Text('Crear'),
          ),
        ],
      );

  Widget _campo(TextEditingController controller, String label, {bool secreto = false}) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: TextFormField(
          controller: controller,
          obscureText: secreto,
          decoration: InputDecoration(labelText: label),
          validator: (value) => value == null || value.trim().isEmpty
              ? 'Campo obligatorio'
              : secreto && value.length < 8
                  ? 'Usa al menos 8 caracteres'
                  : null,
        ),
      );
}
