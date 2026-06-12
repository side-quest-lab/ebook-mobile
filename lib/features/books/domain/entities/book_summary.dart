import 'package:equatable/equatable.dart';

class BookSummary extends Equatable {
  const BookSummary({
    required this.summary,
    this.keyPoints = const <String>[],
  });

  final String summary;
  final List<String> keyPoints;

  factory BookSummary.fromJson(Map<String, dynamic> json) {
    return BookSummary(
      summary: (json['summary'] as String?) ?? '',
      keyPoints: (json['keyPoints'] as List<dynamic>?)
              ?.map((dynamic e) => e.toString())
              .toList() ??
          <String>[],
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'summary': summary,
      'keyPoints': keyPoints,
    };
  }

  @override
  List<Object?> get props => <Object?>[summary, keyPoints];
}
