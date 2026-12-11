import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:google_mlkit_document_scanner/google_mlkit_document_scanner.dart';

/// The phone's document scanner (Android, Google Play services): finds the bill's edges, straightens it and
/// evens out shadows before the photo is read. Behind an interface so screens don't depend on the plugin.
abstract interface class DocumentCamera {
  /// False where there is no scanner (web, iOS, desktop): the plain camera is used instead.
  bool get available;

  /// The scanned page's file path, or null if the user backed out.
  /// Throws [DocumentCameraUnavailable] when the scanner cannot start (e.g. no Play services), so the caller
  /// can fall back to the plain camera.
  Future<String?> scan();
}

class DocumentCameraUnavailable implements Exception {
  const DocumentCameraUnavailable();
}

class DeviceDocumentCamera implements DocumentCamera {
  @override
  bool get available => !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  @override
  Future<String?> scan() async {
    if (!available) throw const DocumentCameraUnavailable();
    final scanner = DocumentScanner(options: DocumentScannerOptions(pageLimit: 1, mode: ScannerMode.full));
    try {
      final result = await scanner.scanDocument();
      final images = result.images ?? const <String>[];
      return images.isEmpty ? null : images.first;
    } on PlatformException catch (e) {
      if ((e.message ?? '').toLowerCase().contains('cancel')) return null;
      throw const DocumentCameraUnavailable();
    } on MissingPluginException {
      throw const DocumentCameraUnavailable();
    } finally {
      try {
        await scanner.close();
      } catch (_) {}
    }
  }
}
