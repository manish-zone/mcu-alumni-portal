import 'dart:collection';
import 'dart:convert';
import 'package:flutter/widgets.dart';
import '../network/api_client.dart';

// Bounded LRU cache so `data:image/...;base64,...` strings decode only once and
// preserve identical MemoryImage keys across widget rebuilds/scrolls.
const int _maxDataUriCacheEntries = 64;
final LinkedHashMap<String, MemoryImage> _decodedDataUriCache =
    LinkedHashMap<String, MemoryImage>();

/// Builds a safe, cached ImageProvider supporting HTTP(S) URLs,
/// `data:image/...;base64,...` strings stored by MySQL uploads, and relative
/// backend asset paths.
ImageProvider? buildImageProvider(String? rawUrl) {
  final trimmed = rawUrl?.trim() ?? '';
  if (trimmed.isEmpty || trimmed == 'null') return null;

  if (trimmed.startsWith('data:image')) {
    final cached = _decodedDataUriCache.remove(trimmed);
    if (cached != null) {
      // Refresh LRU recency
      _decodedDataUriCache[trimmed] = cached;
      return cached;
    }
    final commaIndex = trimmed.indexOf(',');
    if (commaIndex == -1 || commaIndex + 1 >= trimmed.length) return null;
    try {
      final bytes = base64Decode(trimmed.substring(commaIndex + 1));
      if (bytes.isEmpty) return null;
      final img = MemoryImage(bytes);
      _decodedDataUriCache[trimmed] = img;
      if (_decodedDataUriCache.length > _maxDataUriCacheEntries) {
        _decodedDataUriCache.remove(_decodedDataUriCache.keys.first);
      }
      return img;
    } catch (_) {
      return null;
    }
  }

  if (trimmed.startsWith('/') && !trimmed.startsWith('//')) {
    final origin = ApiClient().originUrl;
    if (origin.isNotEmpty) {
      return NetworkImage('$origin$trimmed');
    }
    return null;
  }

  if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
    return NetworkImage(trimmed);
  }

  return null;
}

/// Returns a display-sized ImageProvider (`ResizeImage`) to keep GPU texture
/// memory tiny during list scrolling while keeping full-res providers untouched
/// for lightbox zoom views.
ImageProvider? buildSizedImageProvider(
  ImageProvider? baseProvider, {
  int? cacheWidth,
}) {
  if (baseProvider == null) return null;
  if (cacheWidth == null || cacheWidth <= 0) return baseProvider;
  return ResizeImage.resizeIfNeeded(cacheWidth, null, baseProvider);
}

/// Resolves relative media paths (`/memories/...`, `/abhyuday/...`) against the
/// active Go API Gateway origin, falling back to `fallbackUrl` when offline.
String resolveMediaUrl(String? rawUrl, {String? fallbackUrl}) {
  final trimmed = rawUrl?.trim() ?? '';
  if (trimmed.isEmpty || trimmed == 'null') {
    return fallbackUrl?.trim() ?? '';
  }

  if (trimmed.startsWith('/') && !trimmed.startsWith('//')) {
    final client = ApiClient();
    if (client.isConnected) {
      return '${client.originUrl}$trimmed';
    }
    if (fallbackUrl != null && fallbackUrl.trim().isNotEmpty) {
      return fallbackUrl.trim();
    }
    return '${client.originUrl}$trimmed';
  }

  return trimmed;
}
