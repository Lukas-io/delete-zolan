import 'dart:io';

import 'package:zolan/core/log/zl_log.dart';

abstract final class ZlTempFiles {
  static const String folderName = 'zolan_tmp';

  static final Set<String> _tracked = {};

  static Directory get directory => Directory('${Directory.systemTemp.path}${Platform.pathSeparator}$folderName');

  static Future<File> create(String fileName, List<int> bytes) async {
    await directory.create(recursive: true);
    final safeName = fileName.split(RegExp(r'[\\/]')).last;
    final file = File('${directory.path}${Platform.pathSeparator}$safeName');
    await file.writeAsBytes(bytes, flush: true);
    return track(file);
  }

  static File track(File file) {
    _tracked.add(file.path);
    return file;
  }

  static Future<T> deleteAfter<T>(Future<T> upload, File file) async {
    final result = await upload;
    await discard(file);
    return result;
  }

  static Future<void> discard(File file) async {
    _tracked.remove(file.path);
    await _delete(file);
  }

  static Future<void> purge() async {
    final paths = List.of(_tracked);
    _tracked.clear();
    for (final path in paths) {
      await _delete(File(path));
    }
    try {
      if (await directory.exists()) await directory.delete(recursive: true);
    } on FileSystemException catch (error) {
      ZlLog.warn('temp_files.purge_failed', {'type': error.runtimeType.toString()});
    }
  }

  static Future<void> _delete(File file) async {
    try {
      if (await file.exists()) await file.delete();
    } on FileSystemException catch (error) {
      ZlLog.warn('temp_files.delete_failed', {'type': error.runtimeType.toString()});
    }
  }
}
