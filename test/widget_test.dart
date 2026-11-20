import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:novitierra_f/main.dart';
import 'package:novitierra_f/screens/administracion_screen.dart';
import 'package:novitierra_f/screens/home_screen.dart';
import 'package:novitierra_f/services/sesion.dart';

void main() {
  testWidgets('Login screen renders correctly', (WidgetTester tester) async {
    await tester.pumpWidget(const NovitierraApp());

    expect(find.text('Novitierra'), findsOneWidget);
    expect(find.text('Usuario'), findsOneWidget);
    expect(find.text('Contraseña'), findsOneWidget);
    expect(find.text('Iniciar Sesión'), findsOneWidget);
  });

  testWidgets('Enter en contraseña intenta iniciar sesión', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const NovitierraApp());

    await tester.enterText(find.byType(TextFormField).at(1), 'x');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();

    expect(find.text('Ingresa un usuario'), findsOneWidget);
  });

  testWidgets('Administración solo es visible para el rol 1', (
    WidgetTester tester,
  ) async {
    Sesion.instance.clear();
    Sesion.instance.rol = 4;
    await tester.pumpWidget(const MaterialApp(home: HomeScreen()));

    expect(find.text('Administración'), findsNothing);

    Sesion.instance.rol = 1;
    await tester.pumpWidget(
      const MaterialApp(home: HomeScreen(key: ValueKey('admin'))),
    );
    await tester.pump();

    expect(find.text('Administración'), findsOneWidget);

    Sesion.instance.clear();
  });

  testWidgets('Reportes solo es visible para el rol 1', (
    WidgetTester tester,
  ) async {
    Sesion.instance.clear();
    Sesion.instance.rol = 4;
    await tester.pumpWidget(const MaterialApp(home: HomeScreen()));

    expect(find.text('Reportes'), findsNothing);

    Sesion.instance.rol = 1;
    await tester.pumpWidget(
      const MaterialApp(home: HomeScreen(key: ValueKey('reportes'))),
    );
    await tester.pump();

    expect(find.text('Reportes'), findsOneWidget);

    Sesion.instance.clear();
  });

  testWidgets('LEGAL solo es visible para los roles 1 y 7', (
    WidgetTester tester,
  ) async {
    Sesion.instance.clear();
    Sesion.instance.rol = 4;
    await tester.pumpWidget(const MaterialApp(home: HomeScreen()));

    expect(find.text('LEGAL'), findsNothing);

    Sesion.instance.rol = 7;
    await tester.pumpWidget(
      const MaterialApp(home: HomeScreen(key: ValueKey('legal'))),
    );
    await tester.pump();

    expect(find.text('LEGAL'), findsOneWidget);

    Sesion.instance.clear();
  });

  testWidgets('Agenda Legal solo es visible para los roles 1 y 7', (
    WidgetTester tester,
  ) async {
    Sesion.instance.clear();
    Sesion.instance.rol = 4;
    await tester.pumpWidget(const MaterialApp(home: HomeScreen()));

    expect(find.text('Agenda Legal'), findsNothing);

    Sesion.instance.rol = 7;
    await tester.pumpWidget(
      const MaterialApp(home: HomeScreen(key: ValueKey('agenda-legal'))),
    );
    await tester.pump();

    expect(find.text('Agenda Legal'), findsOneWidget);

    Sesion.instance.clear();
  });

  testWidgets('Controles de administración solo son visibles para el rol 1', (
    WidgetTester tester,
  ) async {
    const titulos = <String>['Roles de usuario', 'Urbanizaciones', 'Grupos'];

    Sesion.instance.clear();
    Sesion.instance.rol = 4;
    await tester.pumpWidget(const MaterialApp(home: HomeScreen()));

    expect(find.text('Administración'), findsNothing);

    Sesion.instance.rol = 1;
    await tester.pumpWidget(
      const MaterialApp(
        home: AdministracionScreen(key: ValueKey('admin-controles')),
      ),
    );
    await tester.pump();
    for (final titulo in titulos) {
      expect(find.text(titulo), findsOneWidget);
    }

    Sesion.instance.clear();
  });
}
