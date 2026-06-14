import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';

import 'package:e_book_library/features/reader/data/reader_repository_impl.dart';
import 'package:e_book_library/features/reader/domain/entities/chapter.dart';
import 'package:e_book_library/features/reader/domain/entities/presigned_url.dart';
import 'package:e_book_library/features/reader/domain/reader_repository.dart';
import 'package:e_book_library/shared/data/api/api_providers.dart';
import 'package:e_book_library/shared/data/cache/cache_service.dart';

class AudioPlayerState {
  const AudioPlayerState({
    this.bookId,
    this.chapterId,
    this.chapterTitle,
    this.isPlaying = false,
    this.isLoading = false,
    this.position = Duration.zero,
    this.duration = Duration.zero,
    this.currentChapterIndex = 0,
    this.chapters = const <Chapter>[],
  });

  final String? bookId;
  final String? chapterId;
  final String? chapterTitle;
  final bool isPlaying;
  final bool isLoading;
  final Duration position;
  final Duration duration;
  final int currentChapterIndex;
  final List<Chapter> chapters;

  AudioPlayerState copyWith({
    String? bookId,
    String? chapterId,
    String? chapterTitle,
    bool? isPlaying,
    bool? isLoading,
    Duration? position,
    Duration? duration,
    int? currentChapterIndex,
    List<Chapter>? chapters,
  }) {
    return AudioPlayerState(
      bookId: bookId ?? this.bookId,
      chapterId: chapterId ?? this.chapterId,
      chapterTitle: chapterTitle ?? this.chapterTitle,
      isPlaying: isPlaying ?? this.isPlaying,
      isLoading: isLoading ?? this.isLoading,
      position: position ?? this.position,
      duration: duration ?? this.duration,
      currentChapterIndex: currentChapterIndex ?? this.currentChapterIndex,
      chapters: chapters ?? this.chapters,
    );
  }
}

final Provider<ReaderRepository> readerRepositoryProvider =
    Provider<ReaderRepository>((Ref ref) {
  return ReaderRepositoryImpl(
    dioClient: ref.watch(dioClientProvider),
    cache: const CacheService(),
  );
});

final pdfUrlProvider = FutureProvider.family<PresignedUrl, String>(
  (Ref ref, String bookId) {
    return ref.watch(readerRepositoryProvider).getPdfUrl(bookId);
  },
);

final chaptersProvider = FutureProvider.family<List<Chapter>, String>(
  (Ref ref, String bookId) {
    return ref.watch(readerRepositoryProvider).getChapters(bookId);
  },
);

final chapterAudioUrlProvider = FutureProvider.family<
    PresignedUrl, ({String bookId, String chapterId})>(
  (
    Ref ref,
    ({String bookId, String chapterId}) args,
  ) {
    return ref
        .watch(readerRepositoryProvider)
        .getChapterAudioUrl(args.bookId, args.chapterId);
  },
);

class AudioPlayerController extends Notifier<AudioPlayerState> {
  final AudioPlayer _player = AudioPlayer();

  @override
  AudioPlayerState build() {
    _player.positionStream.listen((Duration pos) {
      state = state.copyWith(position: pos);
    });
    _player.durationStream.listen((Duration? dur) {
      state = state.copyWith(duration: dur ?? Duration.zero);
    });
    _player.playerStateStream.listen((PlayerState ps) {
      state = state.copyWith(
        isPlaying: ps.playing,
        isLoading: ps.processingState == ProcessingState.loading ||
            ps.processingState == ProcessingState.buffering,
      );
    });
    ref.onDispose(() {
      _player.dispose();
    });
    return const AudioPlayerState();
  }

  Future<void> loadBook({
    required String bookId,
    required List<Chapter> chapters,
    int startIndex = 0,
  }) async {
    state = state.copyWith(
      bookId: bookId,
      chapters: chapters,
      currentChapterIndex: startIndex,
      isLoading: true,
    );
    await _loadChapter(startIndex);
  }

  Future<void> play() => _player.play();

  Future<void> pause() => _player.pause();

  Future<void> seek(Duration position) => _player.seek(position);

  Future<void> skipForward([Duration by = const Duration(seconds: 30)]) {
    return _player.seek(state.position + by);
  }

  Future<void> skipBackward([Duration by = const Duration(seconds: 30)]) {
    return _player.seek(state.position - by);
  }

  Future<void> nextChapter() async {
    final int next = state.currentChapterIndex + 1;
    if (next < state.chapters.length) {
      await _loadChapter(next);
    }
  }

  Future<void> previousChapter() async {
    final int prev = state.currentChapterIndex - 1;
    if (prev >= 0) {
      await _loadChapter(prev);
    }
  }

  Future<void> stop() async {
    await _player.pause();
    await _player.seek(Duration.zero);
    state = const AudioPlayerState();
  }

  Future<void> selectChapter(int index) => _loadChapter(index);

  Future<void> _loadChapter(int index) async {
    if (index < 0 || index >= state.chapters.length) return;
    final Chapter chapter = state.chapters[index];
    state = state.copyWith(
      chapterId: chapter.id,
      chapterTitle: chapter.title,
      currentChapterIndex: index,
      isLoading: true,
    );
    final PresignedUrl presigned = await ref
        .read(readerRepositoryProvider)
        .getChapterAudioUrl(state.bookId!, chapter.id);
    await _player.setUrl(presigned.url);
    state = state.copyWith(isLoading: false);
  }
}

final NotifierProvider<AudioPlayerController, AudioPlayerState>
    audioPlayerProvider =
    NotifierProvider<AudioPlayerController, AudioPlayerState>(
  AudioPlayerController.new,
);
