import 'package:flutter/material.dart';

import '../services/sesion.dart';
import '../theme/app_colors.dart';
import 'administracion_screen.dart';
import 'agenda_legal_screen.dart';
import 'agenda_screen.dart';
import 'citas_screen.dart';
import 'cosolicitantes_screen.dart';
import 'formulario1_screen.dart';
import 'formularios_screen.dart';
import 'legal_screen.dart';
import 'login_screen.dart';
import 'prospectos_ver_screen.dart';
import 'reportes_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  bool _puedeVerFormularios(int? rol) => rol == 1 || rol == 4;
  bool _puedeVerProspectos(int? rol) => rol == 1 || rol == 4;
  bool _puedeVerCosolicitantes(int? rol) =>
      rol == 1 || rol == 2 || rol == 3 || rol == 4;
  bool _puedeVerCitas(int? rol) => rol == 1 || rol == 5 || rol == 6;
  bool _puedeVerLegal(int? rol) => rol == 1 || rol == 7;
  bool _puedeVerAgenda(int? rol) => rol == 1 || rol == 5 || rol == 6;
  bool _puedeVerFormulario1(int? rol) => rol == 1 || rol == 5 || rol == 6;
  bool _puedeVerAgendaLegal(int? rol) => rol == 1 || rol == 7;
  bool _puedeVerReportes(int? rol) => rol == 1;
  bool _puedeVerAdministracion(int? rol) => rol == 1;

  @override
  Widget build(BuildContext context) {
    final rol = Sesion.instance.rol;
    final mostrarFormularios = _puedeVerFormularios(rol);
    final mostrarProspectos = _puedeVerProspectos(rol);
    final mostrarCosolicitantes = _puedeVerCosolicitantes(rol);
    final mostrarCitas = _puedeVerCitas(rol);
    final mostrarLegal = _puedeVerLegal(rol);
    final mostrarAgenda = _puedeVerAgenda(rol);
    final mostrarFormulario1 = _puedeVerFormulario1(rol);
    final mostrarAgendaLegal = _puedeVerAgendaLegal(rol);
    final mostrarReportes = _puedeVerReportes(rol);
    final mostrarAdministracion = _puedeVerAdministracion(rol);

    final secciones = <_SeccionHome>[
      _SeccionHome('Ventas', [
        if (mostrarFormularios)
          _buildMenuCard(
            context,
            title: 'Formularios',
            subtitle: 'Gestiona los formularios',
            icon: Icons.description_outlined,
            color: AppColors.primaryBlue,
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => const FormulariosScreen(),
                ),
              );
            },
          ),
        if (mostrarProspectos)
          _buildMenuCard(
            context,
            title: 'Prospectos',
            subtitle: 'Administra tus prospectos',
            icon: Icons.people_outline,
            color: AppColors.mediumGreen,
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => const ProspectosVerScreen(),
                ),
              );
            },
          ),
        if (mostrarCosolicitantes)
          _buildMenuCard(
            context,
            title: 'Co-Solicitantes',
            subtitle: 'Gestiona co-solicitantes',
            icon: Icons.group_add_outlined,
            color: AppColors.primaryBlue,
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => const CosolicitantesScreen(),
                ),
              );
            },
          ),
      ]),
      _SeccionHome('Atención al cliente', [
        if (mostrarCitas)
          _buildMenuCard(
            context,
            title: 'Citas',
            subtitle: 'Gestiona tus citas',
            icon: Icons.event_available_outlined,
            color: AppColors.darkGreen,
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (context) => const CitasScreen()),
              );
            },
          ),
        if (mostrarAgenda)
          _buildMenuCard(
            context,
            title: 'Agenda',
            subtitle: 'Calendario de citas',
            icon: Icons.calendar_month_outlined,
            color: AppColors.lightBlue,
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (context) => const AgendaScreen()),
              );
            },
          ),
        if (mostrarFormulario1)
          _buildMenuCard(
            context,
            title: 'Viñeta/Formulario1',
            subtitle: 'Genera solo el Formulario 1',
            icon: Icons.assignment_outlined,
            color: AppColors.primaryBlue,
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => const Formulario1Screen(),
                ),
              );
            },
          ),
      ]),
      _SeccionHome('Legal', [
        if (mostrarLegal)
          _buildMenuCard(
            context,
            title: 'LEGAL',
            subtitle: 'Gestiona los registros legales',
            icon: Icons.gavel_outlined,
            color: AppColors.logoBlue,
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (context) => const LegalScreen()),
              );
            },
          ),
        if (mostrarAgendaLegal)
          _buildMenuCard(
            context,
            title: 'Agenda Legal',
            subtitle: 'Calendario de registros legales',
            icon: Icons.event_note_outlined,
            color: AppColors.logoBlue,
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => const AgendaLegalScreen(),
                ),
              );
            },
          ),
      ]),
      _SeccionHome('Administrativo', [
        if (mostrarAdministracion)
          _buildMenuCard(
            context,
            title: 'Administración',
            subtitle: 'Opciones especiales de la aplicación',
            icon: Icons.admin_panel_settings_outlined,
            color: AppColors.darkBlue,
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => const AdministracionScreen(),
                ),
              );
            },
          ),
        if (mostrarReportes)
          _buildMenuCard(
            context,
            title: 'Reportes',
            subtitle: 'Exporta información a Excel',
            icon: Icons.insert_chart_outlined,
            color: AppColors.mediumGreen,
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (context) => const ReportesScreen()),
              );
            },
          ),
      ]),
    ];
    final seccionesVisibles = secciones
        .where((seccion) => seccion.tarjetas.isNotEmpty)
        .toList();

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.white,
        elevation: 0,
        title: const Text(
          'Novitierra',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: AppColors.darkBlue),
            tooltip: 'Cerrar sesión',
            onPressed: () {
              Sesion.instance.clear();
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(builder: (context) => const LoginScreen()),
              );
            },
          ),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isDesktop = constraints.maxWidth >= 1000;
          final isTablet =
              constraints.maxWidth >= 600 && constraints.maxWidth < 1000;
          final columns = isDesktop ? 3 : (isTablet ? 2 : 1);

          return SingleChildScrollView(
            padding: EdgeInsets.symmetric(
              horizontal: isDesktop ? 48 : 24,
              vertical: 32,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1100),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Menú principal',
                      style: Theme.of(context).textTheme.headlineMedium
                          ?.copyWith(color: AppColors.darkBlue),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Selecciona una opción para continuar',
                      style: Theme.of(context).textTheme.bodyMedium
                          ?.copyWith(color: Colors.grey[600]),
                    ),
                    const SizedBox(height: 24),
                    if (seccionesVisibles.isEmpty)
                      Center(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 60),
                          child: Text(
                            'No tienes permisos para ver ninguna opción',
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(color: Colors.grey[600]),
                          ),
                        ),
                      )
                    else
                      for (var i = 0; i < seccionesVisibles.length; i++) ...[
                        if (i > 0) const SizedBox(height: 24),
                        _buildSeccion(context, seccionesVisibles[i], columns),
                      ],
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildSeccion(
    BuildContext context,
    _SeccionHome seccion,
    int maxColumnas,
  ) {
    final columnas = seccion.tarjetas.length < maxColumnas
        ? seccion.tarjetas.length
        : maxColumnas;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 4,
              height: 18,
              decoration: BoxDecoration(
                color: AppColors.primaryBlue,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              seccion.titulo,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColors.darkBlue,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: seccion.tarjetas.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columnas,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            mainAxisExtent: 96,
          ),
          itemBuilder: (context, index) => seccion.tarjetas[index],
        ),
      ],
    );
  }

  Widget _buildMenuCard(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 2,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: color, size: 24),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppColors.darkBlue,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        height: 1.2,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Icon(Icons.chevron_right, color: Colors.grey, size: 20),
            ],
          ),
        ),
      ),
    );
  }
}

class _SeccionHome {
  const _SeccionHome(this.titulo, this.tarjetas);

  final String titulo;
  final List<Widget> tarjetas;
}
