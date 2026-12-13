import 'dart:math' as math;
import 'dart:ui' show PointMode;

import 'package:erry_core/erry_core.dart';
import 'package:erry_ui/erry_ui.dart';
import 'package:flutter/widgets.dart';

import 'bilder.dart';
import 'element_stil.dart';
import 'kamera.dart';
import 'pdf_seiten.dart';
import 'szene.dart';
import 'werkzeug.dart';
import 'verbinder.dart';
import 'freihand.dart';

/// Farbe aus „#RRGGBB“ oder „#AARRGGBB“; sonst [ersatz].
Color farbeAus(Object? wert, Color ersatz) => ElementStil.farbe(wert) ?? ersatz;

/// Gesetzte Texte zwischenspeichern: Textlayout ist teuer, beim Verschieben
/// und Zoomen ändert sich der Text nicht.
class TextSpeicher {
  TextSpeicher({this.groesse = 2000});

  final int groesse;
  final _eintraege = <String, TextPainter>{}; // behält die Reihenfolge

  TextPainter holen(
    String text,
    TextStyle stil,
    double breite, {
    TextAlign ausrichtung = TextAlign.left,
    int? zeilen,
  }) {
    final schluessel =
        '$breite|${stil.hashCode}|${ausrichtung.index}|$zeilen|$text';
    final da = _eintraege.remove(schluessel);
    if (da != null) {
      _eintraege[schluessel] = da; // nach hinten = zuletzt benutzt
      return da;
    }
    final tp = TextPainter(
      text: TextSpan(text: text, style: stil),
      textAlign: ausrichtung,
      textDirection: TextDirection.ltr,
      maxLines: zeilen,
      ellipsis: zeilen == null ? null : '…',
    )..layout(minWidth: math.max(breite, 1), maxWidth: math.max(breite, 1));
    _eintraege[schluessel] = tp;
    if (_eintraege.length > groesse) {
      _eintraege.remove(_eintraege.keys.first)?.dispose();
    }
    return tp;
  }
}

/// Zeichnet das ganze Board in eine einzige Schicht (KONZEPT.md, 6).
class BoardMaler extends CustomPainter {
  BoardMaler({
    required this.szene,
    required this.kamera,
    required this.farben,
    required this.texte,
    this.raster = true,
    this.ohneText,
    this.bilder,
    this.pdfs,
    this.vorschauen,
    this.pixelDichte = 1,
    this.export = false,
  }) : _stand = szene.stand,
       super(
         repaint: Listenable.merge([szene, kamera, bilder, pdfs, vorschauen]),
       );

  final Szene szene;
  final Kamera kamera;
  final ErryColors farben;
  final TextSpeicher texte;
  final bool raster;

  /// Dekodierte Bilder in Detailstufen; ohne: Bilder als Fläche.
  final BildSpeicher? bilder;

  /// Gerenderte PDF-Seiten (ganz oder in Kacheln); ohne: leeres Papier.
  final PdfSpeicher? pdfs;

  /// Vorschaubilder für Datei-Karten (Mac: Quick Look); ohne: das
  /// Formatkürzel groß.
  final BildSpeicher? vorschauen;

  /// Bildschirmpixel pro Punkt (Retina 2), für die passende Bildstufe.
  final double pixelDichte;

  /// Für den Export (PHASE-4.md, 4): durchsichtiger Grund, ohne Raster,
  /// Rahmen ohne Haarlinie und Namen.
  final bool export;

  /// Element, dessen Text gerade im Textfeld bearbeitet wird: hier nur den
  /// Hintergrund zeichnen.
  final String? ohneText;

  /// Für Messungen: wie viele Elemente zuletzt gezeichnet wurden.
  static int zuletztGezeichnet = 0;

  @override
  void paint(Canvas canvas, Size size) {
    if (!export) {
      canvas.drawRect(Offset.zero & size, Paint()..color = farben.flaeche);
      if (raster) _raster(canvas, size);
    }
    bilder?.neuesBild();
    pdfs?.neuesBild();
    vorschauen?.neuesBild();
    final z = kamera.zoom;
    final welt = kamera.sichtbar(size);
    final sichtbar = szene.sichtbar(welt);
    zuletztGezeichnet = sichtbar.length;
    canvas
      ..save()
      ..translate(kamera.pan.dx, kamera.pan.dy)
      ..scale(z);
    final rahmen = <BoardElement>[];
    // Ebenen mit eigener Deckkraft kommen in eine eigene Schicht.
    String? ebene;
    var schicht = false;
    for (final e in sichtbar) {
      if (e.istGruppe) continue;
      final hier = szene.ebeneVon(e);
      if (hier != ebene) {
        if (schicht) canvas.restore();
        ebene = hier;
        final d = szene.ebenenDeckkraft(hier);
        schicht = d < 1;
        if (schicht) {
          canvas.saveLayer(null, Paint()..color = Color.fromRGBO(0, 0, 0, d));
        }
      }
      if (e.istRahmen && !export) rahmen.add(e);
      // Inhalt eines Rahmens wird an seinen Kanten abgeschnitten.
      final r = szene.rahmenVon(e.id);
      final schnitt = r == null ? null : szene.element(r)?.rechteck;
      if (schnitt != null) {
        canvas
          ..save()
          ..clipRect(schnitt);
      }
      if (e.drehung != 0) {
        final m = e.mitte;
        canvas
          ..save()
          ..translate(m.dx, m.dy)
          ..rotate(e.drehung)
          ..translate(-m.dx, -m.dy);
      }
      _element(canvas, e, z, welt);
      if (e.drehung != 0) canvas.restore();
      if (schnitt != null) canvas.restore();
    }
    if (schicht) canvas.restore();
    canvas.restore();
    // Namen der Rahmen in fester Bildschirmgröße darüber.
    for (final r in rahmen) {
      _rahmenName(canvas, r);
    }
  }

  /// Name über dem Rahmen (STIL.md, 9): Beschriftung in `text-2`, so breit
  /// wie der Rahmen, sonst mit „…“.
  void _rahmenName(Canvas canvas, BoardElement r) {
    final links = kamera.weltZuBild(r.rechteck.topLeft);
    final breite = r.breite * kamera.zoom;
    if (breite < ErryBoard.rahmenNameAbstand * 4) return;
    final name = r.inhalt.trim().isNotEmpty
        ? r.inhalt.trim()
        : (r.papierFormat ?? 'Rahmen');
    final tp = TextPainter(
      text: TextSpan(
        text: name,
        style: ErryText.beschriftung.copyWith(color: farben.text2),
      ),
      textDirection: TextDirection.ltr,
      maxLines: 1,
      ellipsis: '…',
    )..layout(maxWidth: breite);
    tp.paint(
      canvas,
      links - Offset(0, tp.height + ErryBoard.rahmenNameAbstand),
    );
    tp.dispose();
  }

  /// Punkt-Raster (STIL.md, 9): feste Punktgröße, ausgedünnt beim
  /// Herauszoomen.
  void _raster(Canvas canvas, Size size) {
    var schritt = ErryBoard.raster;
    while (schritt * kamera.zoom < ErryBoard.rasterMinAbstand) {
      schritt *= 2;
    }
    final welt = kamera.sichtbar(size);
    final p = Paint()
      ..color = farben.raster
      ..strokeWidth = ErryBoard.rasterPunkt
      ..strokeCap = StrokeCap.round;
    final punkte = <Offset>[];
    final x0 = (welt.left / schritt).floor() * schritt;
    final y0 = (welt.top / schritt).floor() * schritt;
    for (var x = x0; x <= welt.right; x += schritt) {
      for (var y = y0; y <= welt.bottom; y += schritt) {
        punkte.add(kamera.weltZuBild(Offset(x, y)));
      }
    }
    canvas.drawPoints(PointMode.points, punkte, p);
  }

  /// Ein Element mit allem, was der Stil hergibt (STIL.md, 9): Deckkraft,
  /// Schatten, Füllung, Inhalt, Rahmen.
  void _element(Canvas c, BoardElement e, double z, Rect welt) {
    final deckkraft = ElementStil.deckkraftVon(e);
    if (deckkraft <= 0) return;
    final rahmen = ElementStil.rahmenStaerkeVon(e);
    final ebene = deckkraft < 1;
    if (ebene) {
      c.saveLayer(
        e.rechteck.inflate(rahmen + 8),
        Paint()..color = Color.fromRGBO(0, 0, 0, deckkraft),
      );
    }
    final umriss = _umriss(e);
    final fuellung = ElementStil.hatFuellung(e)
        ? ElementStil.fuellungVon(e)
        : null;
    final flaechig =
        fuellung != null ||
        e.art == ElementArt.bild ||
        e.art == ElementArt.pdf ||
        e.art == ElementArt.datei ||
        e.art == ElementArt.link;

    // Schatten ohne Weichzeichner (günstig bei vielen Elementen).
    if (ElementStil.schattenVon(e)) {
      for (final (versatz, alpha) in ErryBoard.schatten) {
        final p = Paint()..color = Color.fromRGBO(0, 0, 0, alpha);
        if (!flaechig) {
          p
            ..style = PaintingStyle.stroke
            ..strokeWidth = math.max(rahmen, 1);
        }
        c.drawPath(umriss.shift(Offset(0, versatz)), p);
      }
    }
    if (fuellung != null) c.drawPath(umriss, Paint()..color = fuellung);

    switch (e.art) {
      case ElementArt.bild:
        _bild(c, e, z);
      case ElementArt.pdf:
        _pdf(c, e, z, welt);
      case ElementArt.text || ElementArt.notiz:
        _textInhalt(c, e, z);
      case ElementArt.datei:
        _datei(c, e, z, umriss);
      case ElementArt.link:
        _link(c, e, z, umriss);
      case ElementArt.form ||
          ElementArt.gruppe ||
          ElementArt.ebene ||
          ElementArt.freihand:
        break;
      case ElementArt.rahmen:
        // Haarlinie, damit das weiße Blatt sich vom Board abhebt.
        if (rahmen <= 0 && !export) {
          c.drawRect(
            e.rechteck,
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1 / z
              ..color = farben.linie,
          );
        }
    }

    // Linien: Enden zeichnen, der Linienzug endet unter Pfeilspitzen.
    var strichPfad = umriss;
    if (ElementStil.istLinie(e) && rahmen > 0) {
      strichPfad = Path()
        ..addPolygon(
          Verbinder.endenMalen(
            c,
            e,
            rahmen,
            ElementStil.rahmenFarbeVon(e, farben),
          ),
          false,
        );
    }
    if (rahmen > 0) {
      final p = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = rahmen
        ..color = ElementStil.rahmenFarbeVon(e, farben);
      if (e.art == ElementArt.freihand) {
        p
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round;
      }
      final stil = ElementStil.rahmenStilVon(e);
      if (stil == 'linie') {
        c.drawPath(strichPfad, p);
      } else {
        final punkt = stil == 'punkt';
        p.strokeCap = punkt ? StrokeCap.round : StrokeCap.butt;
        c.drawPath(
          _muster(
            strichPfad,
            strich: punkt ? 0.001 : rahmen * ErryBoard.strichLaenge,
            luecke: math.max(
              ErryBoard.musterMin,
              rahmen * (punkt ? ErryBoard.punktLuecke : ErryBoard.strichLuecke),
            ),
          ),
          p,
        );
      }
    }
    if (ebene) c.restore();
  }

  /// Umriss eines Elements (Board-Koordinaten).
  static Path _umriss(BoardElement e) {
    final r = e.rechteck;
    if (ElementStil.istLinie(e)) {
      return Path()..addPolygon(Verbinder.punkte(e), false);
    }
    if (e.art == ElementArt.freihand) return Freihand.pfad(Freihand.punkte(e));
    if (e.art == ElementArt.form && e.inhalt == 'ellipse') {
      return Path()..addOval(r);
    }
    final ecken = ElementStil.hatEcken(e) ? ElementStil.eckenVon(e) : 0.0;
    return Path()..addRRect(RRect.fromRectAndRadius(r, Radius.circular(ecken)));
  }

  /// Gestrichelter oder gepunkteter Pfad.
  static Path _muster(
    Path pfad, {
    required double strich,
    required double luecke,
  }) {
    final aus = Path();
    for (final m in pfad.computeMetrics()) {
      var d = 0.0;
      while (d < m.length) {
        aus.addPath(
          m.extractPath(d, math.min(d + strich, m.length)),
          Offset.zero,
        );
        d += strich + luecke;
      }
    }
    return aus;
  }

  /// Bild in der Stufe, die zur Größe auf dem Bildschirm passt; solange es
  /// lädt (oder fehlt), eine ruhige Fläche.
  void _bild(Canvas canvas, BoardElement e, double z) {
    final datei = e.datei;
    final pixel = math.max(e.breite, e.hoehe) * z * pixelDichte;
    final b = datei == null ? null : bilder?.bild(datei, pixel);
    final ecken = ElementStil.eckenVon(e);
    if (ecken > 0) {
      canvas
        ..save()
        ..clipRRect(
          RRect.fromRectAndRadius(e.rechteck, Radius.circular(ecken)),
        );
    }
    if (b == null) {
      canvas.drawRect(e.rechteck, Paint()..color = farben.hover);
    } else {
      canvas.drawImageRect(
        b,
        Rect.fromLTWH(0, 0, b.width.toDouble(), b.height.toDouble()),
        e.rechteck,
        Paint()
          ..filterQuality = FilterQuality.medium
          ..isAntiAlias = true,
      );
    }
    if (ecken > 0) canvas.restore();
  }

  /// PDF-Seite: weißes Papier mit Haarlinie, darauf die Seite (STIL.md, 9).
  void _pdf(Canvas canvas, BoardElement e, double z, Rect welt) {
    final r = e.rechteck;
    canvas.drawRect(r, Paint()..color = ErryBoard.pdfPapier);
    pdfs?.zeichnen(
      canvas,
      e,
      zoom: z,
      pixelDichte: pixelDichte,
      sichtbar: welt,
    );
    canvas.drawRect(
      r,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1 / z
        ..color = farben.linie,
    );
  }

  /// Datei-Karte (STIL.md, 9): oben die Vorschau oder das Formatkürzel,
  /// unten eine Leiste mit Format, Name und Größe.
  void _datei(Canvas c, BoardElement e, double z, Path umriss) {
    final r = e.rechteck;
    c
      ..drawPath(umriss, Paint()..color = farben.karte)
      ..save()
      ..clipPath(umriss);
    final leiste = math.min(ErryBoard.dateiLeiste, r.height * 0.5);
    final oben = Rect.fromLTRB(r.left, r.top, r.right, r.bottom - leiste);
    c.drawRect(oben, Paint()..color = farben.hover);
    final format = ElementStil.formatVon(e);
    // Sehr klein gezoomt: nur Flächen.
    if (z * r.width < 40) {
      c.restore();
      _karteRand(c, umriss, z);
      return;
    }
    final datei = e.datei;
    final innen = oben.deflate(ErryBoard.dateiRand);
    final pixel = math.max(innen.width, innen.height) * z * pixelDichte;
    final b = datei == null || innen.isEmpty
        ? null
        : vorschauen?.bild(datei, pixel);
    if (b != null) {
      final quelle = Rect.fromLTWH(
        0,
        0,
        b.width.toDouble(),
        b.height.toDouble(),
      );
      final f = math.min(
        innen.width / quelle.width,
        innen.height / quelle.height,
      );
      final ziel = Rect.fromCenter(
        center: innen.center,
        width: quelle.width * f,
        height: quelle.height * f,
      );
      c.drawImageRect(
        b,
        quelle,
        ziel,
        Paint()
          ..filterQuality = FilterQuality.medium
          ..isAntiAlias = true,
      );
    } else if (!innen.isEmpty) {
      final tp = texte.holen(
        format,
        ErryText.oberflaecheAktiv.copyWith(
          fontSize: ErryBoard.dateiFormat,
          color: farben.text3,
        ),
        innen.width,
        ausrichtung: TextAlign.center,
        zeilen: 1,
      );
      tp.paint(c, Offset(innen.left, innen.center.dy - tp.height / 2));
    }
    // Leiste: Schild mit Format, daneben Name und Größe.
    final unten = Rect.fromLTRB(r.left, r.bottom - leiste, r.right, r.bottom);
    c.drawLine(
      unten.topLeft,
      unten.topRight,
      Paint()
        ..color = farben.linie
        ..strokeWidth = 1 / z,
    );
    const rand = ErryBoard.dateiRand;
    final schildText = texte.holen(
      format,
      ErryText.klein.copyWith(color: farben.text2),
      40,
      ausrichtung: TextAlign.center,
      zeilen: 1,
    );
    final schild = Rect.fromCenter(
      center: Offset(unten.left + rand + 22, unten.center.dy),
      width: 44,
      height: schildText.height + 6,
    );
    c.drawRRect(
      RRect.fromRectAndRadius(schild, const Radius.circular(ErryRadius.s)),
      Paint()..color = farben.hover,
    );
    schildText.paint(
      c,
      Offset(schild.left + 2, schild.center.dy - schildText.height / 2),
    );
    final textLinks = schild.right + 10;
    final breite = unten.right - rand - textLinks;
    if (breite > 10) {
      final name = texte.holen(
        e.inhalt.isEmpty ? 'Datei' : e.inhalt,
        ErryText.oberflaecheAktiv.copyWith(color: farben.text1),
        breite,
        zeilen: 1,
      );
      final groesse = ElementStil.dateiZeileVon(e);
      final zweite = groesse.isEmpty
          ? null
          : texte.holen(
              groesse,
              ErryText.klein.copyWith(color: farben.text3),
              breite,
              zeilen: 1,
            );
      final hoehe = name.height + (zweite?.height ?? 0);
      var y = unten.center.dy - hoehe / 2;
      name.paint(c, Offset(textLinks, y));
      y += name.height;
      zweite?.paint(c, Offset(textLinks, y));
    }
    c.restore();
    _karteRand(c, umriss, z);
  }

  /// Link-Karte (STIL.md, 9): oben das Vorschaubild der Seite (füllend
  /// beschnitten) oder die Adresse, unten Titel und Adresse.
  void _link(Canvas c, BoardElement e, double z, Path umriss) {
    final r = e.rechteck;
    c
      ..drawPath(umriss, Paint()..color = farben.karte)
      ..save()
      ..clipPath(umriss);
    final leiste = math.min(ErryBoard.linkLeiste, r.height * 0.6);
    final oben = Rect.fromLTRB(r.left, r.top, r.right, r.bottom - leiste);
    c.drawRect(oben, Paint()..color = farben.hover);
    if (z * r.width < 40) {
      c.restore();
      _karteRand(c, umriss, z);
      return;
    }
    final adresse = ElementStil.adresseVon(e);
    final titel = ElementStil.titelVon(e);
    final datei = e.datei;
    final pixel = math.max(oben.width, oben.height) * z * pixelDichte;
    final b = datei == null || oben.isEmpty ? null : bilder?.bild(datei, pixel);
    if (b != null) {
      // Füllend: die kürzere Seite passt, der Rest wird mittig beschnitten.
      final f = math.max(oben.width / b.width, oben.height / b.height);
      final w = oben.width / f;
      final h = oben.height / f;
      c.drawImageRect(
        b,
        Rect.fromLTWH((b.width - w) / 2, (b.height - h) / 2, w, h),
        oben,
        Paint()
          ..filterQuality = FilterQuality.medium
          ..isAntiAlias = true,
      );
    } else if (!oben.isEmpty) {
      final innen = oben.deflate(ErryBoard.dateiRand);
      final tp = texte.holen(
        adresse,
        ErryText.oberflaecheAktiv.copyWith(
          fontSize: ErryBoard.linkAdresse,
          color: farben.text3,
        ),
        math.max(innen.width, 1),
        ausrichtung: TextAlign.center,
        zeilen: 1,
      );
      tp.paint(c, Offset(innen.left, innen.center.dy - tp.height / 2));
    }
    final unten = Rect.fromLTRB(r.left, r.bottom - leiste, r.right, r.bottom);
    c.drawLine(
      unten.topLeft,
      unten.topRight,
      Paint()
        ..color = farben.linie
        ..strokeWidth = 1 / z,
    );
    final innen = unten.deflate(ErryBoard.dateiRand);
    if (innen.width > 10) {
      final kopf = texte.holen(
        titel.isEmpty ? e.inhalt.trim() : titel,
        ErryText.oberflaecheAktiv.copyWith(color: farben.text1),
        innen.width,
        zeilen: 2,
      );
      final fuss = titel.isEmpty
          ? null
          : texte.holen(
              adresse,
              ErryText.klein.copyWith(color: farben.text3),
              innen.width,
              zeilen: 1,
            );
      final hoehe = kopf.height + (fuss?.height ?? 0);
      var y = innen.center.dy - hoehe / 2;
      kopf.paint(c, Offset(innen.left, y));
      y += kopf.height;
      fuss?.paint(c, Offset(innen.left, y));
    }
    c.restore();
    _karteRand(c, umriss, z);
  }

  /// Haarlinie um Karten (unabhängig vom einstellbaren Rahmen).
  void _karteRand(Canvas c, Path umriss, double z) => c.drawPath(
    umriss,
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1 / z
      ..color = farben.linie,
  );

  /// Text von Text und Notiz, ausgerichtet wie eingestellt.
  void _textInhalt(Canvas canvas, BoardElement e, double z) {
    if (e.inhalt.isEmpty || e.id == ohneText) return;
    final stil = elementSchrift(e, farben);
    final bereich = textBereich(e);
    if (bereich.width <= 0 || bereich.height <= 0) return;
    if (stil.fontSize! * z < 3) {
      _textBalken(canvas, bereich, stil.fontSize!, stil.color!);
      return;
    }
    final tp = texte.holen(
      e.inhalt,
      stil,
      bereich.width,
      ausrichtung: ElementStil.textAusrichtung(e),
    );
    final frei = bereich.height - tp.height;
    final y = frei > 0 ? frei * ElementStil.vertikalFaktor(e) : 0.0;
    final notiz = e.art == ElementArt.notiz;
    if (notiz) {
      canvas
        ..save()
        ..clipRect(bereich);
    }
    tp.paint(canvas, bereich.topLeft.translate(0, y));
    if (notiz) canvas.restore();
  }

  /// Sehr klein gezoomter Text: graue Balken statt Buchstaben (spart
  /// Rechenzeit und sieht ruhiger aus).
  void _textBalken(Canvas canvas, Rect r, double groesse, Color farbe) {
    final p = Paint()..color = farbe.withValues(alpha: 0.18);
    final zeile = groesse * 1.4;
    for (
      var y = r.top;
      y + groesse <= r.bottom && y < r.top + zeile * 6;
      y += zeile
    ) {
      canvas.drawRect(
        Rect.fromLTWH(r.left, y + groesse * 0.2, r.width * 0.85, groesse * 0.6),
        p,
      );
    }
  }

  @override
  bool shouldRepaint(BoardMaler alt) =>
      alt.szene != szene ||
      alt.farben != farben ||
      alt.raster != raster ||
      alt.ohneText != ohneText ||
      alt.bilder != bilder ||
      alt.pdfs != pdfs ||
      alt.vorschauen != vorschauen ||
      alt.pixelDichte != pixelDichte ||
      alt._stand != _stand;

  /// Stand der Szene beim Erzeugen; ändert er sich, wird neu gezeichnet.
  final int _stand;
}
