import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../../core/constants/key_constants.dart';
import '../../../core/providers/core_provider.dart';
import '../models/intro_page.dart';

final introRepoProvider = Provider<IntroRepo>(
  (ref) => IntroRepo(ref.watch(secureStorageProvider)),
);

/// Saves which intro pages the user has seen, and in which version, in
/// encrypted storage ([KeyConst.introSeen], settings group: kept on
/// logout, removed by "Delete all my data").
///
/// Stored as JSON `{"<page id>": <version>}`. Only page ids and numbers,
/// never user data.
///
/// Read back strictly: unknown ids, non-integer or out-of-range versions
/// and broken / oversized JSON are dropped, and storage errors give an
/// empty map. The worst case is seeing an intro page again.
///
/// Saves run one after another (each one reads, merges, writes), so two
/// quick saves can't overwrite each other.
class IntroRepo {
  IntroRepo(this._storage);

  final FlutterSecureStorage _storage;

  /// The last queued save; the next one waits for it.
  Future<void> _queue = Future.value();

  /// Far more than a real value needs; anything bigger is not ours.
  static const _maxLength = 4096;
  static const _maxVersion = 1 << 20;

  /// Page id → version seen. Only ids of current [IntroPage]s.
  Future<Map<String, int>> readSeen() async {
    final String? raw;
    try {
      raw = await _storage.read(key: KeyConst.introSeen);
    } on Exception {
      return {};
    }
    if (raw == null || raw.length > _maxLength) return {};

    final Object? decoded;
    try {
      decoded = jsonDecode(raw);
    } on FormatException {
      return {};
    }
    if (decoded is! Map<String, dynamic>) return {};

    return {
      for (final MapEntry(:key, :value) in decoded.entries)
        if (IntroPage.fromId(key) != null &&
            value is int &&
            value > 0 &&
            value <= _maxVersion)
          key: value,
    };
  }

  /// Marks [pages] as seen in their current version. Entries of removed
  /// pages are dropped at the same time.
  Future<void> markSeen(Iterable<IntroPage> pages) {
    final toSave = pages.toList(growable: false);
    final run = _queue.then((_) => _merge(toSave));
    // Keep the queue going even if this save fails.
    _queue = run.catchError((Object _) {});
    return run;
  }

  Future<void> _merge(List<IntroPage> pages) async {
    final seen = await readSeen(); // already only current ids
    for (final p in pages) {
      seen[p.id] = p.version;
    }
    await _storage.write(key: KeyConst.introSeen, value: jsonEncode(seen));
  }

  Future<void> clear() => _storage.delete(key: KeyConst.introSeen);
}
