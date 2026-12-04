import 'package:flutter_test/flutter_test.dart';
import 'package:novitierra_f/services/ranking_prospecto_service.dart';

void main() {
  test('construye el ranking solo con prospectos y ordena por conteo', () {
    final ranking = RankingProspectoService.construirRanking(
      asesores: const [
        RankingAsesor(id: 1, nombre: 'Zoe', grupo: 'Grupo 1'),
        RankingAsesor(id: 2, nombre: 'Ana', grupo: 'Grupo 2'),
        RankingAsesor(id: 3, nombre: 'Luis', grupo: ''),
        RankingAsesor(id: 4, nombre: 'Beto', grupo: 'Grupo 4'),
      ],
      conteos: {1: 5, 2: 5, 3: 3, 4: 0},
    );

    expect(ranking.map((item) => item.nombreAsesor), ['Ana', 'Zoe', 'Luis']);
    expect(ranking.map((item) => item.total), [5, 5, 3]);
    expect(ranking.first.grupo, 'Grupo 2');
  });

  test('devuelve un ranking vacío sin conteos positivos', () {
    final ranking = RankingProspectoService.construirRanking(
      asesores: const [RankingAsesor(id: 1, nombre: 'Ana', grupo: 'Grupo 1')],
      conteos: {1: 0},
    );

    expect(ranking, isEmpty);
  });
}
