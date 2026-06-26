enum ReadingStatus {
  reading('reading'),
  finished('finished'),
  abandoned('abandoned');

  const ReadingStatus(this.wire);

  final String wire;
}