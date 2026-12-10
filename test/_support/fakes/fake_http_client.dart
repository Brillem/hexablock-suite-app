import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

/// Snapshot of an outbound HTTP request captured by [FakeHttpClient].
final class RecordedHttpRequest {
  const RecordedHttpRequest({
    required this.method,
    required this.uri,
    required this.headers,
    required this.body,
  });

  final String method;
  final Uri uri;
  final Map<String, String> headers;
  final String body;
}

/// Deterministic in-memory [http.BaseClient] double for testing [HttpApiClient].
final class FakeHttpClient extends http.BaseClient {
  final List<RecordedHttpRequest> _recordedRequests = <RecordedHttpRequest>[];

  int _statusCode = 200;
  String _responseBody = '{}';
  Map<String, String> _responseHeaders = const <String, String>{
    'content-type': 'application/json; charset=utf-8',
  };
  Object? _errorToThrow;
  bool _hangIndefinitely = false;

  /// Read-only list of requests sent through this client in chronological order.
  List<RecordedHttpRequest> get recordedRequests =>
      List<RecordedHttpRequest>.unmodifiable(_recordedRequests);

  /// Convenience accessor for the most recent request.
  RecordedHttpRequest get lastRequest => _recordedRequests.last;

  /// Configures the next response returned by [send].
  void respondWith({
    required int statusCode,
    String body = '',
    Map<String, String> headers = const <String, String>{
      'content-type': 'application/json; charset=utf-8',
    },
  }) {
    _statusCode = statusCode;
    _responseBody = body;
    _responseHeaders = headers;
    _errorToThrow = null;
    _hangIndefinitely = false;
  }

  /// Configures [send] to fail immediately with [error].
  void failWith(Object error) {
    _errorToThrow = error;
    _hangIndefinitely = false;
  }

  /// Configures [send] to never complete so request timeout handling triggers.
  void hangWithoutResponding() {
    _hangIndefinitely = true;
    _errorToThrow = null;
  }

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final bodyBytes = await request.finalize().toBytes();
    _recordedRequests.add(
      RecordedHttpRequest(
        method: request.method,
        uri: request.url,
        headers: Map<String, String>.unmodifiable(request.headers),
        body: utf8.decode(bodyBytes),
      ),
    );

    if (_errorToThrow != null) {
      throw _errorToThrow!;
    }

    if (_hangIndefinitely) {
      return Completer<http.StreamedResponse>().future;
    }

    final encodedBody = utf8.encode(_responseBody);
    return http.StreamedResponse(
      Stream<List<int>>.value(encodedBody),
      _statusCode,
      contentLength: encodedBody.length,
      headers: _responseHeaders,
      request: request,
    );
  }
}
