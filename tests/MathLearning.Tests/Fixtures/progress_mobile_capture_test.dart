import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mathlearning/models/pending_local_progress.dart';
import 'package:mathlearning/services/progress_api_service.dart';

void main() {
  test('capture actual progress sync body with synthetic events', () async {
    final dio = Dio();
    Map<String, dynamic>? captured;
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          expect(options.method, 'POST');
          expect(options.path, '/api/progress/sync');
          expect(options.headers['Authorization'], 'Bearer synthetic-owner-a');
          final wireBody = await dio.transformer.transformRequest(options);
          captured = Map<String, dynamic>.from(jsonDecode(wireBody) as Map);
          handler.resolve(
            Response<dynamic>(
              requestOptions: options,
              statusCode: 426,
              data: const {'errorCode': 'progress_sync_legacy_client'},
            ),
          );
        },
      ),
    );
    const pending = PendingLocalProgress(
      events: [
        PendingProgressEvent(
          id: 'answer:synthetic-1',
          type: 'answer',
          timestampMs: 1798243200000,
          xp: 10,
          isCorrect: true,
        ),
        PendingProgressEvent(
          id: 'reward:synthetic-1',
          type: 'practice_reward',
          timestampMs: 1798243200000,
          xp: 20,
          practiceSessionId: 'synthetic-session',
        ),
      ],
    );
    final result = await ProgressApiService(dio: dio, explicitTokenDio: dio)
        .syncProgressResult(
          {
            'level': 1,
            'xp': 30,
            'streak': 1,
            'totalAttempts': 1,
            'accuracy': 100.0,
            'pendingEvents': pending.toJsonList(),
          },
          operationId: 'synthetic-operation-1',
          idempotencyKey: 'synthetic-key-1',
          token: 'synthetic-owner-a',
        );
    expect(result.isSuccess, isFalse);
    expect(captured, isNotNull);
    expect(captured!.containsKey('deviceId'), isFalse);
    final output = Platform.environment['PROGRESS_CONTRACT_CAPTURE'];
    if (output != null) {
      File(
        output,
      ).writeAsStringSync(const JsonEncoder.withIndent('  ').convert(captured));
    }
    dio.close();
  });
}
