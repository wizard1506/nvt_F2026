import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:novitierra_f/main.dart';
import 'package:novitierra_f/screens/administracion_screen.dart';
import 'package:novitierra_f/screens/home_screen.dart';
import 'package:novitierra_f/screens/reportes_screen.dart';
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

  testWidgets('Reportes muestra los cuatro tipos de reporte', (
    WidgetTester tester,
  ) async {
    Sesion.instance.clear();
    Sesion.instance.rol = 1;
    await tester.pumpWidget(const MaterialApp(home: ReportesScreen()));
    await tester.pump();

    expect(find.text('Reporte Prospectos'), findsOneWidget);
    expect(find.text('Reporte Citas Clientes'), findsOneWidget);
    expect(find.text('Reporte Citas Legal'), findsOneWidget);
    expect(find.text('Ranking Prospectos'), findsOneWidget);

    Sesion.instance.clear();
  });

  testWidgets('Home agrupa las tarjetas en secciones para el rol 1', (
    WidgetTester tester,
  ) async {
    Sesion.instance.clear();
    Sesion.instance.rol = 1;
    await tester.pumpWidget(const MaterialApp(home: HomeScreen()));
    await tester.pump();

    for (final titulo in <String>[
      'Ventas',
      'Atención al cliente',
      'Legal',
      'Administrativo',
    ]) {
      expect(find.text(titulo), findsOneWidget);
    }

    Sesion.instance.clear();
  });

  testWidgets('Home oculta las secciones sin permisos', (
    WidgetTester tester,
  ) async {
    Sesion.instance.clear();
    Sesion.instance.rol = 4;
    await tester.pumpWidget(const MaterialApp(home: HomeScreen()));
    await tester.pump();

    expect(find.text('Ventas'), findsOneWidget);
    expect(find.text('Atención al cliente'), findsNothing);
    expect(find.text('Legal'), findsNothing);
    expect(find.text('Administrativo'), findsNothing);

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

  testWidgets('Co-Solicitantes solo es visible para los roles 1, 2, 3 y 4', (
    WidgetTester tester,
  ) async {
    Sesion.instance.clear();
    for (final rol in <int>[1, 2, 3, 4]) {
      Sesion.instance.rol = rol;
      await tester.pumpWidget(
        MaterialApp(home: HomeScreen(key: ValueKey('cosolicitantes-$rol'))),
      );
      await tester.pump();

      expect(find.text('Co-Solicitantes'), findsOneWidget);
    }

    for (final rol in <int>[5, 6, 7]) {
      Sesion.instance.rol = rol;
      await tester.pumpWidget(
        MaterialApp(home: HomeScreen(key: ValueKey('cosolicitantes-$rol'))),
      );
      await tester.pump();

      expect(find.text('Co-Solicitantes'), findsNothing);
    }

    Sesion.instance.clear();
  });

  testWidgets('Viñeta/Formulario1 solo es visible para los roles 1, 5 y 6', (
    WidgetTester tester,
  ) async {
    Sesion.instance.clear();
    for (final rol in <int>[1, 5, 6]) {
      Sesion.instance.rol = rol;
      await tester.pumpWidget(
        MaterialApp(home: HomeScreen(key: ValueKey('formulario1-$rol'))),
      );
      await tester.pump();

      expect(find.text('Viñeta/Formulario1'), findsOneWidget);
    }

    for (final rol in <int>[2, 3, 4, 7]) {
      Sesion.instance.rol = rol;
      await tester.pumpWidget(
        MaterialApp(home: HomeScreen(key: ValueKey('formulario1-$rol'))),
      );
      await tester.pump();

      expect(find.text('Viñeta/Formulario1'), findsNothing);
    }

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
