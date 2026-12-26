import 'dart:io';

import 'package:flutter/services.dart';
import 'package:gal/gal.dart';
import 'package:path_provider/path_provider.dart';

/// Media type stored inside the user's phone `CINEGUIDE` album/folder.
enum SavedMediaKind { video, photo }

/// Lightweight record representing a captured take or pose photo saved by CINEGUIDE.
class SavedMediaItem {
  const SavedMediaItem({
    required this.id,
    required this.title,
    required this.kind,
    required this.filePath,
    required this.savedAt,
    required this.savedToPhoneAlbum,
    this.previewAsset,
    this.durationLabel,
  });

  final String id;
  final String title;
  final SavedMediaKind kind;
  final String filePath;
  final DateTime savedAt;
  final bool savedToPhoneAlbum;

  /// Bundled visual preview fallback when running in simulated/desktop mode.
  final String? previewAsset;
  final String? durationLabel;

  bool get hasLocalFile =>
      filePath.isNotEmpty && File(filePath).existsSync();

  String get formattedTime {
    final String h = savedAt.hour.toString().padLeft(2, '0');
    final String m = savedAt.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }
}

/// Saves recorded cinema videos and captured pose photos directly into the
/// phone's **`CINEGUIDE`** gallery album/folder via `gal`, with a local app
/// documents archive fallback when running in simulators or headless tests.
class MediaVaultService {
  const MediaVaultService();

  static const String albumName = 'CINEGUIDE';

  Future<bool> _ensureAlbumAccess() async {
    try {
      final bool hasAccess = await Gal.hasPermission(toAlbum: true);
      if (hasAccess) return true;
      return await Gal.requestPermission(toAlbum: true);
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    } catch (_) {
      return false;
    }
  }

  Future<Directory?> _ensureLocalFolder() async {
    try {
      final Directory docs = await getApplicationDocumentsDirectory();
      final Directory folder = Directory('${docs.path}/$albumName');
      if (!folder.existsSync()) {
        await folder.create(recursive: true);
      }
      return folder;
    } on MissingPluginException {
      return null;
    } on PlatformException {
      return null;
    } catch (_) {
      return null;
    }
  }

  Future<String> _copyToLocalFolder(String sourcePath, String ext) async {
    try {
      final Directory? folder = await _ensureLocalFolder();
      if (folder == null) return sourcePath;
      final File src = File(sourcePath);
      if (!src.existsSync()) return sourcePath;
      final String targetPath =
          '${folder.path}/CINEGUIDE_${DateTime.now().millisecondsSinceEpoch}.$ext';
      final File copied = await src.copy(targetPath);
      return copied.path;
    } catch (_) {
      return sourcePath;
    }
  }

  /// Saves a recorded video clip into the phone's `CINEGUIDE` album/folder.
  Future<SavedMediaItem> saveVideo({
    required String? sourcePath,
    required String title,
    required String durationLabel,
    String? fallbackPreviewAsset,
  }) async {
    final DateTime now = DateTime.now();
    bool savedToAlbum = false;
    String storedPath = sourcePath ?? '';

    if (sourcePath != null && sourcePath.isNotEmpty) {
      storedPath = await _copyToLocalFolder(sourcePath, 'mp4');
      final bool granted = await _ensureAlbumAccess();
      if (granted) {
        try {
          await Gal.putVideo(storedPath, album: albumName);
          savedToAlbum = true;
        } on GalException {
          savedToAlbum = false;
        } on MissingPluginException {
          savedToAlbum = false;
        } catch (_) {
          savedToAlbum = false;
        }
      }
    }

    return SavedMediaItem(
      id: 'vid_${now.microsecondsSinceEpoch}',
      title: title,
      kind: SavedMediaKind.video,
      filePath: storedPath,
      savedAt: now,
      savedToPhoneAlbum: savedToAlbum,
      previewAsset: fallbackPreviewAsset,
      durationLabel: durationLabel,
    );
  }

  /// Saves a captured pose photo into the phone's `CINEGUIDE` album/folder.
  Future<SavedMediaItem> savePhoto({
    required String? sourcePath,
    required String title,
    String? fallbackPreviewAsset,
  }) async {
    final DateTime now = DateTime.now();
    bool savedToAlbum = false;
    String storedPath = sourcePath ?? '';

    if (sourcePath != null && sourcePath.isNotEmpty) {
      storedPath = await _copyToLocalFolder(sourcePath, 'jpg');
      final bool granted = await _ensureAlbumAccess();
      if (granted) {
        try {
          await Gal.putImage(storedPath, album: albumName);
          savedToAlbum = true;
        } on GalException {
          savedToAlbum = false;
        } on MissingPluginException {
          savedToAlbum = false;
        } catch (_) {
          savedToAlbum = false;
        }
      }
    }

    return SavedMediaItem(
      id: 'img_${now.microsecondsSinceEpoch}',
      title: title,
      kind: SavedMediaKind.photo,
      filePath: storedPath,
      savedAt: now,
      savedToPhoneAlbum: savedToAlbum,
      previewAsset: fallbackPreviewAsset,
    );
  }
}
