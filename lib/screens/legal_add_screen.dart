import 'package:flutter/material.dart';

import '../services/cliente_service.dart';
import '../services/sesion.dart';
import '../theme/app_colors.dart';
import '../utils/legal_opciones.dart';
import '../utils/upper_case_formatter.dart';

class LegalAddScreen extends StatefulWidget {
  const LegalAddScreen({super.key, this.legalId});

  final int? legalId;

  @override
  State<LegalAddScreen> createState() => _LegalAddScreenState();
}

class _LegalAddScreenState extends State<LegalAddScreen> {
  final _formKey = GlobalKey<FormState>();
  final _contrato = TextEditingController();
  final _cliente = TextEditingController();
  final _telefono1 = TextEditingController();
  final _telefono2 = TextEditingController();
  final _informacion = TextEditingController();

  String? _notaria;
  String? _estadoLlamada = 'INACTIVO';
  bool _editListo = false;

  bool get _esEdicion => widget.legalId != null;

  @override
  void initState() {
    super.initState();
    final rol = Sesion.instance.rol;
    if (rol != 1 && rol != 7) {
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
    if (_esEdicion) {
      _inicializarEdicion();
    }
  }

  @override
  void dispose() {
    _contrato.dispose();
    _cliente.dispose();
    _telefono1.dispose();
    _telefono2.dispose();
    _informacion.dispose();
    super.dispose();
  }

  Future<void> _inicializarEdicion() async {
    try {
      final row = await ClienteService.instance.fetchLegalPorId(
        widget.legalId!,
      );
      if (!mounted) return;
      if (row == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('No se encontró el registro LEGAL a editar.'),
            backgroundColor: Colors.orange,
          ),
        );
        Navigator.of(context).pop();
        return;
      }

      String s(dynamic value) => value == null ? '' : '$value';
      setState(() {
        _contrato.text = s(row['contrato']);
        _cliente.text = s(row['cliente']);
        _telefono1.text = s(row['telefono1']);
        _telefono2.text = s(row['telefono2']);
        _informacion.text = s(row['informacion']);
        _notaria = s(row['notaria']).trim().isEmpty
            ? null
            : s(row['notaria']).trim();
        _estadoLlamada = s(row['estado_llamada']).trim().isEmpty
            ? null
            : s(row['estado_llamada']).trim();
        _editListo = true;
      });
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('No se pudo cargar el registro: $error'),
          backgroundColor: Colors.orange,
        ),
      );
      Navigator.of(context).pop();
    }
  }

  List<String> _opciones(List<String> base, String? actual) {
    final valor = (actual ?? '').trim();
    if (valor.isEmpty || base.contains(valor)) return base;
    return [...base, valor];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.white,
        elevation: 0,
        title: Text(
          _esEdicion ? 'Editar Legal' : 'Nuevo Legal',
          style: const TextStyle(
            color: AppColors.darkBlue,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: Form(
        key: _formKey,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isDesktop = constraints.maxWidth >= 1000;
            final isTablet =
                constraints.maxWidth >= 600 && constraints.maxWidth < 1000;
            final ancho = isDesktop
                ? 360.0
                : (isTablet ? 420.0 : constraints.maxWidth);

            return SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: isDesktop ? 48 : 20,
                vertical: 24,
              ),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1200),
                child: Card(
                  elevation: 2,
                  color: AppColors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Padding(
                    padding: EdgeInsets.all(isDesktop ? 28 : 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Wrap(
                          spacing: 16,
                          runSpacing: 16,
                          children: [
                            SizedBox(
                              width: ancho,
                              child: _buildTextField(
                                controller: _contrato,
                                label: 'Nro de Contrato',
                                icon: Icons.numbers_outlined,
                                validator: _requerido,
                              ),
                            ),
                            SizedBox(
                              width: ancho,
                              child: _buildTextField(
                                controller: _cliente,
                                label: 'Cliente',
                                icon: Icons.person_outline,
                                validator: _requerido,
                              ),
                            ),
                            SizedBox(
                              width: ancho,
                              child: _buildTextField(
                                controller: _telefono1,
                                label: 'Teléfono 1',
                                icon: Icons.phone_outlined,
                                keyboardType: TextInputType.phone,
                                validator: _requerido,
                              ),
                            ),
                            SizedBox(
                              width: ancho,
                              child: _buildTextField(
                                controller: _telefono2,
                                label: 'Teléfono 2 (opcional)',
                                icon: Icons.phone_outlined,
                                keyboardType: TextInputType.phone,
                              ),
                            ),
                            SizedBox(
                              width: ancho,
                              child: _buildDropdown(
                                label: 'Notaría',
                                icon: Icons.account_balance_outlined,
                                value: _notaria,
                                options: _opciones(notarias, _notaria),
                                onChanged: (value) =>
                                    setState(() => _notaria = value),
                              ),
                            ),
                            SizedBox(
                              width: ancho,
                              child: _buildDropdown(
                                label: 'Estado de Llamada',
                                icon: Icons.local_phone_outlined,
                                value: _estadoLlamada,
                                options: _opciones(
                                  estadosLlamada,
                                  _estadoLlamada,
                                ),
                                onChanged: (value) =>
                                    setState(() => _estadoLlamada = value),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _informacion,
                          maxLines: 5,
                          textAlignVertical: TextAlignVertical.top,
                          inputFormatters: const [UpperCaseTextFormatter()],
                          decoration: _fieldDecoration(
                            'Información (opcional)',
                            Icons.notes_outlined,
                          ).copyWith(alignLabelWithHint: true),
                        ),
                        const SizedBox(height: 32),
                        _buildSubmitButton(),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      inputFormatters: const [UpperCaseTextFormatter()],
      decoration: _fieldDecoration(label, icon),
      validator: validator,
    );
  }

  Widget _buildDropdown({
    required String label,
    required IconData icon,
    required String? value,
    required List<String> options,
    required ValueChanged<String?> onChanged,
  }) {
    return DropdownButtonFormField<String>(
      initialValue: value,
      isExpanded: true,
      decoration: _fieldDecoration(label, icon),
      items: [
        for (final option in options)
          DropdownMenuItem<String>(value: option, child: Text(option)),
      ],
      onChanged: onChanged,
      validator: (value) => value == null || value.trim().isEmpty
          ? 'Este campo es obligatorio'
          : null,
    );
  }

  InputDecoration _fieldDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: AppColors.primaryBlue),
    );
  }

  String? _requerido(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Este campo es obligatorio';
    }
    return null;
  }

  Widget _buildSubmitButton() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final maxWidth = constraints.maxWidth > 600 ? 300.0 : double.infinity;
        return Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxWidth),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: (_esEdicion && !_editListo) ? null : _handleSave,
                child: const Text('Guardar'),
              ),
            ),
          ),
        );
      },
    );
  }

  Map<String, dynamic> _buildPayload({required bool incluirUsuario}) {
    String? optional(String value) {
      final trimmed = value.trim();
      return trimmed.isEmpty ? null : trimmed;
    }

    return <String, dynamic>{
      'contrato': _contrato.text.trim(),
      'cliente': _cliente.text.trim(),
      'telefono1': _telefono1.text.trim(),
      'telefono2': optional(_telefono2.text),
      'informacion': optional(_informacion.text),
      'notaria': _notaria,
      'estado_llamada': _estadoLlamada,
      if (incluirUsuario) 'usuario': Sesion.instance.id,
    };
  }

  Future<void> _handleSave() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    if (Sesion.instance.id == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Sesión no iniciada. Inicia sesión e inténtalo de nuevo.',
          ),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(
        child: CircularProgressIndicator(color: AppColors.primaryBlue),
      ),
    );

    try {
      if (_esEdicion) {
        await ClienteService.instance.actualizarLegal(
          widget.legalId!,
          _buildPayload(incluirUsuario: false),
        );
      } else {
        await ClienteService.instance.insertarLegal(
          _buildPayload(incluirUsuario: true),
        );
      }
      if (!mounted) return;
      Navigator.of(context, rootNavigator: true).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _esEdicion
                ? 'Registro LEGAL actualizado correctamente'
                : 'Registro LEGAL registrado correctamente',
          ),
          backgroundColor: AppColors.mediumGreen,
        ),
      );
      Navigator.of(context).pop(true);
    } catch (error) {
      if (!mounted) return;
      Navigator.of(context, rootNavigator: true).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error al guardar el registro: $error'),
          backgroundColor: Colors.red.shade700,
        ),
      );
    }
  }
}
