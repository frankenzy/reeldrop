import 'dart:io';
import 'dart:typed_data';

/// Contrôle structurel d'un MP4 : les boîtes de premier niveau doivent couvrir
/// exactement le fichier et inclure ftyp, moov et mdat. Détecte un fichier
/// tronqué ou une page HTML ; ne décode pas les images.
Future<List<String>> verifyMp4(File file) async {
  final length = await file.length();
  final raf = await file.open();
  final types = <String>[];
  try {
    var offset = 0;
    while (offset < length) {
      await raf.setPosition(offset);
      final head = await raf.read(16);
      if (head.length < 8) throw const FormatException('En-tête MP4 tronqué');
      final data = ByteData.sublistView(head);
      var size = data.getUint32(0);
      final type = String.fromCharCodes(head, 4, 8);
      if (size == 1) {
        if (head.length < 16) {
          throw const FormatException('En-tête MP4 tronqué');
        }
        size = data.getUint64(8);
      } else if (size == 0) {
        size = length - offset;
      }
      if (size < 8 || offset + size > length) {
        throw FormatException('Boîte MP4 « $type » invalide ou tronquée');
      }
      types.add(type);
      offset += size;
    }
  } finally {
    await raf.close();
  }
  for (final required in const ['ftyp', 'moov', 'mdat']) {
    if (!types.contains(required)) {
      throw FormatException('Boîte MP4 « $required » absente');
    }
  }
  return types;
}
