import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

class GalleryPickResult {
  final String? dataUri;
  final String? error;
  final bool cancelled;

  const GalleryPickResult({
    this.dataUri,
    this.error,
    this.cancelled = false,
  });
}

/// Picks an image from the device Gallery or Camera, resizes it cleanly
/// (max 800x800 @ 84% quality), and returns a `data:image/...;base64,...` URI
/// compatible with the MCU Go backend and Web Portal.
Future<GalleryPickResult> pickCompressedImageDataUri({
  required ImageSource source,
}) async {
  try {
    final picker = ImagePicker();
    final XFile? file = await picker.pickImage(
      source: source,
      maxWidth: 800,
      maxHeight: 800,
      imageQuality: 84,
    );
    if (file == null) {
      return const GalleryPickResult(cancelled: true);
    }

    final bytes = await file.readAsBytes();
    if (bytes.isEmpty) {
      return const GalleryPickResult(error: 'Selected image file is empty.');
    }

    final lowerName = file.name.toLowerCase();
    final mime = lowerName.endsWith('.png') ? 'image/png' : 'image/jpeg';
    final encoded = base64Encode(bytes);
    return GalleryPickResult(dataUri: 'data:$mime;base64,$encoded');
  } on PlatformException catch (e) {
    return GalleryPickResult(
      error: e.message ?? 'Permission denied or image picker unavailable.',
    );
  } catch (_) {
    return const GalleryPickResult(error: 'Failed to load image from device.');
  }
}
