import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:novitierra_f/screens/administracion_catalogo_screen.dart';
import 'package:novitierra_f/services/sesion.dart';

void main() {
  testWidgets('Cancelar diálogos del catálogo permite retroceder', (
    WidgetTester tester,
  ) async {
    Sesion.instance.clear();
    Sesion.instance.rol = 1;

    await tester.pumpWidget(
      MaterialApp(
        initialRoute: '/catalogo',
        routes: {
          '/': (_) => const Scaffold(body: Center(child: Text('INICIO'))),
          '/catalogo': (_) => AdministracionCatalogoScreen(
            titulo: 'Urbanizaciones',
            campoLabel: 'Urbanización',
            articulo: 'la urbanización',
            textoVacio: 'No hay urbanizaciones registradas',
            fetchItems: () async => const [
              CatalogoItem(id: 1, nombre: 'PRUEBA'),
            ],
            guardar: (id, nombre) async {},
            eliminar: (id) async {},
            enUso: (id) async => false,
          ),
        },
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    expect(find.text('Nuevo Urbanización'), findsOneWidget);

    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();
    expect(find.text('Nuevo Urbanización'), findsNothing);

    await tester.tap(find.byIcon(Icons.edit_outlined));
    await tester.pumpAndSettle();
    expect(find.text('Editar Urbanización'), findsOneWidget);

    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();
    expect(find.text('Editar Urbanización'), findsNothing);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('INICIO'), findsOneWidget);

    Sesion.instance.clear();
  });
}
