import 'package:captureflow/features/captures/domain/models/capture.dart';
import 'package:captureflow/features/captures/domain/models/capture_source.dart';
import 'package:captureflow/features/captures/domain/models/ocr_status.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final created = DateTime.utc(2026, 1, 1);
  final updated = DateTime.utc(2026, 1, 2);

  Capture createCapture({
    String id = 'capture-1',
    String title = 'Receipt',
    int fileSizeBytes = 1572864,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? extractedText,
    String imagePath = '/captures/receipt.png',
    CaptureSource source = CaptureSource.camera,
  }) {
    return Capture(
      id: id,
      title: title,
      fileSizeBytes: fileSizeBytes,
      createdAt: createdAt ?? created,
      updatedAt: updatedAt ?? updated,
      extractedText: extractedText,
      imagePath: imagePath,
      source: source,
    );
  }

  Matcher argumentErrorWithMessage(String message) {
    return throwsA(
      isA<ArgumentError>().having((error) => error.message, 'message', message),
    );
  }

  group('Capture', () {
    test('stores metadata and starts with pending OCR', () {
      final capture = createCapture(source: CaptureSource.gallery);

      expect(capture.id, 'capture-1');
      expect(capture.title, 'Receipt');
      expect(capture.fileSizeBytes, 1572864);
      expect(capture.createdAt, created);
      expect(capture.updatedAt, updated);
      expect(capture.imagePath, '/captures/receipt.png');
      expect(capture.source, CaptureSource.gallery);
      expect(capture.ocrStatus, OcrStatus.pending);
      expect(capture.extractedText, isNull);
      expect(capture.hasExtractedText, isFalse);
      expect(capture.isOcrCompleted, isFalse);
    });

    test('converts bytes to fractional megabytes using 1024-based units', () {
      expect(createCapture().fileSizeMB, 1.5);
    });

    test('accepts equal timestamps and a one-byte file', () {
      final capture = createCapture(updatedAt: created, fileSizeBytes: 1);

      expect(capture.updatedAt, capture.createdAt);
      expect(capture.fileSizeBytes, 1);
    });

    for (final (label, value) in [
      ('empty', ''),
      ('whitespace-only', ' \t\n'),
    ]) {
      test('rejects an id that is $label', () {
        expect(
          () => createCapture(id: value),
          argumentErrorWithMessage('Id cannot be empty'),
        );
      });

      test('rejects a title that is $label', () {
        expect(
          () => createCapture(title: value),
          argumentErrorWithMessage('Title cannot be empty'),
        );
      });

      test('rejects an image path that is $label', () {
        expect(
          () => createCapture(imagePath: value),
          argumentErrorWithMessage('Image path cannot be empty'),
        );
      });
    }

    test('rejects creation after the last update', () {
      expect(
        () => createCapture(createdAt: updated, updatedAt: created),
        argumentErrorWithMessage('Created at cannot be after updated at'),
      );
    });

    test('rejects a local creation timestamp', () {
      expect(
        () => createCapture(createdAt: created.toLocal()),
        argumentErrorWithMessage('Created at must be in UTC'),
      );
    });

    test('rejects a local update timestamp', () {
      expect(
        () => createCapture(updatedAt: updated.toLocal()),
        argumentErrorWithMessage('Updated at must be in UTC'),
      );
    });

    for (final size in [0, -1]) {
      test('rejects a file size of $size bytes', () {
        expect(
          () => createCapture(fileSizeBytes: size),
          argumentErrorWithMessage('File size must be greater than 0'),
        );
      });
    }

    test('accepts an empty extracted string while OCR is pending', () {
      final capture = createCapture(extractedText: '');

      expect(capture.extractedText, isEmpty);
      expect(capture.hasExtractedText, isFalse);
    });

    test('rejects non-empty extracted text while OCR is pending', () {
      expect(
        () => createCapture(extractedText: 'Total: 10'),
        argumentErrorWithMessage(
          'Extracted text cannot be set for processing or pending or error status',
        ),
      );
    });

    test('reports whether extracted text is currently present', () {
      final capture = createCapture();

      capture.extractedText = 'Total: 10';
      expect(capture.hasExtractedText, isTrue);

      capture.extractedText = null;
      expect(capture.hasExtractedText, isFalse);
    });
  });
}
