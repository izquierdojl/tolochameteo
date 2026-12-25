const repositorioReleases = 'https://github.com/izquierdojl/tolochameteo';
const nombreApkRelease = 'tolochameteo.apk';

class ApkRelease {
  const ApkRelease({
    required this.url,
    required this.tamanoBytes,
    required this.sha256,
  });

  final Uri url;
  final int tamanoBytes;
  final String sha256;
}

class VersionRelease {
  const VersionRelease({required this.version, required this.pagina, this.apk});

  final String version;
  final Uri pagina;
  final ApkRelease? apk;

  String get etiqueta => 'v$version';

  static VersionRelease? desdeJson(Object? json) {
    if (json is! Map) return null;
    if (json['draft'] == true || json['prerelease'] == true) return null;
    final etiqueta = json['tag_name'];
    if (etiqueta is! String) return null;
    final partes = _partes(etiqueta);
    final pagina = _urlOficial(json['html_url'], '/releases/');
    if (partes == null || pagina == null) return null;
    return VersionRelease(
      version: partes.join('.'),
      pagina: pagina,
      apk: _leerApk(json['assets']),
    );
  }

  static ApkRelease? _leerApk(Object? assets) {
    if (assets is! List) return null;
    for (final asset in assets) {
      if (asset is! Map || asset['name'] != nombreApkRelease) continue;
      final url = _urlOficial(
        asset['browser_download_url'],
        '/releases/download/',
      );
      final tamano = asset['size'];
      final digest = asset['digest'];
      if (url == null || tamano is! int || tamano <= 0 || digest is! String) {
        return null;
      }
      final huella = RegExp(r'^sha256:([0-9a-f]{64})$')
          .firstMatch(digest.trim().toLowerCase())
          ?.group(1);
      if (huella == null) return null;
      return ApkRelease(url: url, tamanoBytes: tamano, sha256: huella);
    }
    return null;
  }

  static Uri? _urlOficial(Object? valor, String ruta) {
    if (valor is! String) return null;
    final uri = Uri.tryParse(valor);
    if (uri == null || !'$uri'.startsWith('$repositorioReleases$ruta')) {
      return null;
    }
    return uri;
  }

  Map<String, Object?> aJson() => {
    'tag_name': etiqueta,
    'html_url': '$pagina',
    'assets': [
      if (apk case final apk?)
        {
          'name': nombreApkRelease,
          'browser_download_url': '${apk.url}',
          'size': apk.tamanoBytes,
          'digest': 'sha256:${apk.sha256}',
        },
    ],
  };
}

bool esVersionMayor(String candidata, String instalada) {
  final a = _partes(candidata);
  final b = _partes(instalada);
  if (a == null || b == null) return false;
  for (var i = 0; i < 3; i++) {
    if (a[i] != b[i]) return a[i] > b[i];
  }
  return false;
}

List<int>? _partes(String version) {
  final coincidencia = RegExp(r'^v?(\d{1,9})\.(\d{1,9})\.(\d{1,9})(?:\+.*)?$')
      .firstMatch(version.trim());
  if (coincidencia == null) return null;
  return [for (var i = 1; i <= 3; i++) int.parse(coincidencia.group(i)!)];
}
