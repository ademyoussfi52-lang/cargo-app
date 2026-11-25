// Responsable : Dev B (Mouhamed Ali)
// Lecture d'une adresse web sur Android / iOS / ordinateur (client HTTP intégré à Dart,
// sans dépendance en plus dans pubspec.yaml).
import 'dart:convert';
import 'dart:io';

const _delai = Duration(seconds: 8);

Future<String> lireUrlParDefaut(Uri uri) async {
  final client = HttpClient()
    ..connectionTimeout = _delai
    ..userAgent = "CarGo (projet etudiant SUP'COM)";
  try {
    final reponse = await (await client.getUrl(uri)).close().timeout(_delai);
    final corps = await reponse.transform(utf8.decoder).join().timeout(_delai);
    if (reponse.statusCode != HttpStatus.ok) {
      throw HttpException('HTTP ${reponse.statusCode}', uri: uri);
    }
    return corps;
  } finally {
    client.close(force: true);
  }
}
