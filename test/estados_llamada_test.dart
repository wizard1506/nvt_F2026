import 'package:flutter_test/flutter_test.dart';
import 'package:novitierra_f/utils/legal_opciones.dart';

void main() {
  test('siguienteEstadoLlamada cicla los estados en orden', () {
    expect(siguienteEstadoLlamada('INACTIVO'), 'ACTIVO');
    expect(siguienteEstadoLlamada('ACTIVO'), 'INCORRECTO');
    expect(siguienteEstadoLlamada('INCORRECTO'), 'APAGADO');
    expect(siguienteEstadoLlamada('APAGADO'), 'INACTIVO');
    expect(siguienteEstadoLlamada(''), 'INACTIVO');
    expect(siguienteEstadoLlamada('DESCONOCIDO'), 'INACTIVO');
  });
}
