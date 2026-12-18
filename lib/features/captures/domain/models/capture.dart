import 'ocr_status.dart';
import 'capture_source.dart';

class Capture {
  final String id;
  final String title;
  final int fileSizeBytes;
  final DateTime createdAt;
  final DateTime updatedAt;
  String? extractedText;
  final OcrStatus ocrStatus = OcrStatus.pending;
  final String imagePath;
  final CaptureSource source;

  Capture({
    required this.id,
    required this.title,
    required this.fileSizeBytes,
    required this.createdAt,
    required this.updatedAt,
    this.extractedText,
    required this.imagePath,
    required this.source,
  }) {
    if (id.isEmpty || id.trim().isEmpty) {
      throw ArgumentError('Id cannot be empty');
    }
    if (title.isEmpty || title.trim().isEmpty) {
      throw ArgumentError('Title cannot be empty');
    }
    if (imagePath.isEmpty || imagePath.trim().isEmpty) {
      throw ArgumentError('Image path cannot be empty');
    }
    if (createdAt.isAfter(updatedAt)) {
      throw ArgumentError('Created at cannot be after updated at');
    }
    if (createdAt.toUtc() != createdAt) {
      throw ArgumentError('Created at must be in UTC');
    }
    if (updatedAt.toUtc() != updatedAt) {
      throw ArgumentError('Updated at must be in UTC');
    }
    if (fileSizeBytes <= 0) {
      throw ArgumentError('File size must be greater than 0');
    }
    if (ocrStatus == OcrStatus.completed &&
        (extractedText == null || extractedText!.isEmpty)) {
      throw ArgumentError('Extracted text cannot be empty');
    }
    if ((ocrStatus == OcrStatus.processing ||
            ocrStatus == OcrStatus.pending ||
            ocrStatus == OcrStatus.error) &&
        (extractedText != null && extractedText!.isNotEmpty)) {
      throw ArgumentError(
        'Extracted text cannot be set for processing or pending or error status',
      );
    }
  }

  bool get hasExtractedText =>
      extractedText != null && extractedText!.isNotEmpty;
  double get fileSizeMB => fileSizeBytes / 1024 / 1024;
  bool get isOcrCompleted => ocrStatus == OcrStatus.completed;
}
