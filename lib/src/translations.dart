class Translations {
  final Map<String, dynamic>? _translations;
  final Map<String?, dynamic> _nestedKeysCache;

  Translations(this._translations) : _nestedKeysCache = {};
  String? get(String key) {
    String? returnValue;

    /// Try to look it up as a nested key
    if (isNestedKey(key)) {
      returnValue = getNested(key);
    }

    /// If we failed to find the key as a nested key, then fall back
    /// to looking it up like normal.
    if (returnValue == null) {
      final value = _translations?[key];

      /// Only leaf [String] values are valid translations. A non-string
      /// value (e.g. a nested object) is not a translation, so we return
      /// null and let the caller handle it gracefully instead of throwing.
      if (value is String) returnValue = value;
    }

    return returnValue;
  }

  String? getNested(String key) {
    if (isNestedCached(key)) return _nestedKeysCache[key];

    final keys = key.split('.');
    final kHead = keys.first;

    var value = _translations![kHead];

    // print(value);

    for (var i = 1; i < keys.length; i++) {
      if (value is Map<String, dynamic>) value = value[keys[i]];
    }

    /// Only cache and return leaf [String] values. If the resolved value is
    /// null (key not found) or a nested object (the key points to a group of
    /// keys rather than a translation), return null so the caller can handle
    /// it gracefully instead of throwing a type error.
    if (value is String) {
      cacheNestedKey(key, value);
      return value;
    }

    return null;
  }

  // bool has(String key) => isNestedKey(key)
  //     ? getNested(key) != null
  //     : _translations.containsKey(key);

  bool isNestedCached(String key) => _nestedKeysCache.containsKey(key);

  void cacheNestedKey(String key, String value) {
    if (!isNestedKey(key)) {
      throw Exception('Cannot cache a key that is not nested.');
    }

    _nestedKeysCache[key] = value;
  }

  bool isNestedKey(String key) =>
      !_translations!.containsKey(key) && key.contains('.');
}
