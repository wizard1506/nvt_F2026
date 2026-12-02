import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:printing/printing.dart';

import '../services/cliente_service.dart';
import '../services/form_generator_service.dart';
import '../services/sesion.dart';
import '../theme/app_colors.dart';
import '../utils/upper_case_formatter.dart';

class Formulario1Screen extends StatefulWidget {
  const Formulario1Screen({super.key});

  @override
  State<Formulario1Screen> createState() => _Formulario1ScreenState();
}

class _Formulario1ScreenState extends State<Formulario1Screen> {
  static const _proyectos = <String, String>{
    '100': 'LA ENCONADA II',
    '101': 'LA PASCANA DE COTOCA',
    '200': 'LA PASCANA DE COTOCA II',
    '201': 'LA TIERRA PROMETIDA',
    '204': 'AME TAUNA',
    '205': 'AME TAUNA I',
    '206': 'LA PASCANA DE COTOCA III',
    '207': 'LA PASCANA DE COTOCA IV',
    '208': 'LA PASCANA DE COTOCA V',
    '209': 'LA PASCANA DE COTOCA VI',
    '210': 'LA PASCANA DE COTOCA VII',
    '212': 'LA PASCANA DE COTOCA I',
    '213': 'LA SOLUCION I',
    '214': 'LA SOLUCION II',
    '215': 'LA SOLUCION III',
    '216': 'LA SOLUCION',
    '217': 'LA SOLUCION IV',
    '219': 'LA SOLUCION III (BS)',
    '220': 'LA SOLUCION II (BS)',
  };

  static const _extensiones = <String>[
    '--',
    'SC',
    'LP',
    'CB',
    'PO',
    'CH',
    'TJ',
    'OR',
    'BE',
    'PA',
  ];

  final _formKey = GlobalKey<FormState>();
  final _generator = FormGeneratorService();
  final _nombreClienteController = TextEditingController();
  final _documentoController = TextEditingController();
  final _proyectoController = TextEditingController();
  final _uvController = TextEditingController();
  final _mzController = TextEditingController();
  final _ltController = TextEditingController();
  final _catController = TextEditingController();
  final _reservaController = TextEditingController();
  final _contratoController = TextEditingController();
  final _codigoClienteController = TextEditingController();
  final _asesorController = TextEditingController();
  final _codigoAsesorController = TextEditingController();

  List<Urbanizacion> _urbanizaciones = [];
  int? _urbanizacionId;
  String? _extension = '--';
  String? _plazoContado;
  String? _proyectoError;
  String? _errorUrbanizaciones;
  bool _cargandoUrbanizaciones = true;
  bool _guardando = false;

  @override
  void initState() {
    super.initState();
    _proyectoController.addListener(_onProyectoChanged);
    final rol = Sesion.instance.rol;
    if (rol != 1 && rol != 5 && rol != 6) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('No tienes permiso para acceder a esta sección'),
            backgroundColor: Colors.orange,
          ),
        );
        Navigator.of(context).pop();
      });
      return;
    }
    _cargarUrbanizaciones();
  }

  @override
  void dispose() {
    _proyectoController.removeListener(_onProyectoChanged);
    _nombreClienteController.dispose();
    _documentoController.dispose();
    _proyectoController.dispose();
    _uvController.dispose();
    _mzController.dispose();
    _ltController.dispose();
    _catController.dispose();
    _reservaController.dispose();
    _contratoController.dispose();
    _codigoClienteController.dispose();
    _asesorController.dispose();
    _codigoAsesorController.dispose();
    super.dispose();
  }

  Future<void> _cargarUrbanizaciones() async {
    setState(() {
      _cargandoUrbanizaciones = true;
      _errorUrbanizaciones = null;
    });
    try {
      final urbanizaciones = await ClienteService.instance
          .fetchUrbanizaciones();
      if (!mounted) return;
      setState(() {
        _urbanizaciones = urbanizaciones;
        _cargandoUrbanizaciones = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _cargandoUrbanizaciones = false;
        _errorUrbanizaciones =
            'No se pudieron cargar las urbanizaciones. Inténtalo de nuevo.';
      });
    }
  }

  void _onProyectoChanged() {
    if (_proyectoError == null || !mounted) return;
    setState(() => _proyectoError = null);
  }

  bool _validarProyecto() {
    final texto = _proyectoController.text.trim();
    final valor = int.tryParse(texto);
    if (valor == null || valor < 1 || valor > 999) {
      setState(
        () => _proyectoError = 'Selecciona o ingresa un proyecto (1–999)',
      );
      return false;
    }
    if (_proyectoError != null) {
      setState(() => _proyectoError = null);
    }
    return true;
  }

  Future<void> _guardar() async {
    if (_guardando) return;
    final formularioOk = _formKey.currentState?.validate() ?? false;
    final proyectoOk = _validarProyecto();
    if (!formularioOk || !proyectoOk || _urbanizacionId == null) return;

    setState(() => _guardando = true);
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(
        child: CircularProgressIndicator(color: AppColors.primaryBlue),
      ),
    );

    try {
      String mayus(String value) => value.trim().toUpperCase();
      final data = <String, String>{
        'urbanizacion': mayus(_nombreUrbanizacionSeleccionada),
        'nombres': mayus(_nombreClienteController.text),
        'documento': mayus(_documentoController.text),
        'extension': mayus(_extension ?? ''),
        'plazo_contado': mayus(_plazoContado ?? ''),
        'proyecto': mayus(_proyectoController.text),
        'uv': mayus(_uvController.text),
        'mz': mayus(_mzController.text),
        'lt': mayus(_ltController.text),
        'cat': mayus(_catController.text),
        'reserva': mayus(_reservaController.text),
        'contrato': mayus(_contratoController.text),
        'codigo_cliente': mayus(_codigoClienteController.text),
        'user_nombres': mayus(_asesorController.text),
        'user_apellidos': '',
        'user_codigo_asesor': mayus(_codigoAsesorController.text),
      };
      final result = await _generator.generateForm1AndSave(data);
      if (!mounted) return;
      Navigator.of(context, rootNavigator: true).pop();
      _mostrarPdfGenerado(result);
    } catch (error) {
      if (!mounted) return;
      Navigator.of(context, rootNavigator: true).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('No se pudo generar el PDF: $error'),
          backgroundColor: Colors.red.shade700,
        ),
      );
    } finally {
      if (mounted) setState(() => _guardando = false);
    }
  }

  String get _nombreUrbanizacionSeleccionada {
    for (final urbanizacion in _urbanizaciones) {
      if (urbanizacion.id == _urbanizacionId) return urbanizacion.nombre;
    }
    return '';
  }

  List<String> get _opcionesProyecto {
    final actual = _proyectoController.text.trim();
    final codigos = _proyectos.keys.toList();
    if (actual.isEmpty || _proyectos.containsKey(actual)) {
      return codigos;
    }
    final opciones = [...codigos, actual];
    opciones.sort(
      (a, b) => (int.tryParse(a) ?? 0).compareTo(int.tryParse(b) ?? 0),
    );
    return opciones;
  }

  String? Function(String?) _requerido(String etiqueta) {
    return (value) => (value ?? '').trim().isEmpty ? 'Ingresa $etiqueta' : null;
  }

  InputDecoration _decoracion(
    String label,
    IconData icon, {
    String? helperText,
  }) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: AppColors.lightBlue),
    );
    return InputDecoration(
      labelText: label,
      helperText: helperText,
      prefixIcon: Icon(icon, color: AppColors.primaryBlue),
      filled: true,
      fillColor: AppColors.white,
      border: border,
      enabledBorder: border,
      focusedBorder: border.copyWith(
        borderSide: const BorderSide(color: AppColors.primaryBlue, width: 1.5),
      ),
    );
  }

  Widget _campo(Widget child, double ancho) {
    return SizedBox(width: ancho, child: child);
  }

  Widget _buildSeccion(
    String titulo,
    IconData icono,
    List<Widget> Function(double ancho) campos,
  ) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: AppColors.lightBlue.withValues(alpha: 0.5)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icono, color: AppColors.primaryBlue),
                const SizedBox(width: 8),
                Text(
                  titulo,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.darkBlue,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            LayoutBuilder(
              builder: (context, constraints) {
                final dosColumnas = constraints.maxWidth >= 640;
                final ancho = dosColumnas
                    ? (constraints.maxWidth - 16) / 2
                    : constraints.maxWidth;
                return Wrap(
                  spacing: 16,
                  runSpacing: 16,
                  children: campos(ancho),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUrbanizacionField(double ancho) {
    if (_cargandoUrbanizaciones) {
      return _campo(
        const LinearProgressIndicator(color: AppColors.primaryBlue),
        ancho,
      );
    }
    if (_errorUrbanizaciones != null) {
      return _campo(
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _errorUrbanizaciones!,
              style: const TextStyle(color: Colors.red),
            ),
            TextButton(
              onPressed: _cargarUrbanizaciones,
              child: const Text('Reintentar'),
            ),
          ],
        ),
        ancho,
      );
    }
    if (_urbanizaciones.isEmpty) {
      return _campo(
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('No hay urbanizaciones disponibles.'),
            TextButton(
              onPressed: _cargarUrbanizaciones,
              child: const Text('Reintentar'),
            ),
          ],
        ),
        ancho,
      );
    }
    return _campo(
      DropdownButtonFormField<int>(
        isExpanded: true,
        initialValue: _urbanizaciones.any((u) => u.id == _urbanizacionId)
            ? _urbanizacionId
            : null,
        decoration: _decoracion('Urbanización', Icons.map_outlined),
        items: [
          for (final urbanizacion in _urbanizaciones)
            DropdownMenuItem(
              value: urbanizacion.id,
              child: Text(
                urbanizacion.nombre.toUpperCase(),
                overflow: TextOverflow.ellipsis,
              ),
            ),
        ],
        validator: (value) =>
            value == null ? 'Selecciona la urbanización' : null,
        onChanged: (value) {
          setState(() => _urbanizacionId = value);
        },
      ),
      ancho,
    );
  }

  Widget _buildProyectoField() {
    return DropdownMenu<String>(
      controller: _proyectoController,
      requestFocusOnTap: true,
      enableFilter: false,
      expandedInsets: EdgeInsets.zero,
      menuHeight: 280,
      keyboardType: TextInputType.number,
      inputFormatters: [
        FilteringTextInputFormatter.digitsOnly,
        LengthLimitingTextInputFormatter(3),
      ],
      label: const Text('Proyecto'),
      leadingIcon: const Icon(
        Icons.home_work_outlined,
        color: AppColors.primaryBlue,
      ),
      errorText: _proyectoError,
      dropdownMenuEntries: [
        for (final opcion in _opcionesProyecto)
          DropdownMenuEntry<String>(
            value: opcion,
            label: opcion,
            labelWidget: _proyectoEntry(opcion),
          ),
      ],
      onSelected: (_) {
        if (_proyectoError != null) {
          setState(() => _proyectoError = null);
        }
      },
    );
  }

  Widget _proyectoEntry(String codigo) {
    final nombre = _proyectos[codigo] ?? '';
    return Row(
      children: [
        Text(codigo, style: const TextStyle(fontWeight: FontWeight.w600)),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            nombre,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 12, color: Theme.of(context).hintColor),
          ),
        ),
      ],
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    String? helperText,
    TextInputType? keyboardType,
    List<TextInputFormatter>? inputFormatters,
    TextCapitalization textCapitalization = TextCapitalization.none,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      inputFormatters: [const UpperCaseTextFormatter(), ...?inputFormatters],
      textCapitalization: textCapitalization,
      decoration: _decoracion(label, icon, helperText: helperText),
      validator: validator,
    );
  }

  Widget _buildExtensionField() {
    return DropdownButtonFormField<String>(
      isExpanded: true,
      initialValue: _extension,
      decoration: _decoracion('Extensión', Icons.badge_outlined),
      items: [
        for (final extension in _extensiones)
          DropdownMenuItem(value: extension, child: Text(extension)),
      ],
      onChanged: (value) {
        setState(() => _extension = value);
      },
    );
  }

  Widget _buildPlazoContadoField() {
    return DropdownButtonFormField<String>(
      isExpanded: true,
      initialValue: _plazoContado,
      decoration: _decoracion('Forma de pago', Icons.payments_outlined),
      items: const [
        DropdownMenuItem(value: 'PLAZO', child: Text('A Plazo')),
        DropdownMenuItem(value: 'CONTADO', child: Text('Contado')),
      ],
      validator: (value) =>
          value == null ? 'Selecciona la forma de pago' : null,
      onChanged: (value) {
        setState(() => _plazoContado = value);
      },
    );
  }

  void _mostrarPdfGenerado(GeneratedForm result) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text(
          'PDF generado',
          style: TextStyle(color: AppColors.darkBlue),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.check_circle_outline, color: AppColors.mediumGreen),
                SizedBox(width: 8),
                Text('Formulario 1 creado correctamente'),
              ],
            ),
            const SizedBox(height: 16),
            const Text(
              'Guardado en:',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 4),
            SelectableText(
              result.path,
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cerrar'),
          ),
          FilledButton.icon(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (previewContext) => Scaffold(
                    appBar: AppBar(
                      title: const Text('Vista previa'),
                      backgroundColor: AppColors.darkBlue,
                      foregroundColor: Colors.white,
                      leading: IconButton(
                        icon: const Icon(Icons.close),
                        tooltip: 'Cerrar',
                        onPressed: () => Navigator.of(previewContext).pop(),
                      ),
                    ),
                    body: PdfPreview(
                      build: (_) => result.bytes,
                      canChangeOrientation: false,
                      canChangePageFormat: true,
                      useActions: true,
                    ),
                  ),
                ),
              );
            },
            icon: const Icon(Icons.preview_outlined),
            label: const Text('Vista previa'),
          ),
        ],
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
          'Viñeta/Formulario1',
          style: TextStyle(
            color: AppColors.darkBlue,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isDesktop = constraints.maxWidth >= 800;
          return SingleChildScrollView(
            padding: EdgeInsets.symmetric(
              horizontal: isDesktop ? 32 : 16,
              vertical: 24,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 900),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildSeccion(
                        'Datos del lote',
                        Icons.location_city_outlined,
                        (ancho) => [
                          _buildUrbanizacionField(ancho),
                          _campo(_buildProyectoField(), ancho),
                          _campo(
                            _buildTextField(
                              controller: _uvController,
                              label: 'U.V.',
                              icon: Icons.grid_3x3,
                              validator: _requerido('la U.V.'),
                            ),
                            ancho,
                          ),
                          _campo(
                            _buildTextField(
                              controller: _mzController,
                              label: 'Manzana (MZ)',
                              icon: Icons.crop_square,
                              validator: _requerido('la manzana (MZ)'),
                            ),
                            ancho,
                          ),
                          _campo(
                            _buildTextField(
                              controller: _ltController,
                              label: 'Lote (LT)',
                              icon: Icons.crop_16_9,
                              validator: _requerido('el lote (LT)'),
                            ),
                            ancho,
                          ),
                          _campo(
                            _buildTextField(
                              controller: _catController,
                              label: 'Categoría (CAT)',
                              icon: Icons.category_outlined,
                              validator: _requerido('la categoría (CAT)'),
                            ),
                            ancho,
                          ),
                          _campo(
                            _buildTextField(
                              controller: _reservaController,
                              label: 'Reserva',
                              icon: Icons.event_available_outlined,
                              keyboardType: TextInputType.number,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                              ],
                            ),
                            ancho,
                          ),
                          _campo(
                            _buildTextField(
                              controller: _contratoController,
                              label: 'Contrato',
                              icon: Icons.description_outlined,
                              keyboardType: TextInputType.number,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                                LengthLimitingTextInputFormatter(10),
                              ],
                            ),
                            ancho,
                          ),
                          _campo(
                            _buildTextField(
                              controller: _codigoClienteController,
                              label: 'Código de cliente',
                              icon: Icons.badge_outlined,
                              keyboardType: TextInputType.number,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                              ],
                            ),
                            ancho,
                          ),
                          _campo(_buildPlazoContadoField(), ancho),
                        ],
                      ),
                      const SizedBox(height: 16),
                      _buildSeccion(
                        'Datos del cliente',
                        Icons.person_outline,
                        (ancho) => [
                          _campo(
                            _buildTextField(
                              controller: _nombreClienteController,
                              label: 'Nombre completo del cliente',
                              icon: Icons.person_outline,
                              textCapitalization: TextCapitalization.words,
                              validator: _requerido('el nombre del cliente'),
                            ),
                            ancho,
                          ),
                          _campo(
                            _buildTextField(
                              controller: _documentoController,
                              label: 'Documento de identidad',
                              icon: Icons.badge_outlined,
                              validator: _requerido(
                                'el documento de identidad',
                              ),
                            ),
                            ancho,
                          ),
                          _campo(_buildExtensionField(), ancho),
                        ],
                      ),
                      const SizedBox(height: 16),
                      _buildSeccion(
                        'Datos opcionales',
                        Icons.assignment_ind_outlined,
                        (ancho) => [
                          _campo(
                            _buildTextField(
                              controller: _asesorController,
                              label: 'Asesor',
                              icon: Icons.person_outline,
                              helperText: 'Opcional',
                              textCapitalization: TextCapitalization.words,
                            ),
                            ancho,
                          ),
                          _campo(
                            _buildTextField(
                              controller: _codigoAsesorController,
                              label: 'Código Asesor',
                              icon: Icons.numbers_outlined,
                              helperText: 'Opcional',
                              keyboardType: TextInputType.number,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                              ],
                            ),
                            ancho,
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      Align(
                        alignment: Alignment.centerRight,
                        child: FilledButton.icon(
                          onPressed: _guardando ? null : _guardar,
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.primaryBlue,
                            foregroundColor: AppColors.white,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 24,
                              vertical: 16,
                            ),
                          ),
                          icon: _guardando
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: AppColors.white,
                                  ),
                                )
                              : const Icon(Icons.picture_as_pdf_outlined),
                          label: Text(
                            _guardando ? 'Generando...' : 'Generar PDF',
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
