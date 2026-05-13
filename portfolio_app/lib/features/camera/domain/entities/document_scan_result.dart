/// Domain entity representing the result of a document scan attempt.
class DocumentScanResult {
  final bool isDocument;
  final int quality;
  final String message;

  const DocumentScanResult({
    required this.isDocument,
    required this.quality,
    required this.message,
  });

  static const DocumentScanResult idle = DocumentScanResult(
    isDocument: false,
    quality: 0,
    message: 'Buscando documento...',
  );
}
