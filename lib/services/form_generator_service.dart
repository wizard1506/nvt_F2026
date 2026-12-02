import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../utils/fechas.dart';

class GeneratedForm {
  const GeneratedForm({required this.bytes, required this.path});

  final Uint8List bytes;
  final String path;
}

class FormGeneratorService {
  static const double _imageWidth = 1700;
  static const double _imageHeight = 2800;
  static const double _pageWidthPt = 612.0;
  static const double _pageHeightPt = _pageWidthPt * _imageHeight / _imageWidth;
  static const double _reservaWidth = 2150;
  static const double _reservaHeight = 3280;
  static const double _reservaPageHeight =
      _pageWidthPt * _reservaHeight / _reservaWidth;
  static const double _cssPageWidth = 684.0;
  static const double _cssToPage = _pageWidthPt / _cssPageWidth;
  static const double _nativeToPt = _pageWidthPt / _imageWidth;
  static const double _nativeAdjustX = 10.0;
  static const double _nativeAdjustY = 10.0;
  static const double _cssFontToPt = 72 / 96;
  static const double _downscaleWidth = 1275;
  static const double _downscaleHeight = 2100;
  static const double _reservaDownscaleWidth = 1612;
  static const double _reservaDownscaleHeight = 2460;
  static const double _form4Width = 2480;
  static const double _form4Height = 3780;
  static const double _form4PageHeight =
      _pageWidthPt * _form4Height / _form4Width;
  static const double _form4DownscaleWidth = 2480;
  static const double _form4DownscaleHeight = 3780;
  static const double _form4NativeToPt = _pageWidthPt / _form4Width;
  static const double _form4FontSize = 12;
  static const double _form4CheckSize = 40.0;
  static const double _mapaWidth = 2480;
  static const double _mapaHeight = 3780;
  static const double _mapaPageHeight = _pageWidthPt * _mapaHeight / _mapaWidth;
  static const double _mapaDownscaleWidth = 2480;
  static const double _mapaDownscaleHeight = 3780;
  static const double _mapaNativeToPt = _pageWidthPt / _mapaWidth;
  static const double _mapaBoxLeft = 240;
  static const double _mapaBoxTop = 1444;
  static const double _mapaBoxWidth = 2142;
  static const double _mapaBoxHeight = 2017;
  static const double _mapaQrLeft = 2092;
  static const double _mapaQrTop = 3198;
  static const double _mapaQrWidth = 273;
  static const double _mapaQrHeight = 249;
  static const double _mapaRingSize = 55;
  static const double _mapaDptoRingSize = 65;

  static const String _sampleAsset = 'assets/images/datos/cliente.txt';
  static const String _form1Asset = 'assets/images/f1.png';
  static const String _form3Asset = 'assets/images/f3.png';
  static const String _form4Asset = 'assets/images/nuevof4.jpg';
  static const String _reservaAsset = 'assets/images/reserva.png';
  static const String _mapaAsset = 'assets/images/mapa.png';
  static const String _cosolAsset = 'assets/images/cosol.png';
  static const String _checkAsset = 'assets/images/check1.jpg';
  static const String _fontRegularAsset = 'assets/fonts/FiraSans-Regular.ttf';
  static const double _checkSize = 50.0;

  Future<Map<String, String>> loadSampleData() async {
    final raw = await rootBundle.load(_sampleAsset);
    return _parse(utf8.decode(raw.buffer.asUint8List()));
  }

  Future<GeneratedForm> generateFromSample() async {
    final data = await loadSampleData();
    return generateAndSave(data);
  }

  Future<GeneratedForm> generateAndSave(
    Map<String, String> data, {
    Uint8List? mapaImagen,
  }) async {
    final bytes = await generatePdf(data, mapaImagen: mapaImagen);
    final dir = await getApplicationDocumentsDirectory();
    final folder = Directory('${dir.path}${Platform.pathSeparator}Novitierra');
    if (!await folder.exists()) {
      await folder.create(recursive: true);
    }
    final now = DateTime.now();
    final stamp =
        '${now.year}${now.month.toString().padLeft(2, '0')}'
        '${now.day.toString().padLeft(2, '0')}_'
        '${now.hour.toString().padLeft(2, '0')}'
        '${now.minute.toString().padLeft(2, '0')}'
        '${now.second.toString().padLeft(2, '0')}';
    final file = File(
      '${folder.path}${Platform.pathSeparator}novitierra_formulario_$stamp.pdf',
    );
    await file.writeAsBytes(bytes);
    return GeneratedForm(bytes: bytes, path: file.path);
  }

  Future<GeneratedForm> generateForm1AndSave(Map<String, String> data) async {
    final bytes = await generateForm1Pdf(data);
    final dir = await getApplicationDocumentsDirectory();
    final folder = Directory('${dir.path}${Platform.pathSeparator}Novitierra');
    if (!await folder.exists()) {
      await folder.create(recursive: true);
    }
    final now = DateTime.now();
    final stamp =
        '${now.year}${now.month.toString().padLeft(2, '0')}'
        '${now.day.toString().padLeft(2, '0')}_'
        '${now.hour.toString().padLeft(2, '0')}'
        '${now.minute.toString().padLeft(2, '0')}'
        '${now.second.toString().padLeft(2, '0')}';
    final file = File(
      '${folder.path}${Platform.pathSeparator}'
      'novitierra_formulario1_$stamp.pdf',
    );
    await file.writeAsBytes(bytes);
    return GeneratedForm(bytes: bytes, path: file.path);
  }

  Future<Uint8List> generateForm1Pdf(Map<String, String> data) async {
    final font = await _loadFont(_fontRegularAsset);
    final check = await _loadImage(_checkAsset);
    final form1 = await _downscalePng(_form1Asset);
    final fields = <_Overlay>[
      ..._form1Fields(data, check),
      ..._form1ExtraFields(data),
    ];
    final doc = pw.Document();
    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat(_pageWidthPt, _pageHeightPt),
        margin: pw.EdgeInsets.zero,
        build: (context) => _buildPage(form1, fields, font),
      ),
    );
    return doc.save();
  }

  Future<Uint8List> generatePdf(
    Map<String, String> data, {
    Uint8List? mapaImagen,
  }) async {
    final font = await _loadFont(_fontRegularAsset);
    final check = await _loadImage(_checkAsset);
    final pages = <(PdfPageFormat, pw.Widget)>[
      (
        PdfPageFormat(_pageWidthPt, _pageHeightPt),
        _buildPage(
          await _downscalePng(_form1Asset),
          _form1Fields(data, check),
          font,
        ),
      ),
      (
        PdfPageFormat(_pageWidthPt, _pageHeightPt),
        _buildPage(await _downscalePng(_form3Asset), _form3Fields(data), font),
      ),
      (
        PdfPageFormat(_pageWidthPt, _form4PageHeight),
        _buildPage(
          await _downscalePng(
            _form4Asset,
            width: _form4DownscaleWidth,
            height: _form4DownscaleHeight,
          ),
          _form4Fields(data, check),
          font,
          nativeFactor: _form4NativeToPt,
        ),
      ),
      if (mapaImagen != null)
        (
          PdfPageFormat(_pageWidthPt, _mapaPageHeight),
          _buildPage(
            await _downscalePng(
              _mapaAsset,
              width: _mapaDownscaleWidth,
              height: _mapaDownscaleHeight,
            ),
            [_mapaBoxOverlay(mapaImagen), ..._mapaFields(data)],
            font,
            nativeFactor: _mapaNativeToPt,
          ),
        ),
      if (data['generar_reserva'] == 'SI')
        (
          PdfPageFormat(_pageWidthPt, _reservaPageHeight),
          _buildPage(
            await _downscalePng(
              _reservaAsset,
              width: _reservaDownscaleWidth,
              height: _reservaDownscaleHeight,
            ),
            _reservaFields(data),
            font,
            nativeFactor: _pageWidthPt / _reservaWidth,
          ),
        ),
    ];

    final doc = pw.Document();
    for (final (format, page) in pages) {
      doc.addPage(
        pw.Page(
          pageFormat: format,
          margin: pw.EdgeInsets.zero,
          build: (context) => page,
        ),
      );
    }
    return doc.save();
  }

  Future<GeneratedForm> generateCosolAndSave(Map<String, String> data) async {
    final bytes = await generateCosolPdf(data);
    final dir = await getApplicationDocumentsDirectory();
    final folder = Directory('${dir.path}${Platform.pathSeparator}Novitierra');
    if (!await folder.exists()) {
      await folder.create(recursive: true);
    }
    final now = DateTime.now();
    final stamp =
        '${now.year}${now.month.toString().padLeft(2, '0')}'
        '${now.day.toString().padLeft(2, '0')}_'
        '${now.hour.toString().padLeft(2, '0')}'
        '${now.minute.toString().padLeft(2, '0')}'
        '${now.second.toString().padLeft(2, '0')}';
    final file = File(
      '${folder.path}${Platform.pathSeparator}novitierra_cosol_$stamp.pdf',
    );
    await file.writeAsBytes(bytes);
    return GeneratedForm(bytes: bytes, path: file.path);
  }

  Future<Uint8List> generateCosolPdf(Map<String, String> data) async {
    final font = await _loadFont(_fontRegularAsset);
    final cosol = await _downscalePng(_cosolAsset);
    final doc = pw.Document();
    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat(_pageWidthPt, _pageHeightPt),
        margin: pw.EdgeInsets.zero,
        build: (context) => _buildPage(cosol, _cosolFields(data), font),
      ),
    );
    return doc.save();
  }

  Future<pw.Font> _loadFont(String asset) async {
    final data = await rootBundle.load(asset);
    return pw.Font.ttf(data);
  }

  Future<Uint8List> _loadImage(String asset) async {
    final data = await rootBundle.load(asset);
    return data.buffer.asUint8List();
  }

  Future<Uint8List> _downscalePng(
    String asset, {
    double width = _downscaleWidth,
    double height = _downscaleHeight,
  }) async {
    final raw = await rootBundle.load(asset);
    final codec = await ui.instantiateImageCodec(raw.buffer.asUint8List());
    final frame = await codec.getNextFrame();
    final src = frame.image;
    final recorder = ui.PictureRecorder();
    final canvas = ui.Canvas(recorder);
    canvas.drawImageRect(
      src,
      ui.Rect.fromLTWH(0, 0, src.width.toDouble(), src.height.toDouble()),
      ui.Rect.fromLTWH(0, 0, width, height),
      ui.Paint()..filterQuality = ui.FilterQuality.high,
    );
    final picture = recorder.endRecording();
    final img = await picture.toImage(width.toInt(), height.toInt());
    final bytes = await img.toByteData(format: ui.ImageByteFormat.png);
    src.dispose();
    img.dispose();
    return bytes!.buffer.asUint8List();
  }

  pw.Widget _buildPage(
    Uint8List backgroundBytes,
    List<_Overlay> fields,
    pw.Font font, {
    double nativeFactor = _nativeToPt,
  }) {
    return pw.Stack(
      children: [
        pw.Positioned.fill(
          child: pw.Image(pw.MemoryImage(backgroundBytes), fit: pw.BoxFit.fill),
        ),
        for (final f in fields)
          if (f.qr != null)
            pw.Positioned(
              left: f.left * nativeFactor,
              top: f.top * nativeFactor,
              child: pw.Container(
                width: f.width! * nativeFactor,
                height: f.height! * nativeFactor,
                color: PdfColors.white,
                alignment: pw.Alignment.center,
                padding: const pw.EdgeInsets.all(6),
                child: pw.BarcodeWidget(
                  barcode: pw.Barcode.qrCode(),
                  data: f.qr!,
                  width: (f.width! - 12) * nativeFactor,
                  height: (f.height! - 12) * nativeFactor,
                ),
              ),
            )
          else if (f.imageBox != null)
            pw.Positioned(
              left: f.left * nativeFactor,
              top: f.top * nativeFactor,
              child: pw.SizedBox(
                width: f.width! * nativeFactor,
                height: f.height! * nativeFactor,
                child: pw.Container(
                  decoration: pw.BoxDecoration(
                    border: pw.Border.all(color: PdfColors.grey700, width: 1.2),
                  ),
                  child: pw.Image(
                    pw.MemoryImage(f.imageBox!),
                    fit: pw.BoxFit.fill,
                  ),
                ),
              ),
            )
          else if (f.image != null)
            pw.Positioned(
              left: (f.left - f.imageSize! / 2) * nativeFactor,
              top: (f.top - f.imageSize! / 2) * nativeFactor,
              child: pw.Image(
                pw.MemoryImage(f.image!),
                width: f.imageSize! * nativeFactor,
                height: f.imageSize! * nativeFactor,
              ),
            )
          else if (f.ringSize != null)
            pw.Positioned(
              left: (f.left - f.ringSize! / 2) * nativeFactor,
              top: (f.top - f.ringSize! / 2) * nativeFactor,
              child: pw.Container(
                width: f.ringSize! * nativeFactor,
                height: f.ringSize! * nativeFactor,
                decoration: pw.BoxDecoration(
                  shape: pw.BoxShape.circle,
                  border: pw.Border.all(
                    color: PdfColors.black,
                    width: f.ringStroke ?? 2.0,
                  ),
                ),
              ),
            )
          else if (f.text.isNotEmpty)
            pw.Positioned(
              left: f.center
                  ? (f.left - f.width! / 2) * _factor(f, nativeFactor)
                  : f.native
                  ? (f.left - _nativeAdjustX) * nativeFactor
                  : f.left * _cssToPage,
              top: f.center
                  ? f.top * _factor(f, nativeFactor) -
                        f.fontSize * _cssFontToPt * 0.6
                  : f.native
                  ? (f.top - _nativeAdjustY) * nativeFactor
                  : f.top * _cssToPage,
              child: pw.SizedBox(
                width: f.width == null
                    ? null
                    : f.width! * _factor(f, nativeFactor),
                child: pw.Text(
                  f.text,
                  style: pw.TextStyle(
                    font: font,
                    fontSize: f.fontSize * _cssFontToPt,
                  ),
                  textAlign: f.center ? pw.TextAlign.center : pw.TextAlign.left,
                ),
              ),
            ),
      ],
    );
  }

  double _factor(_Overlay f, double nativeFactor) {
    return f.native ? nativeFactor : _cssToPage;
  }

  List<_Overlay> _form1Fields(Map<String, String> d, Uint8List check) {
    final _Overlay? checkOverlay = switch (d['plazo_contado']) {
      'PLAZO' => _check(698.5, 499.5, check),
      'CONTADO' => _check(1000.5, 500.5, check),
      _ => null,
    };

    return <_Overlay>[
      ?checkOverlay,
      _text(638.6, 208.6, d['urbanizacion'] ?? '', native: true),
      _text(410.6, 318.6, _fullName(d), native: true),
      _text(500.6, 407.6, d['documento'] ?? '', native: true),
      _text(1010, 407.6, d['extension'] ?? '', native: true),
      _text(296.6, 590.6, d['proyecto'] ?? '', native: true),
      _text(599.6, 590.6, d['uv'] ?? '', native: true),
      _text(912.6, 590.6, d['mz'] ?? '', native: true),
      _text(1188.6, 590.6, d['lt'] ?? '', native: true),
      _text(1510.6, 590.6, d['cat'] ?? '', native: true),
      _text(
        534,
        705,
        _join([d['user_nombres'], d['user_apellidos']]),
        width: 800,
        center: true,
        native: true,
      ),
      _text(
        1372,
        705,
        d['user_codigo_asesor'] ?? '',
        width: 300,
        center: true,
        native: true,
      ),
    ];
  }

  List<_Overlay> _form1ExtraFields(Map<String, String> d) {
    return <_Overlay>[
      _text(400.6, 499.6, d['codigo_cliente'] ?? '', native: true),
      _text(1400.6, 497.6, d['contrato'] ?? '', native: true),
      _text(1400.6, 405.6, d['reserva'] ?? '', native: true),
    ];
  }

  List<_Overlay> _form3Fields(Map<String, String> d) {
    final dia = _dateValue(d['dia']);
    final mes = _dateValue(d['mes']);
    final anio = _dateValue(d['anio']);
    final nombreCompleto = _fullName(d);

    return <_Overlay>[
      _text(1320.6, 220.6, dia, fontSize: 16, native: true),
      _text(1440.6, 220.6, mes, fontSize: 16, native: true),
      _text(1555.6, 220.6, anio, fontSize: 16, native: true),
      _text(
        630.6,
        627.6,
        d['urbanizacion'] ?? '',
        fontSize: 18,
        width: 900,
        center: true,
        native: true,
      ),
      _text(250.6, 880.6, d['proyecto'] ?? '', native: true),
      _text(562.6, 880.6, d['uv'] ?? '', native: true),
      _text(860.6, 880.6, d['mz'] ?? '', native: true),
      _text(1180.6, 880.6, d['lt'] ?? '', native: true),
      _text(1490.6, 880.6, d['cat'] ?? '', native: true),
      _text(552.6, 1095.6, d['plazo_contado'] ?? '', native: true),
      _text(250.6, 1095.6, d['mt2'] ?? '', native: true),
      _text(1180.6, 1095.6, d['cantidad_plazo'] ?? '', native: true),
      _text(1450.6, 1095.6, d['fecha_pago'] ?? '', native: true),
      _text(210.6, 1230.6, nombreCompleto, native: true),
      _text(700.6, 1266.6, d['documento'] ?? '', native: true),
      _text(1300.6, 1266.6, d['extension'] ?? '', native: true),
      _text(
        448.6,
        2287.6,
        nombreCompleto,
        fontSize: 10,
        center: false,
        native: true,
      ),
    ];
  }

  List<_Overlay> _form4Fields(Map<String, String> d, Uint8List check) {
    final nombreCompleto = _fullName(d);
    final nacimiento = _fechaNacimientoPartes(d['fecha_nacimiento']);

    return <_Overlay>[
      _form4Text(689, 598, d['paterno'] ?? '', width: 1070),
      _form4Text(1791, 600, d['materno'] ?? '', width: 1070),
      _form4Text(686, 755, d['nombres'] ?? '', width: 965),
      _form4Text(1687, 748, d['casada'] ?? '', width: 530),
      _form4Text(2251, 749, d['prefijo'] ?? '', width: 375),
      _form4Text(804, 1045, nacimiento[0], width: 185),
      _form4Text(1022, 1043, nacimiento[1], width: 185),
      _form4Text(1246, 1045, nacimiento[2], width: 185),
      _form4Text(1962, 1113, d['documento'] ?? '', width: 325),
      _form4Text(2321, 1113, d['extension'] ?? '', width: 285),
      _form4Text(839, 1278, d['profesion'] ?? '', width: 1124),
      _form4Text(456, 1551, d['telf_fijo'] ?? '', width: 375),
      _form4Text(946, 1550, d['telf_movil'] ?? '', width: 460),
      _form4Text(1762, 1548, d['correo'] ?? '', width: 785),
      _form4Text(696, 1683, d['referencia1'] ?? '', width: 865),
      _form4Text(1592, 1683, d['relacion1'] ?? '', width: 570),
      _form4Text(2192, 1686, d['telf_ref1'] ?? '', width: 545),
      _form4Text(694, 1821, d['referencia2'] ?? '', width: 870),
      _form4Text(1596, 1823, d['relacion2'] ?? '', width: 565),
      _form4Text(2194, 1818, d['telf_ref2'] ?? '', width: 540),
      _form4Text(686, 2106, d['empresa'] ?? '', width: 1124),
      _form4Text(1861, 2103, d['direccion'] ?? '', width: 1145),
      _form4Text(687, 2236, d['rubro'] ?? '', width: 1070),
      _form4Text(1787, 2233, d['ingresos'] ?? '', width: 750),
      _form4Text(461, 2375, d['fijo_oficina'] ?? '', width: 375),
      _form4Text(959, 2375, d['movil_oficina'] ?? '', width: 465),
      _form4Text(1017, 2526, d['cargo_publico_detalle'] ?? '', width: 1124),
      _form4Text(
        1014,
        2668,
        d['familiar_cargo_publico_detalle'] ?? '',
        width: 1124,
      ),
      _form4Text(1012, 2818, d['tercero_nombre'] ?? '', width: 1124),
      _form4Text(
        590,
        3483,
        nombreCompleto,
        width: 1080,
        center: false,
        fontSize: 10,
      ),
      _form4Text(
        1702,
        3481,
        _join([d['user_nombres'], d['user_apellidos']]),
        width: 780,
        center: false,
      ),
      ..._form4Options(d, check),
    ];
  }

  static const Map<int, List<double>> _form4MarkPos = {
    1: [1194, 426, 15],
    2: [1406, 431, 15],
    3: [1709, 430, 15],
    9: [722, 933, 55],
    10: [1086, 933, 55],
    11: [561, 993, 55],
    16: [537, 1110, 55],
    17: [776, 1108, 55],
    18: [1004, 1111, 55],
    19: [1297, 1113, 55],
    22: [419, 1175, 55],
    23: [671, 1170, 55],
    24: [654, 1226, 55],
    25: [876, 1225, 55],
    26: [1167, 1225, 55],
    27: [1507, 1226, 55],
    28: [1886, 1228, 55],
    29: [2181, 1227, 55],
    77: [299, 2535, 70],
    78: [407, 2533, 70],
    80: [296, 2678, 70],
    81: [397, 2678, 70],
    83: [301, 2825, 70],
    84: [401, 2830, 70],
  };

  List<_Overlay> _form4Options(Map<String, String> d, Uint8List check) {
    final out = <_Overlay>[];

    void ring(int no) {
      final pos = _form4MarkPos[no];
      if (pos == null || pos[2] == 0) return;
      out.add(_form4Ring(pos[0], pos[1], pos[2]));
    }

    void mark(String field, String value, int no) {
      if ((d[field] ?? '').trim() == value) ring(no);
    }

    mark('tipo_participacion', 'Titular', 1);
    mark('tipo_participacion', 'Apoderado', 2);
    mark('tipo_participacion', 'Comprador por cuenta de tercero', 3);

    mark('tipo_documento', 'Carnet de Identidad', 9);
    mark('tipo_documento', 'Pasaporte', 10);

    mark('estado_civil', 'Casado(a)', 16);
    mark('estado_civil', 'Soltero(a)', 17);
    mark('estado_civil', 'Divorciado(a)', 18);
    mark('estado_civil', 'Viudo(a)', 19);

    mark('sexo', 'Masculino', 22);
    mark('sexo', 'Femenino', 23);

    mark('nivel_estudio', 'Primaria', 24);
    mark('nivel_estudio', 'Secundaria', 25);
    mark('nivel_estudio', 'Tecnico Medio', 26);
    mark('nivel_estudio', 'Tecnico Superior', 27);
    mark('nivel_estudio', 'Licenciatura', 28);
    mark('nivel_estudio', 'Ninguno', 29);

    mark('cargo_publico', 'SI', 77);
    mark('cargo_publico', 'NO', 78);
    mark('familiar_cargo_publico', 'SI', 80);
    mark('familiar_cargo_publico', 'NO', 81);
    mark('compra_tercero', 'SI', 83);
    mark('compra_tercero', 'NO', 84);

    final nacionalidad = (d['nacionalidad'] ?? '').trim();
    final nacionalidadUp = nacionalidad.toUpperCase();
    if (nacionalidadUp == 'BOLIVIANO' || nacionalidadUp == 'BOLIVIANA') {
      ring(11);
    } else if (nacionalidad.isNotEmpty) {
      out.add(_form4Text(1037, 983, nacionalidad, width: 880));
    }

    final monedaIngresos = (d['moneda_ingresos'] ?? '').trim();
    if (monedaIngresos == 'Bs') {
      out.add(_check(2202, 2235, check, size: _form4CheckSize));
    } else if (monedaIngresos == 'USD') {
      out.add(_check(2351, 2235, check, size: _form4CheckSize));
    }

    return out;
  }

  _Overlay _form4Ring(double x, double y, double size) {
    return _Overlay.ring(x, y, size);
  }

  _Overlay _form4Text(
    double x,
    double y,
    String text, {
    required double width,
    bool center = true,
    double fontSize = _form4FontSize,
  }) {
    final maxWidth = 2 * (x < _form4Width - x ? x : _form4Width - x);
    final clamped = width > maxWidth ? maxWidth : width;
    return _text(
      x,
      y,
      text,
      fontSize: fontSize,
      width: clamped,
      center: center,
      native: true,
    );
  }

  List<_Overlay> _reservaFields(Map<String, String> d) {
    final nombreCompleto = _fullName(d);
    final documento = (d['documento'] ?? '').trim();
    final extension = (d['extension'] ?? '').trim();
    final dpto = (d['dpto'] ?? '').trim() == '--'
        ? ''
        : (d['dpto'] ?? '').trim();
    final dia = _dateValue(d['dia']);
    final mes = _monthName(d['mes']);
    final anio = _dateValue(d['anio']);
    return [
      _text(930.6, 460.6, nombreCompleto, native: true),
      _text(890.6, 542.6, documento, width: 500, center: true, native: true),
      _text(1465.6, 542.6, extension, width: 450, center: true, native: true),
      _text(
        363.6,
        752.6,
        d['proyecto'] ?? '',
        width: 500,
        center: true,
        native: true,
      ),
      _text(
        675.6,
        752.6,
        d['uv'] ?? '',
        width: 550,
        center: true,
        native: true,
      ),
      _text(
        980.6,
        752.6,
        d['mz'] ?? '',
        width: 550,
        center: true,
        native: true,
      ),
      _text(
        1300.6,
        752.6,
        d['lt'] ?? '',
        width: 550,
        center: true,
        native: true,
      ),
      _text(
        1608.6,
        752.6,
        d['cat'] ?? '',
        width: 550,
        center: true,
        native: true,
      ),
      _text(
        1910.6,
        752.6,
        d['mt2'] ?? '',
        width: 420,
        center: true,
        native: true,
      ),
      _text(355.6, 2033.6, nombreCompleto, native: true),
      _text(1000.6, 2108.6, documento, native: true),
      _text(1600.6, 2108.6, dpto, native: true),
      _text(328.6, 2250.6, dpto, native: true),
      _text(1060.6, 2250.6, dia, native: true),
      _text(1660.6, 2250.6, mes, native: true),
      _text(450.6, 2320.6, anio, native: true),
      _text(1060.6, 2940.6, _join([documento, extension]), native: true),
    ];
  }

  String _monthName(String? value) {
    const months = [
      '',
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
    final n = int.tryParse((value ?? '').trim());
    if (n == null || n < 1 || n > 12) return '';
    return months[n];
  }

  List<_Overlay> _cosolFields(Map<String, String> d) {
    final nombreCompleto = _join([
      d['nombres'],
      d['paterno'],
      d['materno'],
      d['prefijo'],
      d['casada'],
    ]);
    final ingresos = _join([
      (d['ingresos'] ?? '').trim(),
      (d['moneda_ingresos'] ?? '').trim(),
    ]);
    return [
      _Overlay(
        683,
        440,
        d['tipo_relacion'] ?? '',
        center: true,
        native: true,
        width: 450,
      ),
      _Overlay(
        424,
        573,
        d['paterno'] ?? '',
        center: true,
        native: true,
        width: 450,
      ),
      _Overlay(
        1221,
        573,
        d['materno'] ?? '',
        center: true,
        native: true,
        width: 450,
      ),
      _Overlay(
        425,
        691,
        d['nombres'] ?? '',
        center: true,
        native: true,
        width: 450,
      ),
      _Overlay(
        1221,
        691,
        d['casada'] ?? '',
        center: true,
        native: true,
        width: 450,
      ),
      _Overlay(
        536,
        809,
        d['tipo_identificacion'] ?? '',
        center: true,
        native: true,
        width: 500,
      ),
      _Overlay(
        1109,
        818,
        d['documento'] ?? '',
        center: true,
        native: true,
        width: 400,
      ),
      _Overlay(
        1456,
        818,
        d['extension'] ?? '',
        center: true,
        native: true,
        width: 350,
      ),
      _Overlay(
        534,
        846,
        d['fecha_nacimiento'] ?? '',
        center: true,
        native: true,
        width: 300,
      ),
      _Overlay(
        533,
        881,
        d['sexo'] ?? '',
        center: true,
        native: true,
        width: 350,
      ),
      _Overlay(
        532,
        914,
        d['estado_civil'] ?? '',
        center: true,
        native: true,
        width: 350,
      ),
      _Overlay(
        532,
        957,
        d['nivel_estudio'] ?? '',
        center: true,
        native: true,
        width: 350,
      ),
      _Overlay(
        533,
        993,
        d['profesion'] ?? '',
        center: true,
        native: true,
        width: 350,
      ),
      _Overlay(
        532,
        1029,
        d['nacionalidad'] ?? '',
        center: true,
        native: true,
        width: 350,
      ),
      _Overlay(
        532,
        1111,
        d['pais'] ?? '',
        center: true,
        native: true,
        width: 350,
      ),
      _Overlay(
        532,
        1149,
        d['dpto'] ?? '',
        center: true,
        native: true,
        width: 350,
      ),
      _Overlay(
        206,
        1294,
        d['telf_fijo'] ?? '',
        center: true,
        native: true,
        width: 350,
      ),
      _Overlay(
        580,
        1294,
        d['telf_movil'] ?? '',
        center: true,
        native: true,
        width: 350,
      ),
      _Overlay(
        1171,
        1293,
        d['lugar_trabajo'] ?? '',
        center: true,
        native: true,
        width: 350,
      ),
      _Overlay(
        203,
        1408,
        d['telf_fijo_oficina'] ?? '',
        center: true,
        native: true,
        width: 350,
      ),
      _Overlay(
        577,
        1408,
        d['telf_movil_oficina'] ?? '',
        center: true,
        native: true,
        width: 350,
      ),
      _Overlay(
        1169,
        1410,
        d['direccion'] ?? '',
        center: true,
        native: true,
        width: 450,
      ),
      _Overlay(
        397,
        1515,
        d['correo'] ?? '',
        center: true,
        native: true,
        width: 450,
      ),
      _Overlay(
        1039,
        1515,
        d['rubro'] ?? '',
        center: true,
        native: true,
        width: 350,
      ),
      _Overlay(1455, 1515, ingresos, center: true, native: true, width: 350),
      _Overlay(354, 2152, nombreCompleto, native: true),
      _Overlay(
        1233,
        2152,
        _join([d['user_nombres'], d['user_apellidos']]),
        native: true,
      ),
    ];
  }

  List<_Overlay> _mapaFields(Map<String, String> d) {
    return [
      _text(296, 510, _fullName(d), native: true, width: 1500),
      _text(
        2112,
        516,
        _join([d['documento'], d['extension']]),
        native: true,
        width: 700,
        center: true,
      ),
      _text(
        494,
        818,
        d['costo_vivienda'] ?? '',
        native: true,
        width: 700,
        center: true,
      ),
      _text(
        1362,
        818,
        d['propietario'] ?? '',
        native: true,
        width: 800,
        center: true,
      ),
      _text(
        2157,
        818,
        d['telf_propietario'] ?? '',
        native: true,
        width: 600,
        center: true,
      ),
      _text(
        597,
        1108,
        d['ciudad'] ?? '',
        native: true,
        width: 1000,
        center: true,
      ),
      _text(
        1647,
        1108,
        d['barrio'] ?? '',
        native: true,
        width: 1000,
        center: true,
      ),
      _text(
        596,
        1238,
        d['avenida'] ?? '',
        native: true,
        width: 1000,
        center: true,
      ),
      _text(
        1647,
        1238,
        d['calle'] ?? '',
        native: true,
        width: 1000,
        center: true,
      ),
      _text(
        2222,
        1238,
        d['numero'] ?? '',
        native: true,
        width: 480,
        center: true,
      ),
      _text(
        837,
        3549,
        d['obs1'] ?? '',
        native: true,
        width: 1400,
        center: false,
      ),
      _text(
        837,
        3600,
        d['obs2'] ?? '',
        native: true,
        width: 1400,
        center: false,
      ),
      ..._mapaOptions(d),
      if ((d['ubicacion'] ?? '').trim().isNotEmpty)
        _Overlay.qr(
          _mapaQrLeft,
          _mapaQrTop,
          _mapaQrWidth,
          _mapaQrHeight,
          (d['ubicacion'] ?? '').trim(),
          text: '',
        ),
    ];
  }

  static const Map<int, List<double>> _mapaMarkPos = {
    1: [612, 708],
    2: [766, 710],
    3: [922, 706],
    4: [1101, 708],
    5: [1301, 706],
    6: [1634, 705],
    7: [1809, 706],
    8: [1999, 708],
    9: [2242, 708],
    10: [346, 1001],
    11: [581, 751],
    12: [681, 751],
    13: [1369, 1003],
    14: [1446, 1003],
    15: [1524, 1000],
    16: [1606, 1000],
    17: [1684, 1001],
    18: [1771, 1001],
    19: [1852, 1000],
    20: [1934, 1000],
    21: [2009, 1001],
  };

  List<_Overlay> _mapaOptions(Map<String, String> d) {
    final out = <_Overlay>[];

    void ring(int no, [double size = _mapaRingSize]) {
      final pos = _mapaMarkPos[no];
      if (pos == null) return;
      out.add(_mapaRing(pos[0], pos[1], size));
    }

    void mark(String field, String value, int no) {
      if ((d[field] ?? '').trim() == value) ring(no);
    }

    mark('tipo_vivienda', 'Dpto', 1);
    mark('tipo_vivienda', 'Casa', 2);
    mark('tipo_vivienda', 'Cuarto', 3);
    mark('tipo_vivienda', 'Terreno', 4);
    mark('tipo_vivienda', 'Otro', 5);

    mark('tenencia', 'Propia', 6);
    mark('tenencia', 'Alquiler', 7);
    mark('tenencia', 'Anticretico', 8);
    mark('tenencia', 'Otro', 9);

    mark('moneda_vivienda', 'Bs', 11);
    mark('moneda_vivienda', 'USD', 12);

    final pais = (d['pais'] ?? '').trim();
    if (pais.toUpperCase() == 'BOLIVIA') {
      ring(10);
    } else if (pais.isNotEmpty) {
      out.add(_text(856, 993, pais, native: true, width: 800, center: true));
    }

    switch ((d['dpto'] ?? '').trim()) {
      case 'Santa Cruz':
        ring(13, _mapaDptoRingSize);
      case 'La Paz':
        ring(14, _mapaDptoRingSize);
      case 'Cochabamba':
        ring(15, _mapaDptoRingSize);
      case 'Beni':
        ring(16, _mapaDptoRingSize);
      case 'Pando':
        ring(17, _mapaDptoRingSize);
      case 'Oruro':
        ring(18, _mapaDptoRingSize);
      case 'Potosi':
        ring(19, _mapaDptoRingSize);
      case 'Tarija':
        ring(20, _mapaDptoRingSize);
      case 'Chuquisaca':
        ring(21, _mapaDptoRingSize);
    }

    return out;
  }

  _Overlay _mapaRing(double x, double y, double size) {
    return _Overlay.ring(x, y, size);
  }

  _Overlay _mapaBoxOverlay(Uint8List bytes) {
    return _Overlay.box(
      _mapaBoxLeft,
      _mapaBoxTop,
      _mapaBoxWidth,
      _mapaBoxHeight,
      bytes,
      text: '',
    );
  }

  _Overlay _text(
    double left,
    double top,
    String text, {
    double fontSize = 12,
    double? width,
    bool center = false,
    bool native = false,
  }) {
    return _Overlay(
      left,
      top,
      text,
      fontSize: fontSize,
      width: width,
      center: center,
      native: native,
    );
  }

  _Overlay _check(
    double centerX,
    double centerY,
    Uint8List image, {
    double size = _checkSize,
  }) {
    return _Overlay(
      centerX,
      centerY,
      '',
      fontSize: 12,
      image: image,
      imageSize: size,
    );
  }

  List<String> _fechaNacimientoPartes(String? value) =>
      edmDesdeIso(value) ??
      edmDesdeIso(isoDesdeDma(value)) ??
      const <String>['', '', ''];

  String _dateValue(String? value) {
    final trimmed = (value ?? '').trim();
    if (trimmed.isEmpty) return '';
    return trimmed.padLeft(2, '0');
  }

  String _fullName(Map<String, String> d) {
    final prefijo = (d['prefijo'] ?? '').trim();
    final casada = (d['casada'] ?? '').trim();
    return _join([
      d['nombres'],
      d['paterno'],
      d['materno'],
      if (prefijo.isNotEmpty && casada.isNotEmpty) '$prefijo $casada',
    ]);
  }

  String _join(List<String?> parts) {
    return parts
        .whereType<String>()
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .join(' ');
  }

  Map<String, String> _parse(String raw) {
    final map = <String, String>{};
    for (final line in raw.split('\n')) {
      final trimmed = line.trim();
      if (trimmed.isEmpty ||
          trimmed.startsWith('[') ||
          trimmed.startsWith('=')) {
        continue;
      }
      final index = trimmed.indexOf('=');
      if (index == -1) continue;
      final key = trimmed.substring(0, index).trim();
      final value = trimmed.substring(index + 1).trim();
      if (key.isNotEmpty) {
        map[key] = value;
      }
    }
    return map;
  }
}

class _Overlay {
  _Overlay(
    this.left,
    this.top,
    this.text, {
    this.fontSize = 12,
    this.width,
    this.center = false,
    this.native = false,
    this.image,
    this.imageSize,
  }) : ringSize = null,
       ringStroke = null;

  _Overlay.ring(this.left, this.top, double size, {double stroke = 2.0})
    : ringSize = size,
      ringStroke = stroke,
      text = '',
      fontSize = 12,
      width = null,
      center = true,
      native = true,
      image = null,
      imageSize = null,
      imageBox = null,
      qr = null;

  _Overlay.box(
    this.left,
    this.top,
    this.width,
    this.height,
    this.imageBox, {
    required this.text,
  }) : fontSize = 12,
       center = false,
       native = true,
       image = null,
       imageSize = null,
       ringSize = null,
       ringStroke = null,
       qr = null;

  _Overlay.qr(
    this.left,
    this.top,
    this.width,
    this.height,
    this.qr, {
    required this.text,
  }) : fontSize = 12,
       center = false,
       native = true,
       image = null,
       imageSize = null,
       ringSize = null,
       ringStroke = null,
       imageBox = null;

  final double left;
  final double top;
  final String text;
  final double fontSize;
  final double? width;
  double? height;
  final bool center;
  final bool native;
  final Uint8List? image;
  final double? imageSize;
  final double? ringSize;
  final double? ringStroke;
  Uint8List? imageBox;
  String? qr;
}
