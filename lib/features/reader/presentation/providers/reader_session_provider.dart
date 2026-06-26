import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:e_book_library/features/library/presentation/providers/library_providers.dart';

class ReadingSessionState {
  const ReadingSessionState({
    this.accumulatedSeconds = 0,
    this.isRunning = false,
  });

  final int accumulatedSeconds;
  final bool isRunning;

  ReadingSessionState copyWith({int? accumulatedSeconds, bool? isRunning}) {
    return ReadingSessionState(
      accumulatedSeconds: accumulatedSeconds ?? this.accumulatedSeconds,
      isRunning: isRunning ?? this.isRunning,
    );
  }
}

class ReadingSessionController extends Notifier<ReadingSessionState> {
  Timer? _ticker;
  String? _bookId;
  int _accumulated = 0;
  bool _running = false;
  Future<void> Function({required String bookId, int? durationSeconds})?
      _upsert;

  @override
  ReadingSessionState build() {
    _upsert = ref.read(upsertReadingProgressProvider);
    ref.onDispose(_flushOnDispose);
    return const ReadingSessionState();
  }

  void start(String bookId) {
    _bookId = bookId;
    if (_running) return;
    _running = true;
    state = state.copyWith(isRunning: true);
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      _accumulated++;
      state = state.copyWith(accumulatedSeconds: _accumulated);
    });
  }

  void pause() {
    _ticker?.cancel();
    _ticker = null;
    if (!_running) return;
    _running = false;
    state = state.copyWith(isRunning: false);
    unawaited(flushNow());
  }

  Future<void> flushNow() async {
    final int seconds = _accumulated;
    final String? bookId = _bookId;
    final upsert = _upsert;
    if (seconds <= 0 || bookId == null || upsert == null) {
      _accumulated = 0;
      state = state.copyWith(accumulatedSeconds: 0);
      return;
    }
    _accumulated = 0;
    state = state.copyWith(accumulatedSeconds: 0);
    await upsert(bookId: bookId, durationSeconds: seconds);
  }

  void _flushOnDispose() {
    _ticker?.cancel();
    _ticker = null;
    final int seconds = _accumulated;
    final String? bookId = _bookId;
    final upsert = _upsert;
    if (seconds <= 0 || bookId == null || upsert == null) return;
    unawaited(upsert(bookId: bookId, durationSeconds: seconds));
  }
}

final NotifierProvider<ReadingSessionController, ReadingSessionState>
    readingSessionProvider =
    NotifierProvider<ReadingSessionController, ReadingSessionState>(
  ReadingSessionController.new,
);