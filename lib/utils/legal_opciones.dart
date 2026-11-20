const List<String> notarias = <String>[
  'NOTARIA 8',
  'NOTARIA 38',
  'NOTARIA 134',
];

const List<String> estadosLlamada = <String>[
  'INACTIVO',
  'ACTIVO',
  'INCORRECTO',
  'APAGADO',
];

String siguienteEstadoLlamada(String actual) {
  switch (actual.trim().toUpperCase()) {
    case 'INACTIVO':
      return 'ACTIVO';
    case 'ACTIVO':
      return 'INCORRECTO';
    case 'INCORRECTO':
      return 'APAGADO';
    case 'APAGADO':
      return 'INACTIVO';
    default:
      return 'INACTIVO';
  }
}
