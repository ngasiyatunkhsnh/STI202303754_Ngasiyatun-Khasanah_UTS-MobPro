import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;

class FileHelper {
  static Future<String> copyFileToAppDirectory(
      File sourceFile, String subDirectory) async {
    final appDirectory = await getApplicationDocumentsDirectory();
    final targetDirectory =
        Directory(path.join(appDirectory.path, subDirectory));

    if (!await targetDirectory.exists()) {
      await targetDirectory.create(recursive: true);
    }

    final fileName = path.basename(sourceFile.path);
    final newPath = path.join(targetDirectory.path, fileName);
    final newFile = await sourceFile.copy(newPath);
    return newFile.path;
  }
}
