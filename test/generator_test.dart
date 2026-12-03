import 'package:flutter_test/flutter_test.dart';
import 'package:mymooscles/generator.dart';
import 'package:mymooscles/models.dart';

void main() {
  test('planos válidos para todas as combinações', () {
    final limitSets = <Set<String>>[
      {},
      {'joelho'},
      {'lombar'},
      {'ombro'},
      {'punho'},
      {'joelho', 'lombar', 'ombro', 'punho'},
    ];
    var count = 0;
    for (final days in [2, 3, 4, 5, 6]) {
      for (final eq in equipmentOptions.keys) {
        for (final exp in experienceOptions.keys) {
          for (final mins in [45, 60, 75, 90]) {
            for (final limits in limitSets) {
              final plan = generatePlan(PlanInput(
                days: days,
                minutes: mins,
                experience: exp,
                equipment: eq,
                limitations: limits,
                goal: 'recomp',
              ));
              expect(plan.length, days);
              for (final w in plan) {
                final names = w.exercises.map((e) => e.name).toList();
                expect(names.length, greaterThanOrEqualTo(4), reason: '$days $eq $exp $mins $limits ${w.name}');
                expect(names.toSet().length, names.length, reason: 'repetido em ${w.name}: $names');
                for (final e in w.exercises) {
                  final lib = exerciseLibrary.values.expand((l) => l).firstWhere((x) => x.name == e.name);
                  expect(lib.equipment.contains(eq), isTrue, reason: '${e.name} sem $eq');
                  expect(lib.avoid.intersection(limits), isEmpty, reason: '${e.name} com $limits');
                  expect(e.sets, inInclusiveRange(2, 4));
                  expect(e.repMin, lessThan(e.repMax));
                }
              }
              count++;
            }
          }
        }
      }
    }
    expect(count, greaterThan(0));
  });

  test('exemplo impresso', () {
    for (final input in const [
      PlanInput(days: 3, minutes: 60, experience: 'iniciante', equipment: 'academia', limitations: {}, goal: 'emagrecer'),
      PlanInput(days: 4, minutes: 75, experience: 'intermediario', equipment: 'pequena', limitations: {'joelho'}, goal: 'hipertrofia'),
      PlanInput(days: 5, minutes: 90, experience: 'intermediario', equipment: 'academia', limitations: {}, goal: 'recomp'),
      PlanInput(days: 3, minutes: 45, experience: 'iniciante', equipment: 'casa', limitations: {'lombar'}, goal: 'emagrecer'),
    ]) {
      // ignore: avoid_print
      print('--- ${input.days}x ${input.minutes} min ${input.experience} ${input.equipment} ${input.limitations}');
      for (final w in generatePlan(input)) {
        // ignore: avoid_print
        print('${w.code} ${w.name}: ${w.exercises.map((e) => '${e.name} ${e.sets}x${e.repMin}-${e.repMax}').join(' | ')}');
      }
    }
  });

  test('dados antigos continuam configurados; instalação nova pede cadastro', () {
    final old = Profile.fromJson({'name': 'X', 'goal': 'recomp'});
    expect(old.onboarded, isTrue);
    expect(old.limitations, isEmpty);
    final fresh = Profile(onboarded: false)..limitations = ['joelho'];
    final back = Profile.fromJson(fresh.toJson());
    expect(back.onboarded, isFalse);
    expect(back.limitations, ['joelho']);
  });

  test('cardápio genérico soma as metas', () {
    final meals = genericMeals(2000, 150);
    expect(meals.fold<double>(0, (a, m) => a + m.kcal!), closeTo(2000, 20));
    expect(meals.fold<double>(0, (a, m) => a + m.protein!), closeTo(150, 3));
  });
}
