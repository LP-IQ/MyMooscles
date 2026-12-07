import 'package:flutter/material.dart';

/// Um tema visual do MyMooscles: cores, cantos, bordas, sombra e fontes.
class MooTheme {
  final String key;
  final String label;
  final String description;
  final Brightness brightness;
  final Color bg; // fundo da tela
  final Color surf; // cartões
  final Color surf2; // campos, pílulas, áreas internas
  final Color line; // bordas
  final Color text;
  final Color muted;
  final Color acc; // destaque
  final Color onAcc; // texto sobre o destaque
  final Color good; // "subir carga"
  final Color shadow; // sombra "carimbada" (temas Moo)
  final Color navBg;
  final Color tint; // caixa de sugestão
  final double radius;
  final double radiusSmall;
  final double borderWidth;
  final double shadowOffset;
  final String bodyFont;
  final String headFont;
  final bool cardGreeting;

  const MooTheme({
    required this.key,
    required this.label,
    required this.description,
    required this.brightness,
    required this.bg,
    required this.surf,
    required this.surf2,
    required this.line,
    required this.text,
    required this.muted,
    required this.acc,
    required this.onAcc,
    required this.good,
    required this.shadow,
    required this.navBg,
    required this.tint,
    required this.radius,
    required this.radiusSmall,
    required this.borderWidth,
    required this.shadowOffset,
    required this.bodyFont,
    required this.headFont,
    required this.cardGreeting,
  });

  bool get isDark => brightness == Brightness.dark;

  /// Fundo e texto do cronômetro de descanso (temas escuros sem borda usam o destaque).
  bool get _accentTimer => isDark && borderWidth == 0;
  Color get timerBg => _accentTimer ? acc : text;
  Color get timerFg => _accentTimer ? onAcc : bg;

  /// Mesmo tema com outra cor de destaque.
  MooTheme withAccent(Color a) {
    final on = a.computeLuminance() > 0.4 ? const Color(0xFF111111) : const Color(0xFFFFFFFF);
    return MooTheme(
      key: key,
      label: label,
      description: description,
      brightness: brightness,
      bg: bg,
      surf: surf,
      surf2: surf2,
      line: line,
      text: text,
      muted: muted,
      acc: a,
      onAcc: on,
      good: good,
      shadow: shadow == acc ? a : shadow,
      navBg: navBg,
      tint: isDark ? Color.alphaBlend(a.withValues(alpha: 0.12), surf) : tint,
      radius: radius,
      radiusSmall: radiusSmall,
      borderWidth: borderWidth,
      shadowOffset: shadowOffset,
      bodyFont: bodyFont,
      headFont: headFont,
      cardGreeting: cardGreeting,
    );
  }

  Border? get border => borderWidth > 0 ? Border.all(color: line, width: borderWidth) : null;

  List<BoxShadow>? shadowFor([double? offset]) {
    final o = offset ?? shadowOffset;
    if (o <= 0) return null;
    return [BoxShadow(color: shadow, offset: Offset(o, o))];
  }

  BoxDecoration card({Color? color}) => BoxDecoration(
        color: color ?? surf,
        borderRadius: BorderRadius.circular(radius),
        border: border,
        boxShadow: shadowFor(),
      );

  TextStyle head(double size, {FontWeight weight = FontWeight.w700, Color? color}) => TextStyle(
        fontFamily: headFont,
        fontSize: size,
        fontWeight: weight,
        color: color ?? text,
        height: 1.15,
      );

  TextStyle body(double size, {FontWeight weight = FontWeight.w400, Color? color, double? height}) => TextStyle(
        fontFamily: bodyFont,
        fontSize: size,
        fontWeight: weight,
        color: color ?? text,
        height: height,
      );

  TextStyle kicker() => body(12, weight: FontWeight.w700, color: muted).copyWith(letterSpacing: 0.8);

  InputDecoration input(String label, {String? suffix, String? hint, bool dense = false}) {
    OutlineInputBorder b(Color c, double w) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusSmall),
          borderSide: BorderSide(color: c, width: w),
        );
    final bw = borderWidth >= 2 ? 2.0 : 1.0;
    return InputDecoration(
      labelText: label,
      hintText: hint,
      suffixText: suffix,
      isDense: dense,
      filled: true,
      fillColor: surf2,
      labelStyle: body(14, color: muted),
      floatingLabelStyle: body(14, weight: FontWeight.w600, color: acc),
      hintStyle: body(14, color: muted),
      suffixStyle: body(14, color: muted),
      border: b(line, bw),
      enabledBorder: b(borderWidth >= 2 ? line : (isDark ? const Color(0xFF3A3F48) : line), bw),
      focusedBorder: b(acc, 2),
    );
  }

  ThemeData toThemeData() {
    final scheme = ColorScheme(
      brightness: brightness,
      primary: acc,
      onPrimary: onAcc,
      secondary: acc,
      onSecondary: onAcc,
      error: const Color(0xFFD32F2F),
      onError: Colors.white,
      surface: surf,
      onSurface: text,
      onSurfaceVariant: muted,
      surfaceContainerLowest: surf,
      surfaceContainerLow: surf,
      surfaceContainer: surf,
      surfaceContainerHigh: surf,
      surfaceContainerHighest: surf2,
      outline: line,
      outlineVariant: isDark ? const Color(0xFF3A3F48) : const Color(0xFFE1E5EC),
      primaryContainer: surf2,
      onPrimaryContainer: text,
      secondaryContainer: surf2,
      onSecondaryContainer: text,
      tertiaryContainer: surf2,
      onTertiaryContainer: text,
      errorContainer: isDark ? const Color(0xFF5C1D1D) : const Color(0xFFFBE3E3),
      onErrorContainer: isDark ? const Color(0xFFFFDAD6) : const Color(0xFF5C1D1D),
    );
    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: bg,
      canvasColor: bg,
      dividerColor: isDark ? const Color(0xFF2E323A) : const Color(0xFFE1E5EC),
      fontFamily: bodyFont,
    );
  }
}

const mooThemes = <MooTheme>[
  MooTheme(
    key: 'moo',
    label: 'Rosa',
    description: 'Branco, preto e rosa, com bordas marcadas',
    brightness: Brightness.light,
    bg: Color(0xFFFFFFFF),
    surf: Color(0xFFFFFFFF),
    surf2: Color(0xFFF3F3F3),
    line: Color(0xFF141414),
    text: Color(0xFF141414),
    muted: Color(0xFF545454),
    acc: Color(0xFFC2185B),
    onAcc: Color(0xFFFFFFFF),
    good: Color(0xFF1B7A3E),
    shadow: Color(0xFF141414),
    navBg: Color(0xFFFFFFFF),
    tint: Color(0xFFF3F3F3),
    radius: 20,
    radiusSmall: 12,
    borderWidth: 2,
    shadowOffset: 4,
    bodyFont: 'Rubik',
    headFont: 'Rubik',
    cardGreeting: true,
  ),
  MooTheme(
    key: 'moo_noturno',
    label: 'Rosa Noturno',
    description: 'Escuro com rosa e bordas marcadas',
    brightness: Brightness.dark,
    bg: Color(0xFF121212),
    surf: Color(0xFF1C1C1C),
    surf2: Color(0xFF2A2A2A),
    line: Color(0xFFEDEDED),
    text: Color(0xFFF5F5F5),
    muted: Color(0xFFB8B8B8),
    acc: Color(0xFFFF6FA3),
    onAcc: Color(0xFF1A0A10),
    good: Color(0xFF7DDB9A),
    shadow: Color(0xFFFF6FA3),
    navBg: Color(0xFF161616),
    tint: Color(0xFF2A2A2A),
    radius: 20,
    radiusSmall: 12,
    borderWidth: 2,
    shadowOffset: 4,
    bodyFont: 'Rubik',
    headFont: 'Rubik',
    cardGreeting: true,
  ),
  MooTheme(
    key: 'noturno',
    label: 'Noturno',
    description: 'Escuro com verde-limão, cara de academia',
    brightness: Brightness.dark,
    bg: Color(0xFF0E0F12),
    surf: Color(0xFF191B20),
    surf2: Color(0xFF24272E),
    line: Color(0xFF2E323A),
    text: Color(0xFFF2F3F5),
    muted: Color(0xFFA3A9B4),
    acc: Color(0xFFC8F25A),
    onAcc: Color(0xFF10120C),
    good: Color(0xFFC8F25A),
    shadow: Color(0x00000000),
    navBg: Color(0xFF121317),
    tint: Color(0xFF20240F),
    radius: 18,
    radiusSmall: 12,
    borderWidth: 0,
    shadowOffset: 0,
    bodyFont: 'Inter',
    headFont: 'SpaceGrotesk',
    cardGreeting: false,
  ),
  MooTheme(
    key: 'claro',
    label: 'Claro',
    description: 'Branco e azul, limpo e arejado',
    brightness: Brightness.light,
    bg: Color(0xFFF2F4F7),
    surf: Color(0xFFFFFFFF),
    surf2: Color(0xFFEEF1F6),
    line: Color(0xFFE1E5EC),
    text: Color(0xFF11151C),
    muted: Color(0xFF566070),
    acc: Color(0xFF2F54EB),
    onAcc: Color(0xFFFFFFFF),
    good: Color(0xFF127A55),
    shadow: Color(0x00000000),
    navBg: Color(0xFFFFFFFF),
    tint: Color(0xFFEEF1F6),
    radius: 22,
    radiusSmall: 14,
    borderWidth: 1,
    shadowOffset: 0,
    bodyFont: 'PlusJakartaSans',
    headFont: 'PlusJakartaSans',
    cardGreeting: false,
  ),
  MooTheme(
    key: 'oceano',
    label: 'Oceano',
    description: 'Azul-marinho com ciano',
    brightness: Brightness.dark,
    bg: Color(0xFF0B1220),
    surf: Color(0xFF131C2E),
    surf2: Color(0xFF1C2840),
    line: Color(0xFF26324A),
    text: Color(0xFFEAF0FA),
    muted: Color(0xFF9AA8BF),
    acc: Color(0xFF4FC3F7),
    onAcc: Color(0xFF06131C),
    good: Color(0xFF6EE7B7),
    shadow: Color(0x00000000),
    navBg: Color(0xFF0E1626),
    tint: Color(0xFF12273A),
    radius: 18,
    radiusSmall: 12,
    borderWidth: 0,
    shadowOffset: 0,
    bodyFont: 'Inter',
    headFont: 'SpaceGrotesk',
    cardGreeting: false,
  ),
  MooTheme(
    key: 'por_do_sol',
    label: 'Pôr do sol',
    description: 'Creme e laranja, com bordas marcadas',
    brightness: Brightness.light,
    bg: Color(0xFFFFF8F0),
    surf: Color(0xFFFFFFFF),
    surf2: Color(0xFFFBEBDD),
    line: Color(0xFF1E140F),
    text: Color(0xFF1E140F),
    muted: Color(0xFF5E4B40),
    acc: Color(0xFFD84315),
    onAcc: Color(0xFFFFFFFF),
    good: Color(0xFF2E7D32),
    shadow: Color(0xFF1E140F),
    navBg: Color(0xFFFFF8F0),
    tint: Color(0xFFFBEBDD),
    radius: 18,
    radiusSmall: 12,
    borderWidth: 2,
    shadowOffset: 4,
    bodyFont: 'Rubik',
    headFont: 'Rubik',
    cardGreeting: true,
  ),
  MooTheme(
    key: 'lavanda',
    label: 'Lavanda',
    description: 'Lilás suave, cantos bem arredondados',
    brightness: Brightness.light,
    bg: Color(0xFFF5F2FA),
    surf: Color(0xFFFFFFFF),
    surf2: Color(0xFFEEE8F7),
    line: Color(0xFFE2DAF0),
    text: Color(0xFF1D1530),
    muted: Color(0xFF5F5675),
    acc: Color(0xFF6A3FC1),
    onAcc: Color(0xFFFFFFFF),
    good: Color(0xFF1B7A55),
    shadow: Color(0x00000000),
    navBg: Color(0xFFFFFFFF),
    tint: Color(0xFFEEE8F7),
    radius: 24,
    radiusSmall: 14,
    borderWidth: 1,
    shadowOffset: 0,
    bodyFont: 'PlusJakartaSans',
    headFont: 'PlusJakartaSans',
    cardGreeting: false,
  ),
  MooTheme(
    key: 'floresta',
    label: 'Floresta',
    description: 'Verde-escuro com verde-menta',
    brightness: Brightness.dark,
    bg: Color(0xFF0D1411),
    surf: Color(0xFF15201B),
    surf2: Color(0xFF1E2D26),
    line: Color(0xFF2A3B33),
    text: Color(0xFFEAF3EE),
    muted: Color(0xFF9DB3A7),
    acc: Color(0xFF7DDB9A),
    onAcc: Color(0xFF0B1A12),
    good: Color(0xFF7DDB9A),
    shadow: Color(0x00000000),
    navBg: Color(0xFF101915),
    tint: Color(0xFF183324),
    radius: 18,
    radiusSmall: 12,
    borderWidth: 0,
    shadowOffset: 0,
    bodyFont: 'Inter',
    headFont: 'SpaceGrotesk',
    cardGreeting: false,
  ),
  MooTheme(
    key: 'grafite',
    label: 'Grafite',
    description: 'Cinza e preto, minimalista',
    brightness: Brightness.light,
    bg: Color(0xFFF4F4F5),
    surf: Color(0xFFFFFFFF),
    surf2: Color(0xFFEDEDEF),
    line: Color(0xFFE2E2E6),
    text: Color(0xFF111113),
    muted: Color(0xFF5B5B63),
    acc: Color(0xFF111113),
    onAcc: Color(0xFFFFFFFF),
    good: Color(0xFF1B7A3E),
    shadow: Color(0x00000000),
    navBg: Color(0xFFFFFFFF),
    tint: Color(0xFFEDEDEF),
    radius: 14,
    radiusSmall: 10,
    borderWidth: 1,
    shadowOffset: 0,
    bodyFont: 'Inter',
    headFont: 'Inter',
    cardGreeting: false,
  ),
  MooTheme(
    key: 'preto',
    label: 'Preto total',
    description: 'Preto puro (economiza bateria em tela OLED)',
    brightness: Brightness.dark,
    bg: Color(0xFF000000),
    surf: Color(0xFF0E0E0E),
    surf2: Color(0xFF1A1A1A),
    line: Color(0xFF262626),
    text: Color(0xFFFFFFFF),
    muted: Color(0xFFA6A6A6),
    acc: Color(0xFFFF453A),
    onAcc: Color(0xFFFFFFFF),
    good: Color(0xFF4ADE80),
    shadow: Color(0x00000000),
    navBg: Color(0xFF000000),
    tint: Color(0xFF1F0E0D),
    radius: 16,
    radiusSmall: 12,
    borderWidth: 0,
    shadowOffset: 0,
    bodyFont: 'Inter',
    headFont: 'SpaceGrotesk',
    cardGreeting: false,
  ),
];

/// Cores de destaque: versão para tema claro e para tema escuro.
class AccentOption {
  final String key;
  final String label;
  final Color light;
  final Color dark;
  const AccentOption(this.key, this.label, this.light, this.dark);
}

const accentOptions = <AccentOption>[
  AccentOption('rosa', 'Rosa', Color(0xFFC2185B), Color(0xFFFF6FA3)),
  AccentOption('vermelho', 'Vermelho', Color(0xFFC62828), Color(0xFFFF6B6B)),
  AccentOption('laranja', 'Laranja', Color(0xFFD84315), Color(0xFFFFA040)),
  AccentOption('amarelo', 'Amarelo', Color(0xFF9A6700), Color(0xFFFFD54F)),
  AccentOption('limao', 'Limão', Color(0xFF4E7A00), Color(0xFFC8F25A)),
  AccentOption('verde', 'Verde', Color(0xFF2E7D32), Color(0xFF7DDB9A)),
  AccentOption('turquesa', 'Turquesa', Color(0xFF00796B), Color(0xFF4DD8C4)),
  AccentOption('ciano', 'Ciano', Color(0xFF0277BD), Color(0xFF4FC3F7)),
  AccentOption('azul', 'Azul', Color(0xFF2F54EB), Color(0xFF8AA4FF)),
  AccentOption('roxo', 'Roxo', Color(0xFF6A3FC1), Color(0xFFC792EA)),
  AccentOption('marrom', 'Café', Color(0xFF6D4C41), Color(0xFFD7B19D)),
  AccentOption('cinza', 'Cinza', Color(0xFF37474F), Color(0xFFCFD8DC)),
];

/// Tema com a cor de destaque escolhida ('' = cor própria do tema).
MooTheme themeFor(String key, [String accent = '']) {
  final base = mooThemes.firstWhere((t) => t.key == key, orElse: () => mooThemes.first);
  if (accent.isEmpty) return base;
  for (final a in accentOptions) {
    if (a.key == accent) return base.withAccent(base.isDark ? a.dark : a.light);
  }
  return base;
}

/// Disponibiliza o tema atual para qualquer tela: MooThemeScope.of(context).
class MooThemeScope extends InheritedWidget {
  final MooTheme theme;
  const MooThemeScope({super.key, required this.theme, required super.child});

  static MooTheme of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<MooThemeScope>()?.theme ?? mooThemes.first;

  @override
  bool updateShouldNotify(MooThemeScope oldWidget) => oldWidget.theme.key != theme.key;
}
