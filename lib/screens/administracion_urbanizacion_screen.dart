import 'package:flutter/material.dart';

import '../services/cliente_service.dart';
import 'administracion_catalogo_screen.dart';

class AdministracionUrbanizacionScreen extends StatelessWidget {
  const AdministracionUrbanizacionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AdministracionCatalogoScreen(
      titulo: 'Urbanizaciones',
      campoLabel: 'Urbanización',
      articulo: 'la urbanización',
      textoVacio: 'No hay urbanizaciones registradas',
      fetchItems: () async {
        final urbanizaciones = await ClienteService.instance
            .fetchUrbanizaciones();
        return [
          for (final urbanizacion in urbanizaciones)
            CatalogoItem(id: urbanizacion.id, nombre: urbanizacion.nombre),
        ];
      },
      guardar: (id, nombre) async {
        if (id == null) {
          await ClienteService.instance.insertarUrbanizacion(nombre);
          return;
        }
        await ClienteService.instance.actualizarUrbanizacion(id, nombre);
      },
      eliminar: ClienteService.instance.eliminarUrbanizacion,
      enUso: ClienteService.instance.urbanizacionEnUso,
    );
  }
}
