import 'dart:convert';

/// Configuration for Wasil API access. Public reference reads may omit a
/// bearer token; write endpoints must use a short-lived server-issued token.
class WasilApiConfig {
  WasilApiConfig({
    required this.baseUri,
    this.bearerToken = '',
    this.allowInsecureLocalhost = false,
    this.timeout = const Duration(seconds: 30),
  }) {
    final isLocalhost = baseUri.host == 'localhost' ||
        baseUri.host == '127.0.0.1' ||
        baseUri.host == '::1';
    if (baseUri.scheme != 'https' &&
        !(allowInsecureLocalhost && baseUri.scheme == 'http' && isLocalhost)) {
      throw ArgumentError('Wasil API must use HTTPS; HTTP is allowed for localhost tests only.');
    }
    if (!baseUri.path.endsWith('/')) {
      throw ArgumentError('Wasil API baseUri must end with a slash.');
    }
  }

  final Uri baseUri;
  final String bearerToken;
  final bool allowInsecureLocalhost;
  final Duration timeout;
}
