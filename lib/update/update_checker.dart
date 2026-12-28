import 'dart:convert';

import 'package:http/http.dart' as http;

/// Página de releases do projeto; abre no navegador quando há versão nova.
const releasesUrl =
    'https://github.com/chiangctech3d/taiwanese_keyboard/releases';

const _latestApi =
    'https://api.github.com/repos/chiangctech3d/taiwanese_keyboard/releases/latest';

/// Página do app na Microsoft Store; abre no app da Store.
const storeUrl = 'ms-windows-store://pdp/?productid=9N82CD435GDR';

// Catálogo público da Store; a versão publicada vem no nome do pacote.
const _storeApi =
    'https://displaycatalog.mp.microsoft.com/v7.0/products/9N82CD435GDR'
    '?market=US&languages=en-US';

sealed class UpdateResult {
  const UpdateResult();
}

class UpToDate extends UpdateResult {
  const UpToDate();
}

class UpdateAvailable extends UpdateResult {
  const UpdateAvailable({required this.version, required this.url});

  final String version;
  final String url;
}

class UpdateCheckFailed extends UpdateResult {
  const UpdateCheckFailed();
}

/// `true` se [version] é mais nova que [than]. Aceita `v` na frente e
/// ignora o sufixo de build (`0.2.0+1`).
bool isNewer(String version, {required String than}) {
  final a = _parse(version);
  final b = _parse(than);
  for (var i = 0; i < 3; i++) {
    if (a[i] != b[i]) return a[i] > b[i];
  }
  return false;
}

List<int> _parse(String v) {
  final core = v.replaceFirst(RegExp(r'^v'), '').split('+').first;
  final parts = core.split('.').map((p) => int.tryParse(p) ?? 0).toList();
  while (parts.length < 3) {
    parts.add(0);
  }
  return parts;
}

/// Versão e link da última release do GitHub.
(String, String) _fromGithub(String body) {
  final json = jsonDecode(body) as Map<String, dynamic>;
  final tag = json['tag_name'] as String;
  return (
    tag.replaceFirst(RegExp(r'^v'), ''),
    json['html_url'] as String? ?? releasesUrl,
  );
}

/// Maior versão entre os pacotes publicados na Store
/// (`Nome_1.2.3.0_x64__id` -> `1.2.3`).
(String, String) _fromStore(String body) {
  final versions = RegExp(
    r'"PackageFullName":"[^_"]+_(\d+\.\d+\.\d+)\.\d+_',
  ).allMatches(body).map((m) => m[1]!);
  return (versions.reduce((a, b) => isNewer(b, than: a) ? b : a), storeUrl);
}

/// Consulta a última versão publicada (GitHub no Mac, Microsoft Store no
/// Windows) e compara com a instalada.
class UpdateChecker {
  UpdateChecker({required this.currentVersion, http.Client? client})
    : _client = client ?? http.Client(),
      _api = _latestApi,
      _latest = _fromGithub;

  UpdateChecker.store({required this.currentVersion, http.Client? client})
    : _client = client ?? http.Client(),
      _api = _storeApi,
      _latest = _fromStore;

  final String currentVersion;
  final http.Client _client;
  final String _api;

  /// Da resposta da API para (versão, link).
  final (String, String) Function(String body) _latest;

  Future<UpdateResult> check() async {
    try {
      final response = await _client
          .get(
            Uri.parse(_api),
            headers: {
              'Accept': 'application/vnd.github+json',
              'User-Agent': 'teclado-taiwanes/$currentVersion',
            },
          )
          .timeout(const Duration(seconds: 10));
      if (response.statusCode != 200) return const UpdateCheckFailed();
      final (version, url) = _latest(response.body);
      return isNewer(version, than: currentVersion)
          ? UpdateAvailable(version: version, url: url)
          : const UpToDate();
    } catch (_) {
      return const UpdateCheckFailed();
    }
  }
}
