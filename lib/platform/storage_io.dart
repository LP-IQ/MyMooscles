import 'dart:io';

import 'package:path_provider/path_provider.dart';

/// Arquivo JSON no armazenamento interno do app (mantido nas atualizações do APK).
File? _cached;

Future<File> _file() async {
  final c = _cached;
  if (c != null) return c;
  final dir = await getApplicationDocumentsDirectory();
  return _cached = File('${dir.path}/mymooscles_data.json');
}

Future<String?> readStored() async {
  final f = await _file();
  return await f.exists() ? f.readAsString() : null;
}

/// Grava num arquivo temporário e troca de nome: nunca fica um arquivo pela metade.
Future<void> writeStored(String text) async {
  final f = await _file();
  final tmp = File('${f.path}.tmp');
  await tmp.writeAsString(text, flush: true);
  await tmp.rename(f.path);
}

/// Guarda uma cópia de dados que não puderam ser lidos.
Future<void> keepCorrupt(String text) async {
  final f = await _file();
  await File('${f.parent.path}/mymooscles_data_erro_${DateTime.now().millisecondsSinceEpoch}.json')
      .writeAsString(text);
}
