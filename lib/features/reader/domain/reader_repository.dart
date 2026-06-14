import 'package:e_book_library/features/reader/domain/entities/chapter.dart';
import 'package:e_book_library/features/reader/domain/entities/presigned_url.dart';

abstract class ReaderRepository {
  Future<PresignedUrl> getPdfUrl(String bookId);
  Future<List<Chapter>> getChapters(String bookId);
  Future<PresignedUrl> getChapterAudioUrl(String bookId, String chapterId);
}
