import 'package:flutter/material.dart';

import '../services/sesion.dart';
import '../theme/app_colors.dart';
import 'administracion_grupos_screen.dart';
import 'administracion_password_screen.dart';
import 'administracion_roles_screen.dart';
import 'administracion_urbanizacion_screen.dart';

class AdministracionScreen extends StatefulWidget {
  const AdministracionScreen({super.key});

  @override
  State<AdministracionScreen> createState() => _AdministracionScreenState();
}

class _AdministracionScreenState extends State<AdministracionScreen> {
  @override
  void initState() {
    super.initState();
    if (Sesion.instance.rol != 1) {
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
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.white,
        elevation: 0,
        title: const Text(
          'Administración',
          style: TextStyle(
            color: AppColors.darkBlue,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isDesktop = constraints.maxWidth >= 1000;

          return SingleChildScrollView(
            padding: EdgeInsets.symmetric(
              horizontal: isDesktop ? 48 : 24,
              vertical: 32,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 720),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Opciones especiales',
                      style: Theme.of(context).textTheme.headlineMedium
                          ?.copyWith(color: AppColors.darkBlue),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Herramientas disponibles para el administrador',
                      style: Theme.of(context).textTheme.bodyMedium
                          ?.copyWith(color: Colors.grey[600]),
                    ),
                    const SizedBox(height: 32),
                    _buildPasswordCard(context),
                    const SizedBox(height: 16),
                    _buildCard(
                      context,
                      title: 'Roles de usuario',
                      subtitle: 'Modifica el rol asignado a cada usuario',
                      icon: Icons.manage_accounts_outlined,
                      color: AppColors.darkGreen,
                      screen: const AdministracionRolesScreen(),
                    ),
                    const SizedBox(height: 16),
                    _buildCard(
                      context,
                      title: 'Urbanizaciones',
                      subtitle: 'Administra el catálogo de urbanizaciones',
                      icon: Icons.location_city_outlined,
                      color: AppColors.logoBlue,
                      screen: const AdministracionUrbanizacionScreen(),
                    ),
                    const SizedBox(height: 16),
                    _buildCard(
                      context,
                      title: 'Grupos',
                      subtitle: 'Administra el catálogo de grupos',
                      icon: Icons.groups_outlined,
                      color: AppColors.primaryBlue,
                      screen: const AdministracionGruposScreen(),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildPasswordCard(BuildContext context) {
    return _buildCard(
      context,
      title: 'Password',
      subtitle: 'Actualiza la contraseña de un usuario',
      icon: Icons.lock_reset,
      color: AppColors.darkBlue,
      screen: const AdministracionPasswordScreen(),
    );
  }

  Widget _buildCard(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required Widget screen,
  }) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () {
          Navigator.of(context)
              .push(MaterialPageRoute(builder: (context) => screen));
        },
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: color, size: 32),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: AppColors.darkBlue,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: const TextStyle(fontSize: 13, color: Colors.grey),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: Colors.grey),
            ],
          ),
        ),
      ),
    );
  }
}
