import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../services/ranking_prospecto_service.dart';
import '../services/sesion.dart';
import '../theme/app_colors.dart';

class RankingProspectosScreen extends StatefulWidget {
  const RankingProspectosScreen({super.key});

  @override
  State<RankingProspectosScreen> createState() =>
      _RankingProspectosScreenState();
}

class _RankingProspectosScreenState extends State<RankingProspectosScreen> {
  static const int _tamanoPagina = 50;
  static const List<String> _meses = <String>[
    'Enero',
    'Febrero',
    'Marzo',
    'Abril',
    'Mayo',
    'Junio',
    'Julio',
    'Agosto',
    'Septiembre',
    'Octubre',
    'Noviembre',
    'Diciembre',
  ];

  final _service = RankingProspectoService.instance;
  final _scrollHorizontal = ScrollController();
  final _scrollVertical = ScrollController();

  late int _mes;
  late int _anio;
  late List<int> _anios;
  List<RankingProspecto> _ranking = const [];
  int _pagina = 0;
  int _solicitud = 0;
  bool _cargando = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    final ahora = DateTime.now();
    _mes = ahora.month;
    _anio = ahora.year;
    _anios = <int>[ahora.year];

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
      return;
    }

    _cargarAnios();
    _cargarRanking();
  }

  @override
  void dispose() {
    _scrollHorizontal.dispose();
    _scrollVertical.dispose();
    super.dispose();
  }

  Future<void> _cargarAnios() async {
    try {
      final anios = await _service.fetchAniosDisponibles();
      if (!mounted) return;
      setState(() => _anios = anios);
    } catch (_) {}
  }

  Future<void> _cargarRanking() async {
    final solicitud = ++_solicitud;
    setState(() {
      _cargando = true;
      _error = null;
      _pagina = 0;
    });

    try {
      final ranking = await _service.fetchRanking(anio: _anio, mes: _mes);
      if (!mounted || solicitud != _solicitud) return;
      setState(() {
        _ranking = ranking;
        _cargando = false;
      });
    } catch (_) {
      if (!mounted || solicitud != _solicitud) return;
      setState(() {
        _cargando = false;
        _error = 'No se pudo cargar el ranking. Inténtalo de nuevo.';
      });
    }
  }

  int get _totalPaginas {
    if (_ranking.isEmpty) return 1;
    return (_ranking.length / _tamanoPagina).ceil();
  }

  List<RankingProspecto> get _itemsPagina {
    final inicio = _pagina * _tamanoPagina;
    if (inicio >= _ranking.length) return const [];
    final fin = math.min(inicio + _tamanoPagina, _ranking.length);
    return _ranking.sublist(inicio, fin);
  }

  void _cambiarPagina(int pagina) {
    if (pagina < 0 || pagina >= _totalPaginas) return;
    setState(() => _pagina = pagina);
    if (_scrollVertical.hasClients) {
      _scrollVertical.jumpTo(0);
    }
  }

  void _cambiarMes(int? mes) {
    if (mes == null || mes == _mes) return;
    setState(() => _mes = mes);
    _cargarRanking();
  }

  void _cambiarAnio(int? anio) {
    if (anio == null || anio == _anio) return;
    setState(() => _anio = anio);
    _cargarRanking();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.offWhite,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        elevation: 0,
        title: const Text(
          'Ranking Prospectos',
          style: TextStyle(
            color: AppColors.darkBlue,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final horizontal = constraints.maxWidth >= 900 ? 48.0 : 16.0;

            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1100),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: horizontal,
                    vertical: 16,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Conteo mensual de prospectos por asesor',
                        style: Theme.of(context).textTheme.bodyMedium
                            ?.copyWith(color: Colors.grey[600]),
                      ),
                      const SizedBox(height: 12),
                      _buildFiltros(),
                      const SizedBox(height: 12),
                      Expanded(child: _buildContenido()),
                      if (!_cargando && _error == null && _ranking.isNotEmpty)
                        _buildPaginacion(),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildFiltros() {
    return Card(
      margin: EdgeInsets.zero,
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final dosColumnas = constraints.maxWidth >= 520;
            final ancho = dosColumnas
                ? (constraints.maxWidth - 12) / 2
                : constraints.maxWidth;

            return Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                SizedBox(
                  width: ancho,
                  child: DropdownButtonFormField<int>(
                    initialValue: _mes,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'Mes',
                      prefixIcon: Icon(Icons.calendar_month_outlined),
                      border: OutlineInputBorder(),
                    ),
                    items: [
                      for (var mes = 1; mes <= 12; mes++)
                        DropdownMenuItem(
                          value: mes,
                          child: Text(_meses[mes - 1]),
                        ),
                    ],
                    onChanged: _cambiarMes,
                  ),
                ),
                SizedBox(
                  width: ancho,
                  child: DropdownButtonFormField<int>(
                    initialValue: _anios.contains(_anio) ? _anio : null,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'Año',
                      prefixIcon: Icon(Icons.event_outlined),
                      border: OutlineInputBorder(),
                    ),
                    items: [
                      for (final anio in _anios)
                        DropdownMenuItem(value: anio, child: Text('$anio')),
                    ],
                    onChanged: _cambiarAnio,
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildContenido() {
    if (_cargando) {
      return const Card(
        margin: EdgeInsets.zero,
        child: Center(
          child: CircularProgressIndicator(color: AppColors.primaryBlue),
        ),
      );
    }

    if (_error != null) {
      return Card(
        margin: EdgeInsets.zero,
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, size: 42, color: Colors.orange),
              const SizedBox(height: 12),
              Text(_error!, textAlign: TextAlign.center),
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: _cargarRanking,
                icon: const Icon(Icons.refresh),
                label: const Text('Reintentar'),
              ),
            ],
          ),
        ),
      );
    }

    if (_ranking.isEmpty) {
      return Card(
        margin: EdgeInsets.zero,
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.leaderboard_outlined,
                  size: 48,
                  color: Colors.grey[400],
                ),
                const SizedBox(height: 12),
                const Text(
                  'No hay prospectos registrados para el período seleccionado.',
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      );
    }

    return _buildTabla();
  }

  Widget _buildTabla() {
    final items = _itemsPagina;
    final inicio = _pagina * _tamanoPagina;

    return Card(
      margin: EdgeInsets.zero,
      elevation: 2,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: LayoutBuilder(
        builder: (context, constraints) {
          return Scrollbar(
            controller: _scrollHorizontal,
            thumbVisibility: true,
            scrollbarOrientation: ScrollbarOrientation.bottom,
            child: SingleChildScrollView(
              controller: _scrollHorizontal,
              scrollDirection: Axis.horizontal,
              child: ConstrainedBox(
                constraints: BoxConstraints(minWidth: constraints.maxWidth),
                child: SizedBox(
                  height: constraints.maxHeight,
                  child: Scrollbar(
                    controller: _scrollVertical,
                    thumbVisibility: true,
                    child: SingleChildScrollView(
                      controller: _scrollVertical,
                      child: DataTable(
                        showCheckboxColumn: false,
                        horizontalMargin: 16,
                        columnSpacing: 28,
                        headingRowColor: const WidgetStatePropertyAll(
                          AppColors.offWhite,
                        ),
                        border: TableBorder(
                          horizontalInside: BorderSide(
                            color: Colors.grey.shade200,
                          ),
                        ),
                        columns: const [
                          DataColumn(label: Text('#')),
                          DataColumn(label: Text('Nombre asesor')),
                          DataColumn(label: Text('Conteo total')),
                          DataColumn(label: Text('Grupo')),
                          DataColumn(label: Text('Medalla')),
                        ],
                        rows: [
                          for (var i = 0; i < items.length; i++)
                            _buildFila(items[i], inicio + i + 1),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  DataRow _buildFila(RankingProspecto item, int puesto) {
    return DataRow(
      cells: [
        DataCell(Text('$puesto')),
        DataCell(
          Text(
            item.nombreAsesor,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
        DataCell(Text('${item.total}')),
        DataCell(Text(item.grupo.isEmpty ? '—' : item.grupo)),
        DataCell(_buildMedalla(puesto)),
      ],
    );
  }

  Widget _buildMedalla(int puesto) {
    if (puesto > 3) return const Text('—');

    final color = switch (puesto) {
      1 => const Color(0xFFD4AF37),
      2 => const Color(0xFF9EA7AD),
      _ => const Color(0xFFB87333),
    };
    final texto = switch (puesto) {
      1 => 'Oro',
      2 => 'Plata',
      _ => 'Bronce',
    };

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.emoji_events, color: color, size: 20),
        const SizedBox(width: 6),
        Text(
          texto,
          style: TextStyle(color: color, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  Widget _buildPaginacion() {
    final desde = _ranking.isEmpty ? 0 : _pagina * _tamanoPagina + 1;
    final hasta = math.min((_pagina + 1) * _tamanoPagina, _ranking.length);

    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          IconButton(
            onPressed: _pagina > 0 ? () => _cambiarPagina(_pagina - 1) : null,
            tooltip: 'Anterior',
            icon: const Icon(Icons.chevron_left),
          ),
          Flexible(
            child: Text(
              'Página ${_pagina + 1} de $_totalPaginas · '
              '${_ranking.length} asesores ($desde-$hasta)',
              textAlign: TextAlign.center,
            ),
          ),
          IconButton(
            onPressed: _pagina < _totalPaginas - 1
                ? () => _cambiarPagina(_pagina + 1)
                : null,
            tooltip: 'Siguiente',
            icon: const Icon(Icons.chevron_right),
          ),
        ],
      ),
    );
  }
}
