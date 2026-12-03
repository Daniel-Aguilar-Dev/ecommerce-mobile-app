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
            if (!ok && context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(vm.error ?? 'No fue posible actualizar el usuario')));
          }, itemBuilder: (_) => [PopupMenuItem(value: 'estado', child: Text(u.activo ? 'Desactivar' : 'Activar')), const PopupMenuItem(value: 'rol', child: Text('Cambiar rol'))]),
        ));
      })),
    ]);
  }

  Future<void> _crear(BuildContext context) async {
    final nombre = TextEditingController(), apellidos = TextEditingController(), correo = TextEditingController(), telefono = TextEditingController(), password = TextEditingController();
    var rol = 'EMPLEADO';
    final form = GlobalKey<FormState>();
    final vm = context.read<UsuariosViewModel>();
    final body = await showDialog<Map<String, Object?>>(context: context, builder: (dialog) => StatefulBuilder(builder: (dialog, setState) => AlertDialog(
      title: const Text('Crear usuario interno'),
      content: SizedBox(width: 400, child: Form(key: form, child: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
        for (final row in [(nombre, 'Nombre'), (apellidos, 'Apellidos'), (correo, 'Correo'), (telefono, 'Teléfono'), (password, 'Contraseña (mínimo 8)')]) Padding(padding: const EdgeInsets.only(bottom: 8), child: TextFormField(controller: row.$1, decoration: InputDecoration(labelText: row.$2), obscureText: row.$1 == password, validator: (v) => v == null || v.trim().isEmpty ? 'Campo obligatorio' : null)),
        DropdownButtonFormField<String>(initialValue: rol, decoration: const InputDecoration(labelText: 'Rol'), items: const [DropdownMenuItem(value: 'EMPLEADO', child: Text('Empleado')), DropdownMenuItem(value: 'ADMINISTRADOR', child: Text('Administrador'))], onChanged: (v) => setState(() => rol = v ?? rol)),
      ])))),
      actions: [TextButton(onPressed: () => Navigator.pop(dialog), child: const Text('Cancelar')), FilledButton(onPressed: () { if (form.currentState!.validate()) Navigator.pop(dialog, {'nombre': nombre.text.trim(), 'apellidos': apellidos.text.trim(), 'correo': correo.text.trim(), 'telefono': telefono.text.trim(), 'contrasena': password.text, 'rol': rol}); }, child: const Text('Crear'))],
    )));
    nombre.dispose(); apellidos.dispose(); correo.dispose(); telefono.dispose(); password.dispose();
    if (body == null || !context.mounted) return;
    final ok = await vm.crear(body);
    if (!ok && context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(vm.error ?? 'No fue posible crear el usuario')));
  }
}
