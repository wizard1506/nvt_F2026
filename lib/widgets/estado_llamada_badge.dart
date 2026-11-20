import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

class EstadoLlamadaBadge extends StatelessWidget {
  const EstadoLlamadaBadge({super.key, required this.estado, this.onTap});

  final String estado;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final texto = estado.trim();
    if (texto.isEmpty) return const SizedBox.shrink();

    final Color color;
    switch (texto.toUpperCase()) {
      case 'ACTIVO':
        color = AppColors.mediumGreen;
      case 'INCORRECTO':
        color = Colors.red;
      case 'APAGADO':
        color = Colors.orange;
      default:
        color = Colors.grey;
    }

    final badge = Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        texto.toUpperCase(),
        style: const TextStyle(
          color: AppColors.white,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );

    if (onTap == null) return badge;
    return Tooltip(
      message: 'Cambiar estado de llamada',
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: badge,
      ),
    );
  }
}
