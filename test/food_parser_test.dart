import 'package:flutter_test/flutter_test.dart';
import 'package:mymooscles/food_db.dart';

void main() {
  test('frases reais do diário', () {
    final m = parseMeal('Pão francês com omelete (2 ovos) + 1/2 fatia de peito de frango + 1/2 fatia de queijo');
    expect(m.unknown, isEmpty, reason: m.unknown.map((e) => e.text).join('|'));
    final names = m.known.map((e) => e.food!.name).toList();
    expect(names, containsAll(['Pão francês', 'Ovo', 'Frango', 'Queijo minas']));
    expect(m.known.firstWhere((e) => e.food!.name == 'Ovo').grams, 100);
    expect(m.kcal, inInclusiveRange(330, 400));
  });

  test('whey em dosadores', () {
    final m = parseMeal('1 copo de iogurte com 2 scoops de whey');
    final whey = m.known.firstWhere((e) => e.food!.name == 'Whey protein');
    expect(whey.grams, 40);
    expect(whey.protein, closeTo(26, 0.5));
    expect(m.known.firstWhere((e) => e.food!.name == 'Iogurte natural').grams, 200);
  });

  test('café da manhã não vira café', () {
    final m = parseMeal('no café da manhã comi 1 pão e 2 ovos mexidos');
    final names = m.known.map((e) => e.food!.name).toList();
    expect(names, ['Pão francês', 'Ovo']);
  });

  test('quantidades por extenso, colheres e gramas', () {
    final m = parseMeal('duas colheres de arroz, uma concha de feijão e 120g de frango');
    expect(m.unknown, isEmpty);
    expect(m.known[0].grams, 50);
    expect(m.known[1].grams, 100);
    expect(m.known[2].grams, 120);
    expect(m.protein, closeTo(1.25 + 4.8 + 38.4, 0.5));
  });

  test('plural, meia lata e margarina pequena', () {
    final m = parseMeal('2 bananas; meia lata de atum; 1 colher pequena de margarina');
    expect(m.known[0].grams, 140);
    expect(m.known[1].grams, 60);
    expect(m.known[2].grams, closeTo(4.8, 0.01));
  });

  test('besteiras e desconhecidos', () {
    final m = parseMeal('1 pacote de salgadinho e 2 pedaços de chocolate e um tal de xpto');
    expect(m.known.length, 2);
    expect(m.unknown.length, 1);
    expect(m.kcal, greaterThan(400));
  });

  test('pão de queijo não vira pão + queijo', () {
    final m = parseMeal('3 pães de queijo');
    expect(m.known.single.food!.name, 'Pão de queijo');
    expect(m.known.single.grams, 90);
  });
}
