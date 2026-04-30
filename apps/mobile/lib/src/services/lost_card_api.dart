import 'dart:convert';

import 'package:card_finder_domain/card_finder_domain.dart';
import 'package:http/http.dart' as http;

import '../config/app_config.dart';

class LostCardApi {
  LostCardApi({
    http.Client? client,
    String baseUrl = AppConfig.apiBaseUrl,
  })  : _client = client ?? http.Client(),
        _baseUrl = baseUrl.trim();

  final http.Client _client;
  final String _baseUrl;
  static const _requestTimeout = Duration(seconds: 8);

  void close() {
    _client.close();
  }

  Future<List<RegisteredCard>> listRegisteredCards() async {
    final response = await _send(
      _client.get(
        _baseUri.resolve('/v1/cards'),
        headers: _jsonHeaders,
      ),
    );

    if (response.statusCode != 200) {
      throw ApiException.fromResponse(response);
    }

    return _decodeList(response.body)
        .map((item) => RegisteredCard.fromJson(item))
        .toList(growable: false);
  }

  Future<RegisteredCard> createRegisteredCard(
    RegisteredCardDraft draft,
  ) async {
    final response = await _send(
      _client.post(
        _baseUri.resolve('/v1/cards'),
        headers: _jsonHeaders,
        body: jsonEncode(draft.toJson()),
      ),
    );

    if (response.statusCode != 201) {
      throw ApiException.fromResponse(response);
    }

    return RegisteredCard.fromJson(_decodeObject(response.body));
  }

  Future<void> deleteRegisteredCard(String cardId) async {
    final response = await _send(
      _client.delete(
        _baseUri.resolve('/v1/cards/$cardId'),
        headers: _jsonHeaders,
      ),
    );

    if (response.statusCode != 204) {
      throw ApiException.fromResponse(response);
    }
  }

  Future<LostCardReport> createFoundCardReport(
    LostCardReportDraft draft,
  ) async {
    final response = await _send(
      _client.post(
        _baseUri.resolve('/v1/found-card-reports'),
        headers: _jsonHeaders,
        body: jsonEncode(draft.toJson()),
      ),
    );

    if (response.statusCode != 201) {
      throw ApiException.fromResponse(response);
    }

    return LostCardReport.fromJson(_decodeObject(response.body));
  }

  Future<List<LostCardReport>> listFoundCardReports() async {
    final response = await _send(
      _client.get(
        _baseUri.resolve('/v1/found-card-reports'),
        headers: _jsonHeaders,
      ),
    );

    if (response.statusCode != 200) {
      throw ApiException.fromResponse(response);
    }

    return _decodeList(response.body)
        .map((item) => LostCardReport.fromJson(item))
        .toList(growable: false);
  }

  Future<List<AlertNotification>> listAlertNotifications() async {
    final response = await _send(
      _client.get(
        _baseUri.resolve('/v1/notifications'),
        headers: _jsonHeaders,
      ),
    );

    if (response.statusCode != 200) {
      throw ApiException.fromResponse(response);
    }

    return _decodeList(response.body)
        .map((item) => AlertNotification.fromJson(item))
        .toList(growable: false);
  }

  Future<ReverseGeocodeResult> reverseGeocode({
    required double latitude,
    required double longitude,
  }) async {
    final response = await _send(
      _client.get(
        _baseUri.resolve('/v1/maps/reverse-geocode').replace(
          queryParameters: {
            'latitude': latitude.toString(),
            'longitude': longitude.toString(),
          },
        ),
        headers: _jsonHeaders,
      ),
    );

    if (response.statusCode != 200) {
      throw ApiException.fromResponse(response);
    }

    return ReverseGeocodeResult.fromJson(_decodeObject(response.body));
  }

  Map<String, Object?> _decodeObject(String body) {
    return Map<String, Object?>.from(jsonDecode(body) as Map);
  }

  Future<http.Response> _send(Future<http.Response> request) async {
    try {
      return await request.timeout(
        _requestTimeout,
        onTimeout: () {
          throw const ApiException('서버 응답이 지연되고 있습니다. 잠시 후 다시 시도해 주세요.');
        },
      );
    } on ApiException {
      rethrow;
    } catch (_) {
      throw const ApiException('서버에 연결할 수 없습니다. 서버 주소와 네트워크를 확인해 주세요.');
    }
  }

  Uri get _baseUri {
    if (_baseUrl.isEmpty) {
      throw const ApiException(
        '서버 주소가 설정되지 않았습니다. npm run mobile:run으로 실행하거나 '
        'flutter run --dart-define-from-file=env/mobile.local.json을 사용해 주세요.',
      );
    }

    final uri = Uri.tryParse(_baseUrl);
    if (uri == null || !uri.hasScheme || !uri.hasAuthority) {
      throw const ApiException(
        '서버 주소 형식이 올바르지 않습니다. 예: http://192.168.0.10:4000',
      );
    }

    return uri;
  }

  List<Map<String, Object?>> _decodeList(String body) {
    final decoded = jsonDecode(body) as List<dynamic>;
    return decoded
        .map((item) => Map<String, Object?>.from(item as Map))
        .toList(growable: false);
  }

  static const _jsonHeaders = {
    'content-type': 'application/json',
    'accept': 'application/json',
  };
}

class ReverseGeocodeResult {
  const ReverseGeocodeResult({
    required this.address,
    this.roadAddress,
    this.jibunAddress,
  });

  final String address;
  final String? roadAddress;
  final String? jibunAddress;

  factory ReverseGeocodeResult.fromJson(Map<String, Object?> json) {
    return ReverseGeocodeResult(
      address: json['address'] as String,
      roadAddress: json['roadAddress'] as String?,
      jibunAddress: json['jibunAddress'] as String?,
    );
  }
}

class ApiException implements Exception {
  const ApiException(this.message);

  final String message;

  factory ApiException.fromResponse(http.Response response) {
    try {
      final body = Map<String, Object?>.from(jsonDecode(response.body) as Map);
      return ApiException(body['message'] as String? ?? '요청에 실패했습니다.');
    } catch (_) {
      return ApiException('요청에 실패했습니다. (${response.statusCode})');
    }
  }
}
