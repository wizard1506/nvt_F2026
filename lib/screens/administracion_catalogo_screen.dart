import 'package:flutter/material.dart';

import '../services/sesion.dart';
import '../theme/app_colors.dart';
import '../utils/upper_case_formatter.dart';

class CatalogoItem {
  const CatalogoItem({required this.id, required this.nombre});

  final int id;
  final String nombre;
}

typedef CatalogoFetcher = Future<List<CatalogoItem>> Function();
typedef CatalogoGuardar = Future<void> Function(int? id, String nombre);
typedef CatalogoEliminar = Future<void> Function(int id);
typedef CatalogoEnUso = Future<bool> Function(int id);

class AdministracionCatalogoScreen extends StatefulWidget {
  const AdministracionCatalogoScreen({
    super.key,
    required this.titulo,
    required this.campoLabel,
    required this.articulo,
    required this.textoVacio,
    required this.fetchItems,
    required this.guardar,
    required this.eliminar,
    required this.enUso,
  });

  final String titulo;
  final String campoLabel;
  final String articulo;
  final String textoVacio;
  final CatalogoFetcher fetchItems;
  final CatalogoGuardar guardar;
  final CatalogoEliminar eliminar;
  final CatalogoEnUso enUso;

  @override
  State<AdministracionCatalogoScreen> createState() =>
      _AdministracionCatalogoScreenState();
}

class _AdministracionCatalogoScreenState
    extends State<AdministracionCatalogoScreen> {
  final _searchController = TextEditingController();
  List<CatalogoItem> _items = [];
  bool _cargando = true;
  bool _guardando = false;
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
      final items = await widget.fetchItems();
      if (!mounted) return;
      setState(() {
        _items = items;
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

  List<CatalogoItem> get _filtrados {
    final termino = _searchController.text.trim().toLowerCase();
    if (termino.isEmpty) return _items;
    return _items
        .where((item) => item.nombre.toLowerCase().contains(termino))
        .toList();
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
        title: Text(
          widget.titulo,
          style: const TextStyle(
            color: AppColors.darkBlue,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      floatingActionButton: _guardando
          ? null
          : FloatingActionButton(
              backgroundColor: AppColors.primaryBlue,
              tooltip: 'Nuevo ${widget.campoLabel.toLowerCase()}',
              onPressed: () => _mostrarFormulario(),
              child: const Icon(Icons.add),
            ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              controller: _searchController,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: 'Buscar ${widget.campoLabel.toLowerCase()}',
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
              'Error al cargar:\n$_error',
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
    final items = _filtrados;
    if (items.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.search_off, size: 44, color: Colors.grey.shade400),
            const SizedBox(height: 12),
            Text(
              _searchController.text.trim().isEmpty
                  ? widget.textoVacio
                  : 'Sin resultados para la búsqueda',
              style: TextStyle(color: Colors.grey.shade600),
            ),
          ],
        ),
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      itemCount: items.length,
      separatorBuilder: (_, _) => const Divider(height: 1),
      itemBuilder: (context, index) {
        final item = items[index];
        return ListTile(
          contentPadding: const EdgeInsets.symmetric(vertical: 4),
          leading: CircleAvatar(
            backgroundColor: AppColors.lightBlue.withValues(alpha: 0.25),
            child: Text(
              '${item.id}',
              style: const TextStyle(
                color: AppColors.darkBlue,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          title: Text(
            item.nombre,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                onPressed: _guardando
                    ? null
                    : () => _mostrarFormulario(item: item),
                icon: const Icon(
                  Icons.edit_outlined,
                  color: AppColors.darkGreen,
                ),
                tooltip: 'Editar',
              ),
              IconButton(
                onPressed: _guardando ? null : () => _eliminar(item),
                icon: Icon(Icons.delete_outline, color: Colors.red.shade700),
                tooltip: 'Eliminar',
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _mostrarFormulario({CatalogoItem? item}) async {
    final formKey = GlobalKey<FormState>();
    String? nombreCapturado;
    final nombre = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(
            item == null
                ? 'Nuevo ${widget.campoLabel}'
                : 'Editar ${widget.campoLabel}',
          ),
          content: Form(
            key: formKey,
            child: TextFormField(
              initialValue: item?.nombre ?? '',
              autofocus: true,
              textCapitalization: TextCapitalization.characters,
              inputFormatters: const [UpperCaseTextFormatter()],
              decoration: InputDecoration(
                labelText: widget.campoLabel,
                border: const OutlineInputBorder(),
              ),
              validator: (value) {
                if ((value ?? '').trim().isEmpty) {
                  return 'Este campo es obligatorio';
                }
                return null;
              },
              onSaved: (value) => nombreCapturado = value?.trim() ?? '',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () {
                final form = formKey.currentState;
                if (form == null || !form.validate()) return;
                form.save();
                Navigator.of(dialogContext).pop(nombreCapturado);
              },
              child: const Text('Guardar'),
            ),
          ],
        );
      },
    );

    if (nombre == null || nombre.trim().isEmpty) return;

    setState(() => _guardando = true);
    try {
      await widget.guardar(item?.id, nombre.trim());
      if (!mounted) return;
      _mostrarMensaje('${widget.campoLabel} guardado correctamente');
      await _cargar();
    } catch (error) {
      if (!mounted) return;
      _mostrarMensaje('Error al guardar: $error', error: true);
    } finally {
      if (mounted) setState(() => _guardando = false);
    }
  }

  Future<void> _eliminar(CatalogoItem item) async {
    setState(() => _guardando = true);
    try {
      final enUso = await widget.enUso(item.id);
      if (!mounted) return;
      if (enUso) {
        _mostrarMensaje(
          'No se puede eliminar ${widget.articulo} porque está en uso',
          error: true,
        );
        return;
      }
      final confirmado = await showDialog<bool>(
        context: context,
        builder: (dialogContext) {
          return AlertDialog(
            title: const Text('Confirmar eliminación'),
            content: Text(
              '¿Eliminar ${widget.campoLabel.toLowerCase()} "${item.nombre}"?',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(false),
                child: const Text('Cancelar'),
              ),
              FilledButton(
                onPressed: () => Navigator.of(dialogContext).pop(true),
                child: const Text('Eliminar'),
              ),
            ],
          );
        },
      );
      if (confirmado != true) return;
      await widget.eliminar(item.id);
      if (!mounted) return;
      _mostrarMensaje('${widget.campoLabel} eliminado correctamente');
      await _cargar();
    } catch (error) {
      if (!mounted) return;
      _mostrarMensaje('Error al eliminar: $error', error: true);
    } finally {
      if (mounted) setState(() => _guardando = false);
    }
  }
}
