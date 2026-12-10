import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

typedef Json = Map<String, dynamic>;

String get devicePlatform => kIsWeb
    ? 'WEB'
    : switch (defaultTargetPlatform) {
        TargetPlatform.android => 'ANDROID',
        TargetPlatform.iOS => 'IOS',
        _ => 'WINDOWS',
      };

enum ApiProblem { response, connection, timeout, invalidResponse }

class ApiFailure implements Exception {
  const ApiFailure(
    this.status,
    this.message, [
    this.problem = ApiProblem.response,
  ]);
  final int status;
  final String message;
  final ApiProblem problem;
  @override
  String toString() => message;
}

class HeartNoteApi {
  HeartNoteApi({http.Client? client, String? base})
    : _client = client ?? http.Client(),
      base = base ?? _defaultBase();

  static String _defaultBase() {
    const configured = String.fromEnvironment('HEARTNOTE_API');
    if (configured.isNotEmpty) return configured;
    if (kIsWeb) return Uri.base.resolve('/api/v1/app').toString();
    final host = devicePlatform == 'ANDROID' ? '10.0.2.2' : '127.0.0.1';
    return 'http://$host:7083/api/v1/app';
  }

  final String base;
  final http.Client _client;
  String? token;
  void Function()? onExpired;

  Future<dynamic> request(
    String path, {
    String method = 'GET',
    Json? body,
  }) async {
    final bearer = token;
    try {
      final request = http.Request(method, Uri.parse('$base$path'));
      request.headers['Accept'] = 'application/json';
      if (bearer != null) request.headers['Authorization'] = 'Bearer $bearer';
      if (body != null) {
        request.headers['Content-Type'] = 'application/json; charset=utf-8';
        request.bodyBytes = utf8.encode(jsonEncode(body));
      }
      final response = await _client
          .send(request)
          .then(http.Response.fromStream)
          .timeout(const Duration(seconds: 15));
      if (response.statusCode == 401 && bearer != null && bearer == token) {
        token = null;
        onExpired?.call();
      }
      final rawBody = utf8.decode(response.bodyBytes);
      Object? envelope;
      try {
        envelope = rawBody.isEmpty ? null : jsonDecode(rawBody);
      } on FormatException {
        if (response.statusCode >= 400) {
          throw ApiFailure(response.statusCode, '');
        }
        rethrow;
      }
      if (envelope is! Json) {
        if (response.statusCode >= 400) {
          throw ApiFailure(response.statusCode, '');
        }
        throw const FormatException();
      }
      if (response.statusCode >= 400 || envelope['code'] != 0) {
        throw ApiFailure(
          response.statusCode,
          envelope['message']?.toString() ?? '',
        );
      }
      return envelope['data'];
    } on http.ClientException {
      throw const ApiFailure(0, '', ApiProblem.connection);
    } on TimeoutException {
      throw const ApiFailure(0, '', ApiProblem.timeout);
    } on FormatException {
      throw const ApiFailure(0, '', ApiProblem.invalidResponse);
    }
  }

  Future<Json> object(String path, {String method = 'GET', Json? body}) async =>
      (await request(path, method: method, body: body)) as Json;

  Future<List<Json>> list(String path) async => jsonRows(await request(path));

  void close() => _client.close();
}

List<Json> jsonRows(dynamic rows) => (rows as List<dynamic>).cast<Json>();
bool enabled(dynamic value) => value == true || value == 1 || value == 'true';
