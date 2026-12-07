import 'dart:js_interop';
import 'dart:js_interop_unsafe';

/// Armazenamento do navegador (localStorage). No iPhone, adicione o app à Tela de
/// Início: assim o Safari trata como app e não apaga os dados por falta de uso.
const _key = 'mymooscles_data';

JSObject get _storage => globalContext.getProperty<JSObject>('localStorage'.toJS);

Future<String?> readStored() async =>
    _storage.callMethod<JSString?>('getItem'.toJS, _key.toJS)?.toDart;

Future<void> writeStored(String text) async {
  _storage.callMethod<JSAny?>('setItem'.toJS, _key.toJS, text.toJS);
}

Future<void> keepCorrupt(String text) async {
  try {
    _storage.callMethod<JSAny?>(
        'setItem'.toJS, '${_key}_erro_${DateTime.now().millisecondsSinceEpoch}'.toJS, text.toJS);
  } catch (_) {
    // Sem espaço: segue sem a cópia.
  }
}
