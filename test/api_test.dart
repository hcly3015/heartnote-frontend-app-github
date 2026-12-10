import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:heartnote_app/api.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  const base = 'http://127.0.0.1:7083/api/v1/app';

  test('sends UTF-8 JSON and bearer auth using the shared client', () async {
    final api = HeartNoteApi(
      base: base,
      client: MockClient((request) async {
        expect(request.method, 'PUT');
        expect(request.url.toString(), '$base/me/identity');
        expect(request.headers['authorization'], 'Bearer session');
        expect(
          request.headers['content-type'],
          'application/json; charset=utf-8',
        );
        expect(jsonDecode(utf8.decode(request.bodyBytes)), {
          'identity': 'MENTOR',
        });
        return http.Response.bytes(
          utf8.encode('{"code":0,"data":{"nickname":"悄悄友"}}'),
          200,
        );
      }),
    )..token = 'session';
    addTearDown(api.close);

    final profile = await api.object(
      '/me/identity',
      method: 'PUT',
      body: {'identity': 'MENTOR'},
    );
    expect(profile['nickname'], '悄悄友');
  });

  test('clears the current bearer when the service rejects it', () async {
    final api = HeartNoteApi(
      base: base,
      client: MockClient(
        (_) async => http.Response.bytes(
          utf8.encode('{"code":401,"message":"请重新登录","data":null}'),
          401,
        ),
      ),
    )..token = 'expired';
    addTearDown(api.close);
    var notified = false;
    api.onExpired = () => notified = true;

    await expectLater(
      api.object('/me'),
      throwsA(isA<ApiFailure>().having((error) => error.status, 'status', 401)),
    );
    expect(api.token, isNull);
    expect(notified, isTrue);
  });

  test('maps non-JSON HTTP error responses to their status code', () async {
    final api = HeartNoteApi(
      base: base,
      client: MockClient((_) async => http.Response('', 404)),
    );
    addTearDown(api.close);

    await expectLater(
      api.object('/auth/login', method: 'POST'),
      throwsA(
        isA<ApiFailure>()
            .having((error) => error.status, 'status', 404)
            .having((error) => error.problem, 'problem', ApiProblem.response),
      ),
    );
  });
}
