import 'dart:async';
import 'dart:typed_data';

import 'package:dio/dio.dart';

typedef FakeHttpHandler = Future<ResponseBody> Function(
  RequestOptions options,
);

class FakeHttpClientAdapter implements HttpClientAdapter {
  FakeHttpClientAdapter(this.handler);

  final FakeHttpHandler handler;
  final requestedUris = <Uri>[];
  var closeCount = 0;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) {
    requestedUris.add(options.uri);
    return handler(options);
  }

  @override
  void close({bool force = false}) {
    ++closeCount;
  }
}
