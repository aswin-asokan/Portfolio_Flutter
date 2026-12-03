import 'dart:async';
import 'dart:convert';
import 'dart:io';

/// Configurable HTTP stub response used by [TestHttpOverrides].
class MockHttpStub {
  const MockHttpStub({
    required this.statusCode,
    required this.bodyBytes,
    this.contentType = 'application/octet-stream',
  });

  factory MockHttpStub.json(Object? jsonBody, {int statusCode = 200}) {
    return MockHttpStub(
      statusCode: statusCode,
      bodyBytes: utf8.encode(jsonEncode(jsonBody)),
      contentType: 'application/json; charset=utf-8',
    );
  }

  factory MockHttpStub.png({int statusCode = 200}) {
    return MockHttpStub(
      statusCode: statusCode,
      bodyBytes: transparentPngBytes,
      contentType: 'image/png',
    );
  }

  final int statusCode;
  final List<int> bodyBytes;
  final String contentType;

  static const List<int> transparentPngBytes = [
    0x89,
    0x50,
    0x4E,
    0x47,
    0x0D,
    0x0A,
    0x1A,
    0x0A,
    0x00,
    0x00,
    0x00,
    0x0D,
    0x49,
    0x48,
    0x44,
    0x52,
    0x00,
    0x00,
    0x00,
    0x01,
    0x00,
    0x00,
    0x00,
    0x01,
    0x08,
    0x06,
    0x00,
    0x00,
    0x00,
    0x1F,
    0x15,
    0xC4,
    0x89,
    0x00,
    0x00,
    0x00,
    0x0A,
    0x49,
    0x44,
    0x41,
    0x54,
    0x78,
    0x9C,
    0x63,
    0x00,
    0x01,
    0x00,
    0x00,
    0x05,
    0x00,
    0x01,
    0x0D,
    0x0A,
    0x2D,
    0xB4,
    0x00,
    0x00,
    0x00,
    0x00,
    0x49,
    0x45,
    0x4E,
    0x44,
    0xAE,
    0x42,
    0x60,
    0x82,
  ];
}

typedef HttpStubResolver = MockHttpStub Function(Uri uri);

/// URL-routed [HttpOverrides] for widget tests.
///
/// By default, `/api/pinterest` returns an empty JSON array `[]` and all
/// other requests return a valid 1x1 transparent PNG.
class TestHttpOverrides extends HttpOverrides {
  TestHttpOverrides({this.onRequest});

  HttpStubResolver? onRequest;
  final List<Uri> requestedUris = [];

  MockHttpStub resolve(Uri uri) {
    requestedUris.add(uri);
    if (onRequest != null) {
      return onRequest!(uri);
    }
    if (uri.path.contains('/api/pinterest')) {
      return MockHttpStub.json(const <dynamic>[]);
    }
    return MockHttpStub.png();
  }

  @override
  HttpClient createHttpClient(SecurityContext? context) {
    return _StubHttpClient(this);
  }
}

class _StubHttpClient implements HttpClient {
  _StubHttpClient(this._overrides);

  final TestHttpOverrides _overrides;

  @override
  Future<HttpClientRequest> openUrl(String method, Uri url) async {
    return _StubHttpClientRequest(_overrides.resolve(url));
  }

  @override
  Future<HttpClientRequest> getUrl(Uri url) async {
    return _StubHttpClientRequest(_overrides.resolve(url));
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class _StubHttpClientRequest implements HttpClientRequest {
  _StubHttpClientRequest(this._stub);

  final MockHttpStub _stub;
  final _StubHttpHeaders _headers = _StubHttpHeaders();

  @override
  HttpHeaders get headers => _headers;

  @override
  Future<HttpClientResponse> close() async => _StubHttpClientResponse(_stub);

  @override
  void add(List<int> data) {}

  @override
  Future<void> addStream(Stream<List<int>> stream) => stream.drain<void>();

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class _StubHttpHeaders implements HttpHeaders {
  final Map<String, List<String>> _values = {};

  _StubHttpHeaders([Map<String, List<String>>? initial]) {
    if (initial != null) {
      _values.addAll(initial);
    }
  }

  @override
  List<String>? operator [](String name) => _values[name.toLowerCase()];

  @override
  void add(String name, Object value, {bool preserveHeaderCase = false}) {
    _values.putIfAbsent(name.toLowerCase(), () => []).add(value.toString());
  }

  @override
  void set(String name, Object value, {bool preserveHeaderCase = false}) {
    _values[name.toLowerCase()] = [value.toString()];
  }

  @override
  String? value(String name) {
    final list = _values[name.toLowerCase()];
    if (list == null || list.isEmpty) return null;
    return list.first;
  }

  @override
  void forEach(void Function(String name, List<String> values) action) {
    _values.forEach(action);
  }

  @override
  ContentType? get contentType {
    final raw = value(HttpHeaders.contentTypeHeader);
    return raw != null ? ContentType.parse(raw) : null;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class _StubHttpClientResponse extends Stream<List<int>>
    implements HttpClientResponse {
  _StubHttpClientResponse(this._stub);

  final MockHttpStub _stub;

  @override
  int get statusCode => _stub.statusCode;

  @override
  int get contentLength => _stub.bodyBytes.length;

  @override
  bool get isRedirect => false;

  @override
  List<RedirectInfo> get redirects => const <RedirectInfo>[];

  @override
  String get reasonPhrase => _stub.statusCode == 200 ? 'OK' : 'Error';

  @override
  HttpClientResponseCompressionState get compressionState =>
      HttpClientResponseCompressionState.notCompressed;

  @override
  HttpHeaders get headers => _StubHttpHeaders({
    HttpHeaders.contentTypeHeader: [_stub.contentType],
  });

  @override
  StreamSubscription<List<int>> listen(
    void Function(List<int> event)? onData, {
    Function? onError,
    void Function()? onDone,
    bool? cancelOnError,
  }) {
    return Stream<List<int>>.fromIterable([_stub.bodyBytes]).listen(
      onData,
      onError: onError,
      onDone: onDone,
      cancelOnError: cancelOnError,
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}
