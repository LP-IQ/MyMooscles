// Cronômetro de descanso fora da tela do app.
// Android: notificação com contagem regressiva (tela bloqueada) + aviso no fim.
// Web/iPhone: tela ligada durante o treino + bipe no fim do descanso.
export 'platform/rest_alert_io.dart' if (dart.library.js_interop) 'platform/rest_alert_web.dart';
