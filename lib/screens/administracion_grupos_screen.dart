import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import 'administracion_catalogo_screen.dart';

class AdministracionGruposScreen extends StatelessWidget {
  const AdministracionGruposScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AdministracionCatalogoScreen(
      titulo: 'Grupos',
      campoLabel: 'Grupo',
      articulo: 'el grupo',
      textoVacio: 'No hay grupos registrados',
      fetchItems: () async {
        final grupos = await AuthService.instance.fetchGrupos();
        return [
          for (final grupo in grupos)
            CatalogoItem(id: grupo.id, nombre: grupo.nombre),
        ];
      },
      guardar: (id, nombre) async {
        if (id == null) {
          await AuthService.instance.insertarGrupo(nombre);
          return;
        }
        await AuthService.instance.actualizarGrupo(id, nombre);
      },
      eliminar: AuthService.instance.eliminarGrupo,
      enUso: AuthService.instance.grupoEnUso,
    );
  }
}
