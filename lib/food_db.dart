// Banco de alimentos comuns e leitor de texto livre ("2 ovos e 1 pão francês").
// Valores aproximados por 100 g (base TACO e rótulos comuns). Tudo offline.

/// Um alimento: kcal e proteína por 100 g, nomes que a pessoa usa e o peso das medidas caseiras.
class FoodItem {
  final String name;
  final List<String> aliases; // sem acento, minúsculo
  final double kcal100;
  final double protein100;
  final String unit; // medida padrão quando só vem o número ("2 ovos")
  final Map<String, double> units; // gramas por medida
  const FoodItem(this.name, this.aliases, this.kcal100, this.protein100, this.unit, this.units);

  double get unitGrams => units[unit] ?? 100;
}

/// Medidas genéricas, para quando o alimento não tem a medida própria.
const Map<String, double> genericUnits = {
  'unidade': 100,
  'colher': 15,
  'colher_cha': 5,
  'concha': 100,
  'fatia': 25,
  'copo': 200,
  'xicara': 160,
  'caneca': 250,
  'prato': 300,
  'porcao': 100,
  'pedaco': 50,
  'pote': 170,
  'lata': 300,
  'dosador': 20,
  'pacote': 50,
  'punhado': 30,
  'bife': 100,
  'escumadeira': 90,
  'pegador': 110,
  'barra': 90,
};

const List<FoodItem> foodDb = [
  // Pães e cereais
  FoodItem('Pão francês', ['pao frances', 'paes franceses', 'pao de sal', 'paozinho', 'pao', 'paes'], 300, 8, 'unidade', {'unidade': 50, 'fatia': 25}),
  FoodItem('Pão de forma / integral', ['pao de forma', 'paes de forma', 'pao integral', 'pao de leite', 'fatia de pao'], 250, 10, 'fatia', {'fatia': 25, 'unidade': 25}),
  FoodItem('Pão de queijo', ['pao de queijo', 'paes de queijo'], 330, 5, 'unidade', {'unidade': 30}),
  FoodItem('Tapioca', ['tapioca', 'goma de tapioca', 'goma'], 240, 0.2, 'unidade', {'unidade': 50, 'colher': 15}),
  FoodItem('Cuscuz', ['cuscuz'], 113, 2.2, 'porcao', {'porcao': 150, 'prato': 250, 'fatia': 100}),
  FoodItem('Aveia', ['aveia'], 394, 14, 'colher', {'colher': 15}),
  FoodItem('Granola', ['granola'], 420, 9, 'colher', {'colher': 15}),
  FoodItem('Arroz cozido', ['arroz'], 128, 2.5, 'porcao', {'colher': 25, 'escumadeira': 90, 'porcao': 100, 'prato': 200, 'concha': 100}),
  FoodItem('Feijão cozido', ['feijao', 'feijoada'], 76, 4.8, 'concha', {'concha': 100, 'colher': 20, 'porcao': 100, 'prato': 250}),
  FoodItem('Macarrão cozido', ['macarrao', 'massa', 'espaguete', 'lasanha', 'nhoque'], 130, 4.5, 'prato', {'pegador': 110, 'prato': 220, 'porcao': 150, 'colher': 30}),
  FoodItem('Yakisoba', ['yakisoba'], 140, 6.5, 'prato', {'prato': 400, 'porcao': 300}),
  FoodItem('Batata cozida', ['batata cozida', 'pure', 'batata'], 70, 1.5, 'porcao', {'unidade': 140, 'porcao': 150, 'colher': 40}),
  FoodItem('Batata frita', ['batata frita', 'fritas'], 270, 4, 'porcao', {'porcao': 120}),
  FoodItem('Mandioca', ['mandioca', 'aipim', 'macaxeira'], 125, 0.6, 'porcao', {'porcao': 150, 'pedaco': 80}),
  // Proteínas
  FoodItem('Ovo', ['ovos', 'ovo', 'omelete', 'omelet', 'ovo mexido', 'ovos mexidos'], 146, 13, 'unidade', {'unidade': 50}),
  FoodItem('Clara de ovo', ['clara', 'claras'], 52, 11, 'unidade', {'unidade': 33}),
  FoodItem('Frango', ['frango', 'peito de frango', 'file de frango', 'bife de frango', 'frango desfiado', 'sobrecoxa', 'coxa'], 159, 32, 'bife', {'bife': 100, 'file': 100, 'porcao': 100, 'colher': 25, 'fatia': 15, 'pedaco': 60, 'prato': 150}),
  FoodItem('Frango empanado', ['frango empanado', 'empanado', 'nuggets', 'nugget'], 250, 16, 'bife', {'bife': 100, 'unidade': 20, 'porcao': 100}),
  FoodItem('Carne bovina', ['carne', 'bife', 'patinho', 'alcatra', 'contra file', 'maminha', 'carne de panela', 'picanha'], 219, 32, 'bife', {'bife': 100, 'porcao': 100, 'pedaco': 60, 'colher': 25, 'fatia': 50}),
  FoodItem('Carne moída', ['carne moida', 'moida'], 212, 26, 'porcao', {'colher': 25, 'porcao': 100}),
  FoodItem('Peixe / tilápia', ['peixe', 'tilapia', 'iscas de tilapia', 'merluza', 'salmao', 'file de peixe'], 128, 26, 'file', {'file': 100, 'porcao': 100, 'pedaco': 60}),
  FoodItem('Atum em lata', ['atum'], 116, 26, 'lata', {'lata': 120, 'colher': 20}),
  FoodItem('Sardinha em lata', ['sardinha'], 208, 24, 'lata', {'lata': 90, 'unidade': 25}),
  FoodItem('Presunto', ['presunto'], 94, 14, 'fatia', {'fatia': 15}),
  FoodItem('Peito de peru', ['peito de peru', 'peru'], 110, 18, 'fatia', {'fatia': 15}),
  FoodItem('Queijo minas', ['queijo minas', 'queijo branco', 'queijo frescal', 'queijo'], 264, 17, 'fatia', {'fatia': 30}),
  FoodItem('Mussarela', ['mussarela', 'mucarela', 'muzzarela', 'queijo prato'], 330, 22, 'fatia', {'fatia': 20}),
  FoodItem('Requeijão light', ['requeijao light'], 180, 10, 'colher', {'colher': 15}),
  FoodItem('Requeijão', ['requeijao'], 260, 9, 'colher', {'colher': 15}),
  FoodItem('Whey protein', ['whey', 'scoop', 'scoops'], 385, 65, 'dosador', {'dosador': 20, 'scoop': 20, 'porcao': 40, 'medida': 20}),
  FoodItem('Iogurte natural', ['iogurte natural', 'iogurte', 'coalhada'], 51, 4, 'pote', {'pote': 170, 'copo': 200}),
  FoodItem('Leite', ['leite'], 61, 3.2, 'copo', {'copo': 200, 'xicara': 160, 'caneca': 250}),
  FoodItem('Leite desnatado', ['leite desnatado'], 35, 3.4, 'copo', {'copo': 200, 'xicara': 160, 'caneca': 250}),
  FoodItem('Amendoim', ['amendoim'], 580, 26, 'punhado', {'punhado': 30, 'colher': 15}),
  FoodItem('Pasta de amendoim', ['pasta de amendoim'], 600, 25, 'colher', {'colher': 15}),
  // Frutas, verduras
  FoodItem('Banana', ['banana'], 98, 1.3, 'unidade', {'unidade': 70}),
  FoodItem('Maçã', ['maca'], 56, 0.3, 'unidade', {'unidade': 130}),
  FoodItem('Laranja', ['laranja', 'mexerica', 'tangerina'], 40, 1, 'unidade', {'unidade': 140}),
  FoodItem('Mamão', ['mamao'], 40, 0.5, 'fatia', {'fatia': 150, 'unidade': 300}),
  FoodItem('Fruta', ['fruta', 'manga', 'abacaxi', 'melancia', 'uva', 'pera', 'morango', 'goiaba', 'kiwi'], 55, 0.7, 'porcao', {'porcao': 130, 'unidade': 120, 'fatia': 150}),
  FoodItem('Salada', ['salada', 'alface', 'tomate', 'pepino', 'rucula', 'agriao'], 15, 1, 'prato', {'prato': 100, 'porcao': 80}),
  FoodItem('Legumes', ['legumes', 'brocolis', 'cenoura', 'abobrinha', 'chuchu', 'vagem', 'couve', 'abobora'], 40, 1.5, 'porcao', {'porcao': 100, 'colher': 25, 'prato': 150}),
  // Gorduras e doces
  FoodItem('Margarina / manteiga', ['margarina', 'manteiga'], 600, 0, 'colher_cha', {'colher_cha': 5, 'colher': 8}),
  FoodItem('Azeite / óleo', ['azeite', 'oleo'], 884, 0, 'colher_cha', {'colher_cha': 4, 'colher': 8}),
  FoodItem('Açúcar', ['acucar'], 387, 0, 'colher_cha', {'colher_cha': 5, 'colher': 12}),
  FoodItem('Doce de leite', ['doce de leite'], 306, 5.5, 'colher', {'colher': 20}),
  FoodItem('Chocolate', ['chocolate', 'bombom', 'barra de chocolate', 'kitkat', 'trufa'], 540, 7, 'pedaco', {'pedaco': 25, 'barra': 90, 'unidade': 22, 'quadrado': 5}),
  FoodItem('Salgadinho', ['salgadinho', 'chips', 'doritos', 'ruffles', 'batata chips', 'cheetos'], 520, 6, 'pacote', {'pacote': 45, 'punhado': 25}),
  FoodItem('Biscoito', ['biscoito', 'bolacha', 'cookie', 'cookies', 'biscoito recheado'], 470, 6, 'unidade', {'unidade': 12, 'pacote': 130}),
  FoodItem('Bolo', ['bolo'], 360, 5, 'fatia', {'fatia': 65, 'pedaco': 50}),
  FoodItem('Brownie', ['brownie'], 450, 5, 'unidade', {'unidade': 60, 'pedaco': 50}),
  FoodItem('Sorvete', ['sorvete', 'picole', 'acai'], 200, 3, 'porcao', {'porcao': 150, 'unidade': 70, 'copo': 300, 'pote': 200}),
  // Lanches e pratos prontos
  FoodItem('Pizza', ['pizza'], 260, 11, 'fatia', {'fatia': 110, 'pedaco': 110}),
  FoodItem('Hambúrguer (lanche)', ['hamburguer', 'x-burguer', 'x burguer', 'sanduiche de lanchonete'], 250, 13, 'unidade', {'unidade': 200}),
  FoodItem('Salgado frito', ['salgado', 'coxinha', 'pastel', 'esfiha', 'kibe', 'empada'], 290, 9, 'unidade', {'unidade': 100}),
  FoodItem('Prato do RU / bandejão', ['bandejao', 'bandeco', 'almoco do ru', 'prato do ru', 'ru', 'prato feito', 'marmita', 'pf'], 217, 8.5, 'prato', {'prato': 300, 'porcao': 300, 'unidade': 300}),
  FoodItem('Sopa', ['sopa', 'caldo'], 50, 2.5, 'prato', {'prato': 300, 'concha': 150}),
  // Bebidas
  FoodItem('Café sem açúcar', ['cafe'], 2, 0.2, 'xicara', {'xicara': 50, 'caneca': 200, 'copo': 150}),
  FoodItem('Refrigerante', ['refrigerante', 'refri', 'coca', 'guarana'], 40, 0, 'lata', {'lata': 350, 'copo': 250}),
  FoodItem('Suco', ['suco'], 45, 0.5, 'copo', {'copo': 250}),
  FoodItem('Cerveja', ['cerveja', 'chopp', 'chope'], 41, 0.3, 'lata', {'lata': 350, 'copo': 300, 'garrafa': 600}),
];

/// Um item reconhecido no texto.
class ParsedFood {
  final String text; // trecho original
  final FoodItem? food; // null = não reconhecido
  final double grams;
  final String amount; // descrição curta da quantidade ("2 unidades", "100 g")
  const ParsedFood(this.text, this.food, this.grams, this.amount);

  double get kcal => food == null ? 0.0 : food!.kcal100 * grams / 100;
  double get protein => food == null ? 0.0 : food!.protein100 * grams / 100;
}

class ParsedMeal {
  final List<ParsedFood> items;
  const ParsedMeal(this.items);
  List<ParsedFood> get known => items.where((i) => i.food != null).toList();
  List<ParsedFood> get unknown => items.where((i) => i.food == null).toList();
  double get kcal => known.fold(0.0, (a, i) => a + i.kcal);
  double get protein => known.fold(0.0, (a, i) => a + i.protein);
}

/// minúsculas e sem acento
String normalizeText(String s) {
  const from = 'áàâãäéèêëíìîïóòôõöúùûüçñ';
  const to = 'aaaaaeeeeiiiiooooouuuucn';
  final b = StringBuffer();
  for (final ch in s.toLowerCase().split('')) {
    final i = from.indexOf(ch);
    b.write(i >= 0 ? to[i] : ch);
  }
  return b.toString();
}

const Map<String, double> _numberWords = {
  'um': 1,
  'uma': 1,
  'meio': 0.5,
  'meia': 0.5,
  'metade': 0.5,
  'dois': 2,
  'duas': 2,
  'tres': 3,
  'quatro': 4,
  'cinco': 5,
  'seis': 6,
  'sete': 7,
  'oito': 8,
  'nove': 9,
  'dez': 10,
};

// medida → chave (ordem importa: frases mais longas primeiro)
const List<(String, String)> _unitWords = [
  ('colheres de cha', 'colher_cha'),
  ('colher de cha', 'colher_cha'),
  ('colherzinha', 'colher_cha'),
  ('colheres de sopa', 'colher'),
  ('colher de sopa', 'colher'),
  ('colheres', 'colher'),
  ('colher', 'colher'),
  ('col', 'colher'),
  ('quilos', 'kg'),
  ('quilo', 'kg'),
  ('kg', 'kg'),
  ('gramas', 'g'),
  ('grama', 'g'),
  ('gr', 'g'),
  ('g', 'g'),
  ('ml', 'ml'),
  ('litros', 'l'),
  ('litro', 'l'),
  ('conchas', 'concha'),
  ('concha', 'concha'),
  ('fatias', 'fatia'),
  ('fatia', 'fatia'),
  ('xicaras', 'xicara'),
  ('xicara', 'xicara'),
  ('copos', 'copo'),
  ('copo', 'copo'),
  ('canecas', 'caneca'),
  ('caneca', 'caneca'),
  ('unidades', 'unidade'),
  ('unidade', 'unidade'),
  ('un', 'unidade'),
  ('potes', 'pote'),
  ('pote', 'pote'),
  ('potinho', 'pote'),
  ('latas', 'lata'),
  ('lata', 'lata'),
  ('scoops', 'dosador'),
  ('scoop', 'dosador'),
  ('dosadores', 'dosador'),
  ('dosador', 'dosador'),
  ('medidas', 'dosador'),
  ('medida', 'dosador'),
  ('pratos', 'prato'),
  ('prato', 'prato'),
  ('porcoes', 'porcao'),
  ('porcao', 'porcao'),
  ('pedacos', 'pedaco'),
  ('pedaco', 'pedaco'),
  ('pedacinho', 'pedaco'),
  ('bifes', 'bife'),
  ('bife', 'bife'),
  ('files', 'file'),
  ('file', 'file'),
  ('pacotes', 'pacote'),
  ('pacote', 'pacote'),
  ('saco', 'pacote'),
  ('punhados', 'punhado'),
  ('punhado', 'punhado'),
  ('escumadeiras', 'escumadeira'),
  ('escumadeira', 'escumadeira'),
  ('pegadores', 'pegador'),
  ('pegador', 'pegador'),
  ('barras', 'barra'),
  ('barra', 'barra'),
  ('quadradinhos', 'quadrado'),
  ('quadrado', 'quadrado'),
  ('garrafa', 'garrafa'),
];

const Map<String, String> _unitLabel = {
  'colher_cha': 'colher (chá)',
  'colher': 'colher',
  'concha': 'concha',
  'fatia': 'fatia',
  'xicara': 'xícara',
  'copo': 'copo',
  'caneca': 'caneca',
  'unidade': 'un.',
  'pote': 'pote',
  'lata': 'lata',
  'dosador': 'dosador',
  'prato': 'prato',
  'porcao': 'porção',
  'pedaco': 'pedaço',
  'bife': 'bife',
  'file': 'filé',
  'pacote': 'pacote',
  'punhado': 'punhado',
  'escumadeira': 'escumadeira',
  'pegador': 'pegador',
  'barra': 'barra',
  'quadrado': 'quadrado',
  'garrafa': 'garrafa',
};

bool _hasWord(String text, String phrase) {
  final re = RegExp('(^|[^a-z])${RegExp.escape(phrase)}(\$|[^a-z])');
  return re.hasMatch(text);
}

/// Como _hasWord, aceitando plural (s / es) no fim.
bool _hasFoodWord(String text, String phrase) {
  final re = RegExp('(^|[^a-z])${RegExp.escape(phrase)}(s|es)?(\$|[^a-z])');
  return re.hasMatch(text);
}

/// Palavras de contexto que não são comida ("café da manhã" não é café).
const List<String> _noise = [
  'cafe da manha',
  'lanche da tarde',
  'pos treino',
  'pre treino',
  'no almoco',
  'almoco',
  'no jantar',
  'jantar',
  'no lanche',
  'lanche',
  'ceia',
  'comi',
  'tomei',
  'bebi',
  'hoje',
  'agora',
  'de manha',
];

String _stripNoise(String chunk) {
  var c = chunk;
  for (final n in _noise) {
    c = c.replaceAll(RegExp('(^|[^a-z])${RegExp.escape(n)}(\$|[^a-z])'), ' ');
  }
  return c.replaceAll(RegExp(r'\s+'), ' ').trim();
}

/// Alimento com o nome mais longo encontrado no trecho.
FoodItem? matchFood(String chunk) {
  FoodItem? best;
  var bestLen = 0;
  for (final f in foodDb) {
    for (final a in f.aliases) {
      if (a.length > bestLen && _hasFoodWord(chunk, a)) {
        best = f;
        bestLen = a.length;
      }
    }
  }
  return best;
}

double? _quantity(String chunk) {
  // 1/2, ½, 1,5, 2.5, 3
  final frac = RegExp(r'(\d+)\s*/\s*(\d+)').firstMatch(chunk);
  if (frac != null) {
    final a = double.parse(frac.group(1)!);
    final b = double.parse(frac.group(2)!);
    if (b > 0) return a / b;
  }
  if (chunk.contains('½')) return 0.5;
  final m = RegExp(r'(\d+(?:[.,]\d+)?)').firstMatch(chunk);
  if (m != null) return double.parse(m.group(1)!.replaceAll(',', '.'));
  for (final w in chunk.split(RegExp(r'[^a-z]+'))) {
    final v = _numberWords[w];
    if (v != null) return v;
  }
  return null;
}

String? _unit(String chunk) {
  for (final (w, key) in _unitWords) {
    // "100g" junto também vale
    if (_hasWord(chunk, w) || RegExp('\\d${RegExp.escape(w)}(\$|[^a-z])').hasMatch(chunk)) return key;
  }
  return null;
}

String _fmt(double v) {
  if (v == v.roundToDouble()) return v.toInt().toString();
  if (v == 0.5) return '½';
  return v.toStringAsFixed(1).replaceAll('.', ',');
}

/// Lê um trecho ("2 ovos mexidos", "100 g de frango", "meia lata de atum").
ParsedFood parseChunk(String original) {
  final chunk = _stripNoise(normalizeText(original));
  final food = matchFood(chunk);
  if (food == null) return ParsedFood(original.trim(), null, 0, '');
  final qty = _quantity(chunk) ?? 1;
  final unit = _unit(chunk);
  double factor = 1;
  if (RegExp(r'(^|[^a-z])(pequen[oa]s?|rasa|rasas)([^a-z]|$)').hasMatch(chunk)) factor = 0.6;
  if (RegExp(r'(^|[^a-z])(chei[oa]s?|grandes?)([^a-z]|$)').hasMatch(chunk)) factor = 1.5;
  double grams;
  String amount;
  if (unit == 'g' || unit == 'ml') {
    grams = qty;
    amount = '${_fmt(qty)} ${unit == 'g' ? 'g' : 'ml'}';
  } else if (unit == 'kg' || unit == 'l') {
    grams = qty * 1000;
    amount = '${_fmt(qty)} ${unit == 'kg' ? 'kg' : 'L'}';
  } else {
    final u = unit ?? food.unit;
    final per = food.units[u] ?? genericUnits[u] ?? food.unitGrams;
    grams = qty * per * factor;
    amount = '${_fmt(qty)} ${_unitLabel[u] ?? u}';
  }
  return ParsedFood(original.trim(), food, grams, amount);
}

/// Divide o texto em itens ("pão com 2 ovos e café") e lê cada um.
ParsedMeal parseMeal(String text) {
  final t = text.replaceAll(RegExp(r'[()\[\]]'), ' ');
  final parts = t
      .split(RegExp(r'\s*(?:,|;|\+|\n|\s+e\s+|\s+com\s+|\s+mais\s+)\s*', caseSensitive: false))
      .map((p) => p.trim())
      .where((p) => p.isNotEmpty)
      .toList();
  final items = <ParsedFood>[];
  for (final p in parts) {
    final item = parseChunk(p);
    // Sobra só de quantidade ("2") junta com o próximo trecho.
    if (item.food == null && RegExp(r'^[\d\s/.,½]+$').hasMatch(p)) continue;
    // "nada", "só isso" e afins não viram item desconhecido.
    if (item.food == null && RegExp(r'^(so|so isso|nada|isso|tambem|depois|antes|de|da|do)$').hasMatch(normalizeText(p))) {
      continue;
    }
    items.add(item);
  }
  return ParsedMeal(items);
}
