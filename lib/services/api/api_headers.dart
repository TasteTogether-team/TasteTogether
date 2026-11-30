
import 'package:tastetogether/services/api/token_storage.dart';

class ApiHeaders {
  static Map<String, String> headerWithContentTypeJsonOnly() {
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
  }

  static Map<String, String> headerWithAndContentTypeJson({
    bool includeAuth = true,
    String? token,
  }) {
    final headers = headerWithContentTypeJsonOnly();

    if (includeAuth) {
      final savedToken = token ?? TokenStorage.token;

      if (savedToken != null && savedToken.isNotEmpty) {
        headers['Authorization'] = 'Bearer $savedToken';
      }
    }

    return headers;
  }

  static Map<String, String> build({String? token}) {
    return headerWithAndContentTypeJson(
      includeAuth: token != null,
      token: token,
    );
  }
}
