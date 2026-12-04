import 'package:supabase_flutter/supabase_flutter.dart';

import '../config/supabase_config.dart';

class RankingAsesor {
  const RankingAsesor({
    required this.id,
    required this.nombre,
    required this.grupo,
  });

  final int id;
  final String nombre;
  final String grupo;
}

class RankingProspecto {
  const RankingProspecto({
    required this.usuarioId,
    required this.nombreAsesor,
    required this.grupo,
    required this.total,
  });

  final int usuarioId;
  final String nombreAsesor;
  final String grupo;
  final int total;
}

class RankingProspectoService {
  RankingProspectoService._();

  static final RankingProspectoService instance = RankingProspectoService._();

  static const int _tamanoPagina = 1000;

  SupabaseClient get _client => Supabase.instance.client;

  Future<void> _ensureInitialized() => SupabaseConfig.ensureInitialized();

  Future<List<int>> fetchAniosDisponibles() async {
    await _ensureInitialized();
    final respuesta = await _client
        .from('prospectos')
        .select('created_at')
        .order('created_at', ascending: true)
        .limit(1)
        .maybeSingle();

    final anioActual = DateTime.now().year;
    final crudo = respuesta?['created_at'];
    final fecha = crudo == null ? null : DateTime.tryParse('$crudo')?.toLocal();
    final anioConDatos = fecha?.year ?? anioActual;
    final desde = anioConDatos < 2000
        ? 2000
        : anioConDatos > anioActual
        ? anioActual
        : anioConDatos;

    return [for (var anio = anioActual; anio >= desde; anio--) anio];
  }

  Future<List<RankingProspecto>> fetchRanking({
    required int anio,
    required int mes,
  }) async {
    await _ensureInitialized();
    final asesores = await _fetchAsesoresRol4();
    if (asesores.isEmpty) return const [];
    final conteos = await _contarProspectos(anio, mes);
    return construirRanking(asesores: asesores, conteos: conteos);
  }

  static List<RankingProspecto> construirRanking({
    required List<RankingAsesor> asesores,
    required Map<int, int> conteos,
  }) {
    final items = <RankingProspecto>[
      for (final asesor in asesores)
        if ((conteos[asesor.id] ?? 0) > 0)
          RankingProspecto(
            usuarioId: asesor.id,
            nombreAsesor: asesor.nombre,
            grupo: asesor.grupo,
            total: conteos[asesor.id] ?? 0,
          ),
    ];

    items.sort((a, b) {
      final porTotal = b.total.compareTo(a.total);
      if (porTotal != 0) return porTotal;
      final porNombre = a.nombreAsesor.toLowerCase().compareTo(
        b.nombreAsesor.toLowerCase(),
      );
      if (porNombre != 0) return porNombre;
      return a.usuarioId.compareTo(b.usuarioId);
    });

    return items;
  }

  Future<List<RankingAsesor>> _fetchAsesoresRol4() async {
    final grupos = <int, String>{};
    try {
      final respuestaGrupos = await _client.from('grupos').select('id, nombre');
      for (final fila in respuestaGrupos as List) {
        final grupo = fila as Map<String, dynamic>;
        final id = grupo['id'] as int?;
        if (id != null) {
          grupos[id] = _texto(grupo['nombre']).trim();
        }
      }
    } catch (_) {}

    final respuesta = await _client
        .from('usuario')
        .select('id, nombres, apellidos, grupo')
        .eq('rol', 4)
        .order('nombres');

    return [
      for (final fila in respuesta as List)
        if (fila is Map<String, dynamic>)
          RankingAsesor(
            id: fila['id'] as int,
            nombre: _nombreCompleto(fila['nombres'], fila['apellidos']),
            grupo: grupos[fila['grupo'] as int?] ?? '',
          ),
    ];
  }

  Future<Map<int, int>> _contarProspectos(int anio, int mes) async {
    final desde = DateTime(anio, mes).toUtc().toIso8601String();
    final hasta = DateTime(anio, mes + 1).toUtc().toIso8601String();
    final conteos = <int, int>{};
    var offset = 0;

    while (true) {
      final respuesta = await _client
          .from('prospectos')
          .select('usuario')
          .gte('created_at', desde)
          .lt('created_at', hasta)
          .order('id', ascending: true)
          .range(offset, offset + _tamanoPagina - 1);

      final filas = respuesta as List;
      for (final fila in filas) {
        if (fila is! Map<String, dynamic>) continue;
        final usuarioId = fila['usuario'] as int?;
        if (usuarioId == null) continue;
        conteos[usuarioId] = (conteos[usuarioId] ?? 0) + 1;
      }

      if (filas.length < _tamanoPagina) break;
      offset += _tamanoPagina;
    }

    return conteos;
  }

  String _nombreCompleto(dynamic nombres, dynamic apellidos) {
    return [nombres, apellidos]
        .map(_texto)
        .map((valor) => valor.trim())
        .where((valor) => valor.isNotEmpty)
        .join(' ');
  }

  String _texto(dynamic valor) => valor == null ? '' : '$valor';
}
