import 'dart:typed_data';

/// Photos kept in the private Supabase Storage bucket "photos". A record holds only a
/// short reference ("sb://photos/<path>"); the picture is downloaded when it is opened
/// and kept in memory for the session (a few dozen at most), so lists never load photos.
class PhotoStore {
  PhotoStore._();

  static const String prefix = 'sb://photos/';

  static bool isRef(String? raw) => raw != null && raw.trim().startsWith(prefix);

  /// Set by the Supabase repository: downloads one photo with the signed-in staff token.
  static Future<Uint8List?> Function(String path)? loader;

  static final Map<String, Future<Uint8List?>> _cache = {};

  static Future<Uint8List?> load(String ref) {
    final path = ref.trim().substring(prefix.length);
    final load = loader;
    if (load == null || path.isEmpty) return Future.value(null);
    final hit = _cache[path];
    if (hit != null) return hit;
    if (_cache.length >= 40) _cache.remove(_cache.keys.first);
    final f = load(path).then((b) {
      if (b == null || b.isEmpty) _cache.remove(path); // try again next time
      return b;
    }, onError: (Object _) {
      _cache.remove(path);
      return null;
    });
    _cache[path] = f;
    return f;
  }
}
