import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';

class FilePickerResult {
  const FilePickerResult(this.files);

  /// Picked files.
  final List<PlatformFile> files;
}

/// Abstract file picker as a service to implement dependency injection.
abstract class FilePickerService {
  /// Returns the picked directory as a file system path when the platform
  /// provides one, otherwise the directory URI (e.g. a `content://` tree URI
  /// on Android).
  Future<String?> getDirectoryPath({
    String? title,
  }) async =>
      throw UnimplementedError('getDirectoryPath() has not been implemented.');

  /// Picks one file, or several when [allowMultiple] is true.
  ///
  /// Returns `null` when the user cancels the dialog. File contents are read
  /// on demand through [PlatformFile.readAsBytes].
  Future<FilePickerResult?> pickFiles({
    String? dialogTitle,
    String? initialDirectory,
    FileType type = FileType.any,
    List<String>? allowedExtensions,
    Function(FilePickerStatus)? onFileLoading,
    bool allowMultiple = false,
  }) async =>
      throw UnimplementedError('pickFiles() has not been implemented.');

  /// Saves [bytes] as [fileName] and returns the saved file's URI, or `null`
  /// when the user cancels the dialog.
  Future<Uri?> saveFile({
    required String fileName,
    required Uint8List bytes,
    String mimeType = 'application/octet-stream',
    String? dialogTitle,
    String? initialDirectory,
  }) async =>
      throw UnimplementedError('saveFile() has not been implemented.');
}
