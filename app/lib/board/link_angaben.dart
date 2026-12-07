import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

/// Was eine Webseite über sich sagt (Open Graph, PHASE-3.md, Schritt 2):
/// Titel, Beschreibung, Vorschaubild. Erry holt das selbst von der Seite,
/// ohne fremden Dienst.
class LinkAngaben {
  const LinkAngaben({this.titel = '', this.beschreibung = '', this.bild});

  final String titel;
  final String beschreibung;

  /// Adresse des Vorschaubilds (schon absolut).
  final Uri? bild;

  /// Ein einzelner Link im Text (http oder https), sonst null. Text mit
  /// mehr als dem Link (Sätze, mehrere Zeilen) ist kein Link.
  static Uri? linkAus(String text) {
    final t = text.trim();
    if (t.isEmpty || t.contains(RegExp(r'\s'))) return null;
    final u = Uri.tryParse(t);
    if (u == null || !(u.isScheme('http') || u.isScheme('https'))) {
      return null;
    }
    return u.host.contains('.') ? u : null;
  }

  /// Liest die Angaben aus dem HTML; [basis] macht relative Bildadressen
  /// absolut. Die ganze Seite wird durchsucht: Manche Seiten (Pinterest)
  /// schreiben die Angaben erst hinter den Kopf.
  static LinkAngaben ausHtml(String html, Uri basis) {
    final kopf = html;
    final werte = <String, String>{};
    for (final m in RegExp(
      r'<meta\b[^>]*>',
      caseSensitive: false,
    ).allMatches(kopf)) {
      final a = _attribute(m.group(0)!);
      final schluessel = (a['property'] ?? a['name'] ?? a['itemprop'])
          ?.toLowerCase();
      final inhalt = a['content'];
      if (schluessel == null || inhalt == null || inhalt.trim().isEmpty) {
        continue;
      }
      werte.putIfAbsent(schluessel, () => _entitaeten(inhalt).trim());
    }
    String erster(List<String> s) => s
        .map((k) => werte[k])
        .firstWhere((v) => v != null && v.isNotEmpty, orElse: () => '')!;
    var titel = erster(['og:title', 'twitter:title']);
    if (titel.isEmpty) {
      final m = RegExp(
        r'<title[^>]*>([\s\S]*?)</title>',
        caseSensitive: false,
      ).firstMatch(kopf);
      titel = m == null ? '' : _entitaeten(m.group(1)!).trim();
    }
    final bild = erster([
      'og:image:secure_url',
      'og:image',
      'og:image:url',
      'twitter:image',
      'twitter:image:src',
      'image',
    ]);
    Uri? bildUri;
    if (bild.isNotEmpty) {
      final u = Uri.tryParse(bild);
      if (u != null) {
        final absolut = basis.resolveUri(u);
        if (absolut.isScheme('http') || absolut.isScheme('https')) {
          bildUri = absolut;
        }
      }
    }
    return LinkAngaben(
      titel: titel.replaceAll(RegExp(r'\s+'), ' '),
      beschreibung: erster([
        'og:description',
        'twitter:description',
        'description',
      ]).replaceAll(RegExp(r'\s+'), ' '),
      bild: bildUri,
    );
  }

  static Map<String, String> _attribute(String tag) => {
    for (final m in RegExp(
      r'''([a-zA-Z_:.-]+)\s*=\s*(?:"([^"]*)"|'([^']*)'|([^\s"'>]+))''',
    ).allMatches(tag))
      m.group(1)!.toLowerCase(): m.group(2) ?? m.group(3) ?? m.group(4) ?? '',
  };

  static String _entitaeten(String s) => s.replaceAllMapped(
    RegExp(r'&(#x[0-9a-fA-F]+|#[0-9]+|amp|lt|gt|quot|apos|nbsp);'),
    (m) {
      final n = m.group(1)!;
      if (n.startsWith('#x')) {
        return String.fromCharCode(int.parse(n.substring(2), radix: 16));
      }
      if (n.startsWith('#')) {
        return String.fromCharCode(int.parse(n.substring(1)));
      }
      return const {
        'amp': '&',
        'lt': '<',
        'gt': '>',
        'quot': '"',
        'apos': "'",
        'nbsp': ' ',
      }[n]!;
    },
  );
}

/// Holt Seiten und Bilder aus dem Netz, mit Zeitlimit und Größenlimit.
class LinkHoler {
  LinkHoler();

  /// Wie ein gewöhnlicher Browser, sonst liefern manche Seiten nichts.
  static const _kennung =
      'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 '
      '(KHTML, like Gecko) Version/18.0 Safari/605.1.15';
  static const _zeit = Duration(seconds: 15);

  final _client = HttpClient()
    ..connectionTimeout = const Duration(seconds: 10)
    ..userAgent = _kennung;

  /// Angaben zur Seite; null, wenn sie nicht erreichbar war (offline).
  /// Leere Angaben, wenn sie erreichbar war, aber nichts verrät.
  Future<LinkAngaben?> angaben(Uri seite) async {
    final r = await _laden(seite, 2 << 20, html: true);
    if (r == null) return null;
    final (bytes, typ, ende) = r;
    if (!(typ?.mimeType.contains('html') ?? true)) {
      return const LinkAngaben();
    }
    final text = typ?.charset?.toLowerCase() == 'iso-8859-1'
        ? latin1.decode(bytes)
        : utf8.decode(bytes, allowMalformed: true);
    var a = LinkAngaben.ausHtml(text, ende);
    // YouTube zeigt in der EU erst eine Einwilligungsseite; die eigene
    // oEmbed-Schnittstelle von YouTube liefert Titel und Bild trotzdem.
    if (_youtube(seite) && (a.bild == null || a.titel.isEmpty)) {
      a = await _youtubeAngaben(seite) ?? a;
    }
    return a;
  }

  /// Bild höchstens 8 MB; null bei Fehler.
  Future<Uint8List?> bild(Uri adresse) async =>
      (await _laden(adresse, 8 << 20))?.$1;

  void schliessen() => _client.close(force: true);

  static bool _youtube(Uri u) =>
      u.host.endsWith('youtube.com') || u.host == 'youtu.be';

  Future<LinkAngaben?> _youtubeAngaben(Uri seite) async {
    final r = await _laden(
      Uri.https('www.youtube.com', '/oembed', {
        'url': seite.toString(),
        'format': 'json',
      }),
      1 << 20,
    );
    if (r == null) return null;
    try {
      final j = jsonDecode(utf8.decode(r.$1)) as Map<String, Object?>;
      final bild = j['thumbnail_url'] as String?;
      return LinkAngaben(
        titel: j['title'] as String? ?? '',
        beschreibung: j['author_name'] as String? ?? '',
        bild: bild == null ? null : Uri.tryParse(bild),
      );
    } on Object {
      return null;
    }
  }

  /// Bytes (höchstens [grenze]), Inhaltstyp und Adresse nach
  /// Weiterleitungen; null bei Fehler.
  Future<(Uint8List, ContentType?, Uri)?> _laden(
    Uri adresse,
    int grenze, {
    bool html = false,
  }) async {
    try {
      final anfrage = await _client.getUrl(adresse).timeout(_zeit);
      anfrage.headers
        ..set(
          HttpHeaders.acceptHeader,
          html
              ? 'text/html,application/xhtml+xml,*/*;q=0.8'
              : 'image/*,*/*;q=0.8',
        )
        ..set(HttpHeaders.acceptLanguageHeader, 'de-DE,de;q=0.9,en;q=0.8');
      final antwort = await anfrage.close().timeout(_zeit);
      if (antwort.statusCode >= 400) {
        await antwort.drain<void>();
        return null;
      }
      final teile = BytesBuilder(copy: false);
      await for (final stueck in antwort.timeout(_zeit)) {
        teile.add(stueck);
        if (teile.length > grenze) break;
      }
      final ende = antwort.redirects.isEmpty
          ? adresse
          : adresse.resolveUri(antwort.redirects.last.location);
      return (teile.takeBytes(), antwort.headers.contentType, ende);
    } on Object {
      return null;
    }
  }
}
