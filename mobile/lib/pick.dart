import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';

import 'format.dart';
import 'models.dart';

class PickedMedia {
  PickedMedia({required this.bytes, required this.name});
  final Uint8List bytes;
  final String name;
}

Future<PickedMedia?> pickMedia({required FileType type}) async {
  final file = await FilePicker.pickFile(type: type);
  if (file == null) return null;
  final bytes = await file.readAsBytes();
  if (bytes.isEmpty) {
    throw LoveStoryException('Rasm yoki video tanlang');
  }
  return PickedMedia(bytes: bytes, name: file.name);
}

Future<PickedMedia?> pickImage() => pickMedia(type: FileType.image);

Future<PickedMedia?> pickVideo() => pickMedia(type: FileType.video);

Future<PickedMedia?> pickMemoryMedia() => pickMedia(type: FileType.media);

String titleFromFile(String name) {
  final stripped = name.replaceAll(RegExp(r'\.[^.]+$'), '').trim();
  return stripped.isEmpty ? 'Yangi xotira' : stripped;
}

bool pickedIsVideo(PickedMedia media) => isVideoName(media.name);
