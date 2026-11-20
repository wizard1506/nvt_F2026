import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import '../services/sesion.dart';
import '../theme/app_colors.dart';

class AdministracionRolesScreen extends StatefulWidget {
  const AdministracionRolesScreen({super.key});

  @override
  State<AdministracionRolesScreen> createState() =>
      _AdministracionRolesScreenState();
}

class _AdministracionRolesScreenState extends State<AdministracionRolesScreen> {
  final _searchController = TextEditingController();
  List<UsuarioAdmin> _usuarios = [];
  List<Rol> _rolesDisponibles = [];
  final Map<int, int> _rolesSeleccionados = {};
  bool _cargando = true;
  int? _guardandoId;
  String? _error;

  @override
  void initState() {
    super.initState();
    if (Sesion.instance.rol != 1) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _mostrarMensaje(
          'No tienes permiso para acceder a esta sección',
          error: true,
        );
        Navigator.of(context).pop();
      });
      return;
    }
    _cargar();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _cargar() async {
    setState(() {
      _cargando = true;
      _error = null;
    });
    try {
      final usuariosFuture = AuthService.instance.fetchUsuariosParaRoles();
      final rolesFuture = AuthService.instance.fetchRoles();
      final usuarios = await usuariosFuture;
      final roles = await rolesFuture;
      if (!mounted) return;
      setState(() {
        _usuarios = usuarios;
        _rolesDisponibles = roles;
        _rolesSeleccionados.clear();
        for (final usuario in usuarios) {
          if (usuario.rol != null) {
            _rolesSeleccionados[usuario.id] = usuario.rol!;
          }
        }
        _cargando = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = '$error';
        _cargando = false;
      });
    }
  }

  String _nombreRol(int? codigo) {
    if (codigo == null) return 'SIN ROL';
    for (final rol in _rolesDisponibles) {
      if (rol.id == codigo) return rol.nombre;
    }
    return 'ROL $codigo';
  }

  List<UsuarioAdmin> get _filtrados {
    final termino = _searchController.text.trim().toLowerCase();
    if (termino.isEmpty) return _usuarios;
    return _usuarios.where((usuario) {
      return usuario.nombreCompleto.toLowerCase().contains(termino) ||
          usuario.usuario.toLowerCase().contains(termino) ||
          '${usuario.codigoAsesor ?? ''}'.contains(termino) ||
          _nombreRol(usuario.rol).toLowerCase().contains(termino);
    }).toList();
  }

  void _mostrarMensaje(String mensaje, {bool error = false}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(mensaje),
          backgroundColor: error ? Colors.red.shade700 : AppColors.mediumGreen,
          duration: const Duration(seconds: 3),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.white,
        elevation: 0,
        title: const Text(
          'Roles de usuario',
          style: TextStyle(
            color: AppColors.darkBlue,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              controller: _searchController,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: 'Buscar por nombre, usuario o código',
                prefixIcon: const Icon(
                  Icons.search,
                  color: AppColors.primaryBlue,
                ),
                suffixIcon: _searchController.text.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.clear, color: Colors.grey),
                        onPressed: () {
                          _searchController.clear();
                          setState(() {});
                        },
                      ),
                filled: true,
                fillColor: AppColors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.lightBlue),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.lightBlue),
                ),
              ),
            ),
          ),
          Expanded(child: _buildContenido()),
        ],
      ),
    );
  }

  Widget _buildContenido() {
    if (_cargando) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.primaryBlue),
      );
    }
    if (_error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Error al cargar usuarios y roles:\n$_error',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.red.shade700),
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: _cargar,
              icon: const Icon(Icons.refresh),
              label: const Text('Reintentar'),
            ),
          ],
        ),
      );
    }
    final usuarios = _filtrados;
    if (usuarios.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.search_off, size: 44, color: Colors.grey.shade400),
            const SizedBox(height: 12),
            Text(
              _searchController.text.trim().isEmpty
                  ? 'No hay usuarios registrados'
                  : 'Sin resultados para la búsqueda',
              style: TextStyle(color: Colors.grey.shade600),
            ),
          ],
        ),
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      itemCount: usuarios.length,
      separatorBuilder: (_, _) => const Divider(height: 1),
      itemBuilder: (context, index) {
        final usuario = usuarios[index];
        return _buildUsuario(usuario);
      },
    );
  }

  Widget _buildUsuario(UsuarioAdmin usuario) {
    final esPropio = usuario.id == Sesion.instance.id;
    final rolSeleccionado = _rolesSeleccionados[usuario.id] ?? usuario.rol;
    final guardando = _guardandoId == usuario.id;
    final items = <DropdownMenuItem<int>>[
      for (final rol in _rolesDisponibles)
        DropdownMenuItem<int>(
          value: rol.id,
          child: Text(rol.nombre, overflow: TextOverflow.ellipsis),
        ),
    ];
    if (rolSeleccionado != null &&
        !items.any((item) => item.value == rolSeleccionado)) {
      items.add(
        DropdownMenuItem<int>(
          value: rolSeleccionado,
          child: Text(
            _nombreRol(rolSeleccionado),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      );
    }

    return Tooltip(
      message: esPropio ? 'No puedes cambiar tu propio rol' : '',
      child: Opacity(
        opacity: esPropio ? 0.65 : 1,
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(vertical: 4),
          title: Text(
            usuario.nombreCompleto.isEmpty
                ? '(Sin nombre)'
                : usuario.nombreCompleto,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          subtitle: Text(
            [
              usuario.usuario.isEmpty ? null : '@${usuario.usuario}',
              usuario.codigoAsesor == null
                  ? null
                  : 'CÓDIGO ${usuario.codigoAsesor}',
              if (esPropio) 'TU USUARIO',
            ].whereType<String>().join(' · '),
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 190,
                child: DropdownButtonFormField<int>(
                  initialValue: rolSeleccionado,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Rol',
                    border: OutlineInputBorder(),
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 8,
                    ),
                  ),
                  items: items,
                  onChanged: esPropio || guardando
                      ? null
                      : (rol) {
                          if (rol == null) return;
                          setState(() => _rolesSeleccionados[usuario.id] = rol);
                        },
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                onPressed: esPropio || guardando
                    ? null
                    : () => _guardar(usuario),
                icon: guardando
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(
                        Icons.save_outlined,
                        color: AppColors.darkGreen,
                      ),
                tooltip: 'Guardar rol',
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _guardar(UsuarioAdmin usuario) async {
    final rol = _rolesSeleccionados[usuario.id] ?? usuario.rol;
    if (rol == null) {
      _mostrarMensaje('El usuario no tiene un rol asignado', error: true);
      return;
    }
    setState(() => _guardandoId = usuario.id);
    try {
      await AuthService.instance.actualizarRolUsuario(usuario.id, rol);
      if (!mounted) return;
      _mostrarMensaje(
        'Rol de ${usuario.nombreCompleto.isEmpty ? usuario.usuario : usuario.nombreCompleto} actualizado a ${_nombreRol(rol)}',
      );
      await _cargar();
    } catch (error) {
      if (!mounted) return;
      _mostrarMensaje('Error al actualizar el rol: $error', error: true);
    } finally {
      if (mounted) setState(() => _guardandoId = null);
    }
  }
}
