import 'package:hive_flutter/hive_flutter.dart';

import 'package:e_book_library/core/constants/app_constants.dart';
import 'package:e_book_library/core/network/api_envelope.dart';
import 'package:e_book_library/core/network/dio_client.dart';
import 'package:e_book_library/core/storage/hive_init.dart';
import 'package:e_book_library/features/reader/data/reader_api.dart';
import 'package:e_book_library/features/reader/domain/entities/chapter.dart';
import 'package:e_book_library/features/reader/domain/entities/presigned_url.dart';
import 'package:e_book_library/features/reader/domain/reader_repository.dart';
import 'package:e_book_library/shared/data/cache/cache_service.dart';

class ReaderRepositoryImpl implements ReaderRepository {
  ReaderRepositoryImpl({
    required DioClient dioClient,
    required CacheService cache,
  })  : _api = ReaderApi(dioClient),
        _cache = cache;

  final ReaderApi _api;
  final CacheService _cache;

  String _pdfCacheKey(String bookId) => 'cache:presigned:pdf:$bookId';

  String _audioCacheKey(String bookId, String chapterId) =>
      'cache:presigned:audio:$bookId:$chapterId';

  String _chaptersCacheKey(String bookId) => 'cache:chapters:$bookId';

  @override
  Future<PresignedUrl> getPdfUrl(String bookId) async {
    final String key = _pdfCacheKey(bookId);
    final Box<Map<dynamic, dynamic>> box = HiveInit.presigned;

    final Map<String, dynamic>? cached = _cache.readMap(box, key);
    if (cached != null) {
      final PresignedUrl? url = _parsePresignedFromCache(cached);
      if (url != null) {
        final DateTime? saved = _cache.savedAt(box, key);
        if (saved != null &&
            saved
                .add(Duration(seconds: url.expiresInSeconds) -
                    AppConstants.presignedCacheSafety)
                .isAfter(DateTime.now())) {
          _backgroundRefreshPdf(bookId, key, box);
          return url;
        }
      }
    }

    try {
      final ApiEnvelope<PresignedUrl> envelope =
          await _api.getPdfUrl(bookId);
      final PresignedUrl url = envelope.data!;
      await _cache.writeMap(box, key, url.toJson());
      return url;
    } on Object {
      final PresignedUrl? stale = _parsePresignedFromCache(cached);
      if (stale != null) return stale;
      rethrow;
    }
  }

  @override
  Future<List<Chapter>> getChapters(String bookId) async {
    final String key = _chaptersCacheKey(bookId);
    final Box<Map<dynamic, dynamic>> box = HiveInit.chapters;

    final Map<String, dynamic>? cached = _cache.readMap(box, key);
    final DateTime? saved = _cache.savedAt(box, key);
    final bool fresh = saved != null &&
        DateTime.now().difference(saved) < AppConstants.listCacheTtl;

    if (cached != null && fresh) {
      _backgroundRefreshChapters(bookId, key, box);
      return _parseChaptersListFromCache(cached);
    }

    try {
      final ApiEnvelope<List<Chapter>> envelope =
          await _api.getChapters(bookId);
      final List<Chapter> chapters = envelope.data ?? <Chapter>[];
      await _cache.writeMap(
        box,
        key,
        <String, dynamic>{
          'items': chapters.map((Chapter e) => e.toJson()).toList(),
        },
      );
      return chapters;
    } on Object {
      if (cached != null) return _parseChaptersListFromCache(cached);
      rethrow;
    }
  }

  @override
  Future<PresignedUrl> getChapterAudioUrl(
    String bookId,
    String chapterId,
  ) async {
    final String key = _audioCacheKey(bookId, chapterId);
    final Box<Map<dynamic, dynamic>> box = HiveInit.presigned;

    final Map<String, dynamic>? cached = _cache.readMap(box, key);
    if (cached != null) {
      final PresignedUrl? url = _parsePresignedFromCache(cached);
      if (url != null) {
        final DateTime? saved = _cache.savedAt(box, key);
        if (saved != null &&
            saved
                .add(Duration(seconds: url.expiresInSeconds) -
                    AppConstants.presignedCacheSafety)
                .isAfter(DateTime.now())) {
          _backgroundRefreshAudio(bookId, chapterId, key, box);
          return url;
        }
      }
    }

    try {
      final ApiEnvelope<PresignedUrl> envelope =
          await _api.getChapterAudioUrl(bookId, chapterId);
      final PresignedUrl url = envelope.data!;
      await _cache.writeMap(box, key, url.toJson());
      return url;
    } on Object {
      final PresignedUrl? stale = _parsePresignedFromCache(cached);
      if (stale != null) return stale;
      rethrow;
    }
  }

  void _backgroundRefreshPdf(
    String bookId,
    String key,
    Box<Map<dynamic, dynamic>> box,
  ) {
    _api.getPdfUrl(bookId).then((ApiEnvelope<PresignedUrl> envelope) {
      final PresignedUrl url = envelope.data!;
      _cache.writeMap(box, key, url.toJson());
    }).ignore();
  }

  void _backgroundRefreshAudio(
    String bookId,
    String chapterId,
    String key,
    Box<Map<dynamic, dynamic>> box,
  ) {
    _api
        .getChapterAudioUrl(bookId, chapterId)
        .then((ApiEnvelope<PresignedUrl> envelope) {
      final PresignedUrl url = envelope.data!;
      _cache.writeMap(box, key, url.toJson());
    }).ignore();
  }

  void _backgroundRefreshChapters(
    String bookId,
    String key,
    Box<Map<dynamic, dynamic>> box,
  ) {
    _api.getChapters(bookId).then((ApiEnvelope<List<Chapter>> envelope) {
      final List<Chapter> chapters = envelope.data ?? <Chapter>[];
      _cache.writeMap(
        box,
        key,
        <String, dynamic>{
          'items': chapters.map((Chapter e) => e.toJson()).toList(),
        },
      );
    }).ignore();
  }

  PresignedUrl? _parsePresignedFromCache(Map<String, dynamic>? cached) {
    if (cached == null) return null;
    try {
      return PresignedUrl.fromJson(cached);
    } on Object {
      return null;
    }
  }

  List<Chapter> _parseChaptersListFromCache(Map<String, dynamic> cached) {
    final dynamic rawItems = cached['items'];
    if (rawItems is List) {
      return rawItems
          .map((dynamic e) {
            try {
              return Chapter.fromJson((e as Map).cast<String, dynamic>());
            } on Object {
              return const Chapter(id: '', title: '');
            }
          })
          .where((Chapter chapter) => chapter.id.isNotEmpty)
          .toList();
    }
    return <Chapter>[];
  }
}
