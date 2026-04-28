import 'dart:convert';

import 'package:card_finder_domain/card_finder_domain.dart';
import 'package:http/http.dart' as http;

import '../config/app_config.dart';

class LostCardApi {
  LostCardApi({
    http.Client? client,
    String baseUrl = AppConfig.apiBaseUrl,
  })  : _client = client ?? http.Client(),
        _baseUri = Uri.parse(baseUrl);

  final http.Client _client;
  final Uri _baseUri;

  void close() {
    _client.close();
  }

  Future<LostCardReport> createLostCardReport(
    LostCardReportDraft draft,
  ) async {
    final response = await _client.post(
      _baseUri.resolve('/v1/lost-cards'),
      headers: _jsonHeaders,
      body: jsonEncode(draft.toJson()),
    );

    if (response.statusCode != 201) {
      throw ApiException.fromResponse(response);
    }

    return LostCardReport.fromJson(_decodeObject(response.body));
  }

  Future<AlertSubscription> createAlertSubscription(
    AlertSubscriptionDraft draft,
  ) async {
    final response = await _client.post(
      _baseUri.resolve('/v1/alert-subscriptions'),
      headers: _jsonHeaders,
      body: jsonEncode(draft.toJson()),
    );

    if (response.statusCode != 201) {
      throw ApiException.fromResponse(response);
    }

    return AlertSubscription.fromJson(_decodeObject(response.body));
  }

  Map<String, Object?> _decodeObject(String body) {
    return jsonDecode(body) as Map<String, Object?>;
  }

  static const _jsonHeaders = {
    'content-type': 'application/json',
    'accept': 'application/json',
  };
}

class ApiException implements Exception {
  const ApiException(this.message);

  final String message;

  factory ApiException.fromResponse(http.Response response) {
    try {
      final body = jsonDecode(response.body) as Map<String, Object?>;
      return ApiException(body['message'] as String? ?? '요청에 실패했습니다.');
    } catch (_) {
      return ApiException('요청에 실패했습니다. (${response.statusCode})');
    }
  }
}
