import 'dart:async';

import 'package:dio/dio.dart';
import 'package:e_book_library/core/constants/api_constants.dart';
import 'package:e_book_library/features/library/presentation/providers/library_providers.dart';
import 'package:e_book_library/features/reader/presentation/providers/reader_session_provider.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> Function({
  required String bookId,
  int? currentPage,
  int? currentChapter,
  double? progressPercent,
  int? durationSeconds,
  String? status,
}) _capturingUpsert(List<RequestOptions> calls) {
  return ({
    required String bookId,
    int? currentPage,
    int? currentChapter,
    double? progressPercent,
    int? durationSeconds,
    String? status,
  }) async {
    final Map<String, dynamic> body = <String, dynamic>{'bookId': bookId};
    if (currentPage != null) body['currentPage'] = currentPage;
    if (currentChapter != null) body['currentChapter'] = currentChapter;
    if (progressPercent != null) body['progressPercent'] = progressPercent;
    if (durationSeconds != null) body['durationSeconds'] = durationSeconds;
    if (status != null) body['status'] = status;
    calls.add(
      RequestOptions(
        path: ApiConstants.readingProgress,
        method: 'POST',
        data: body,
      ),
    );
  };
}

void main() {
  group('ReadingSessionController', () {
    test('start() runs the ticker; pause() flushes accumulated seconds', () {
      fakeAsync((FakeAsync async) {
        final List<RequestOptions> calls = <RequestOptions>[];
        final ProviderContainer container = ProviderContainer(
          overrides: <Override>[
            upsertReadingProgressProvider.overrideWith(
              (Ref ref) => _capturingUpsert(calls),
            ),
          ],
        );
        addTearDown(container.dispose);

        final ReadingSessionController controller =
            container.read(readingSessionProvider.notifier);

        controller.start('book-1');
        expect(container.read(readingSessionProvider).isRunning, isTrue);

        async.elapse(const Duration(seconds: 5));
        expect(container.read(readingSessionProvider).accumulatedSeconds, 5);

        async.elapse(const Duration(seconds: 10));
        expect(container.read(readingSessionProvider).accumulatedSeconds, 15);

        controller.pause();
        async.flushMicrotasks();
        async.elapse(const Duration(milliseconds: 50));

        expect(container.read(readingSessionProvider).isRunning, isFalse);
        expect(container.read(readingSessionProvider).accumulatedSeconds, 0);

        final List<RequestOptions> flushed =
            calls
                .where(
                  (RequestOptions c) => c.data?['durationSeconds'] == 15,
                )
                .toList();
        expect(flushed, hasLength(1));
        expect(flushed.first.path, ApiConstants.readingProgress);
        expect(flushed.first.data, <String, dynamic>{
          'bookId': 'book-1',
          'durationSeconds': 15,
        });

        async.elapse(const Duration(seconds: 30));
        expect(container.read(readingSessionProvider).accumulatedSeconds, 0);
      });
    });

    test('flushNow() before any ticks is a no-op', () async {
      final List<RequestOptions> calls = <RequestOptions>[];
      final ProviderContainer container = ProviderContainer(
        overrides: <Override>[
          upsertReadingProgressProvider.overrideWith(
            (Ref ref) => _capturingUpsert(calls),
          ),
        ],
      );
      addTearDown(container.dispose);

      final ReadingSessionController controller =
          container.read(readingSessionProvider.notifier);
      await controller.flushNow();

      expect(calls, isEmpty);
    });

    test('flushNow() posts the running total and resets the counter', () {
      fakeAsync((FakeAsync async) {
        final List<RequestOptions> calls = <RequestOptions>[];
        final ProviderContainer container = ProviderContainer(
          overrides: <Override>[
            upsertReadingProgressProvider.overrideWith(
              (Ref ref) => _capturingUpsert(calls),
            ),
          ],
        );
        addTearDown(container.dispose);

        final ReadingSessionController controller =
            container.read(readingSessionProvider.notifier);
        controller.start('book-7');
        async.elapse(const Duration(seconds: 7));

        unawaited(controller.flushNow());
        async.flushMicrotasks();
        async.elapse(Duration.zero);

        expect(container.read(readingSessionProvider).accumulatedSeconds, 0);
        expect(container.read(readingSessionProvider).isRunning, isTrue);

        final List<RequestOptions> flushed =
            calls
                .where(
                  (RequestOptions c) => c.data?['durationSeconds'] == 7,
                )
                .toList();
        expect(flushed, hasLength(1));
        expect(flushed.first.data?['bookId'], 'book-7');
      });
    });

    test('start() is idempotent while already running', () {
      fakeAsync((FakeAsync async) {
        final List<RequestOptions> calls = <RequestOptions>[];
        final ProviderContainer container = ProviderContainer(
          overrides: <Override>[
            upsertReadingProgressProvider.overrideWith(
              (Ref ref) => _capturingUpsert(calls),
            ),
          ],
        );
        addTearDown(container.dispose);

        final ReadingSessionController controller =
            container.read(readingSessionProvider.notifier);
        controller.start('book-1');
        async.elapse(const Duration(seconds: 2));
        controller.start('book-1');
        async.elapse(const Duration(seconds: 2));

        expect(container.read(readingSessionProvider).accumulatedSeconds, 4);
      });
    });

    test('pause() without an active session does nothing', () {
      fakeAsync((FakeAsync async) {
        final List<RequestOptions> calls = <RequestOptions>[];
        final ProviderContainer container = ProviderContainer(
          overrides: <Override>[
            upsertReadingProgressProvider.overrideWith(
              (Ref ref) => _capturingUpsert(calls),
            ),
          ],
        );
        addTearDown(container.dispose);

        final ReadingSessionController controller =
            container.read(readingSessionProvider.notifier);
        controller.pause();
        async.flushMicrotasks();

        expect(calls, isEmpty);
      });
    });
  });
}