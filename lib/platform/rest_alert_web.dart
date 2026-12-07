import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:flutter/foundation.dart';

/// Versão web (iPhone e navegador): o Safari não deixa um site mostrar contagem na
/// tela bloqueada. Em troca, a tela fica ligada durante o treino (Wake Lock) e um
/// bipe toca no fim do descanso enquanto o app está aberto.
class RestAlert {
  RestAlert._();
  static final RestAlert instance = RestAlert._();

  bool get lockScreen => false;

  JSObject? _audio; // AudioContext
  final List<JSObject> _beeps = []; // ganhos agendados (desconectar = cancelar)
  JSObject? _wakeSentinel;
  bool _wantAwake = false;

  Future<void> init() async {}

  Future<bool> notificationsAllowed() async => true;

  Future<bool> askPermission() async => true;

  /// Mantém a tela ligada enquanto o treino está aberto.
  Future<void> keepScreenOn(bool on) async {
    _wantAwake = on;
    try {
      if (on) {
        if (_wakeSentinel != null && !(_wakeSentinel!.getProperty<JSBoolean?>('released'.toJS)?.toDart ?? true)) {
          return;
        }
        final nav = globalContext.getProperty<JSObject?>('navigator'.toJS);
        final lock = nav?.getProperty<JSObject?>('wakeLock'.toJS);
        if (lock == null) return;
        final p = lock.callMethod<JSPromise<JSObject>>('request'.toJS, 'screen'.toJS);
        _wakeSentinel = await p.toDart;
      } else {
        final s = _wakeSentinel;
        _wakeSentinel = null;
        if (s != null) await s.callMethod<JSPromise<JSAny?>>('release'.toJS).toDart;
      }
    } catch (e) {
      debugPrint('Wake lock indisponível: $e');
    }
  }

  JSObject? _context() {
    if (_audio != null) return _audio;
    final ctor = globalContext.getProperty<JSFunction?>('AudioContext'.toJS) ??
        globalContext.getProperty<JSFunction?>('webkitAudioContext'.toJS);
    if (ctor == null) return null;
    return _audio = ctor.callAsConstructor<JSObject>();
  }

  /// Agenda 3 bipes curtos para o fim do descanso. Chamado no toque da série,
  /// que é o gesto que o Safari exige para liberar o som.
  Future<void> start(int seconds, String label) async {
    _cancelBeeps();
    if (_wantAwake) keepScreenOn(true);
    if (seconds <= 0) return;
    try {
      final ctx = _context();
      if (ctx == null) return;
      ctx.callMethod<JSAny?>('resume'.toJS);
      final now = ctx.getProperty<JSNumber>('currentTime'.toJS).toDartDouble;
      final dest = ctx.getProperty<JSObject>('destination'.toJS);
      for (var i = 0; i < 3; i++) {
        final t = now + seconds + i * 0.35;
        final osc = ctx.callMethod<JSObject>('createOscillator'.toJS);
        final gain = ctx.callMethod<JSObject>('createGain'.toJS);
        osc.getProperty<JSObject>('frequency'.toJS).setProperty('value'.toJS, (i == 2 ? 1175 : 880).toJS);
        gain.getProperty<JSObject>('gain'.toJS).setProperty('value'.toJS, 0.35.toJS);
        osc.callMethod<JSAny?>('connect'.toJS, gain);
        gain.callMethod<JSAny?>('connect'.toJS, dest);
        osc.callMethod<JSAny?>('start'.toJS, t.toJS);
        osc.callMethod<JSAny?>('stop'.toJS, (t + 0.22).toJS);
        _beeps.add(gain);
      }
    } catch (e) {
      debugPrint('Som indisponível: $e');
    }
  }

  void _cancelBeeps() {
    for (final g in _beeps) {
      try {
        g.callMethod<JSAny?>('disconnect'.toJS);
      } catch (_) {}
    }
    _beeps.clear();
  }

  Future<void> stop() async => _cancelBeeps();
}
