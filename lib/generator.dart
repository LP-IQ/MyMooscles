import 'dart:math' as math;

import 'models.dart';
import 'seed.dart';

// Gerador de plano de treino para quem começa a usar o app.
// Monta a divisão pelos dias por semana, escolhe os exercícios pelo equipamento
// disponível e pelas limitações informadas, e corta pelo tempo de cada treino.

/// Onde a pessoa treina.
const equipmentOptions = <String, String>{
  'academia': 'Academia completa',
  'pequena': 'Academia pequena (halteres, banco e poucas máquinas)',
  'casa': 'Em casa (halteres e banco)',
};

/// Experiência com musculação.
const experienceOptions = <String, String>{
  'iniciante': 'Iniciante (menos de 6 meses)',
  'intermediario': 'Intermediário (6 meses a 2 anos)',
  'avancado': 'Avançado (mais de 2 anos)',
};

/// Regiões que pedem cuidado (troca exercícios que costumam incomodar).
const limitationOptions = <String, String>{
  'joelho': 'Joelho',
  'lombar': 'Lombar',
  'ombro': 'Ombro',
  'punho': 'Punho ou cotovelo',
};

/// Um exercício da biblioteca.
class LibEx {
  final String name;
  final Set<String> equipment; // academia, pequena, casa
  final Set<String> avoid; // limitações que pedem outra escolha
  final String kind; // composto | acessorio | isolado | panturrilha | core
  final bool timed;
  final String note;
  const LibEx(this.name, this.equipment, {this.avoid = const {}, this.kind = 'acessorio', this.timed = false, this.note = ''});
}

const _all = {'academia', 'pequena', 'casa'};
const _gym = {'academia'};
const _gymSmall = {'academia', 'pequena'};

/// Biblioteca por padrão de movimento, na ordem de preferência.
const exerciseLibrary = <String, List<LibEx>>{
  'agachar': [
    LibEx('Leg press 45°', _gymSmall, kind: 'composto', note: 'desça até onde a lombar não sai do banco'),
    LibEx('Agachamento no hack', _gym, avoid: {'joelho'}, kind: 'composto'),
    LibEx('Agachamento no smith', _gymSmall, avoid: {'joelho'}, kind: 'composto'),
    LibEx('Agachamento goblet', _all, kind: 'composto', note: 'halter junto ao peito'),
  ],
  'quadril': [
    LibEx('Stiff', _all, avoid: {'lombar'}, kind: 'composto', note: 'com barra ou halteres, coluna neutra'),
    LibEx('Elevação pélvica', _all, kind: 'composto', note: 'pausa de 1 s em cima'),
  ],
  'gluteo': [
    LibEx('Elevação pélvica', _all, kind: 'composto', note: 'pausa de 1 s em cima'),
    LibEx('Abdutor', _gymSmall, kind: 'isolado'),
    LibEx('Abdução deitado com elástico', {'casa'}, kind: 'isolado'),
  ],
  'unilateral': [
    LibEx('Leg press unilateral', _gymSmall, kind: 'acessorio', note: 'cada perna'),
    LibEx('Afundo com halteres', _all, avoid: {'joelho'}, kind: 'acessorio', note: 'cada perna'),
    LibEx('Subida no banco com halteres', _all, avoid: {'joelho'}, kind: 'acessorio', note: 'cada perna'),
    LibEx('Elevação pélvica unilateral', _all, kind: 'acessorio', note: 'cada perna'),
  ],
  'quadriceps': [
    LibEx('Cadeira extensora', _gymSmall, kind: 'isolado', note: 'joelho sensível: carga moderada e amplitude sem dor'),
    LibEx('Agachamento goblet', _all, kind: 'acessorio'),
  ],
  'posterior': [
    LibEx('Cadeira flexora', _gymSmall, kind: 'isolado'),
    LibEx('Mesa flexora', _gym, kind: 'isolado'),
    LibEx('Stiff unilateral com halter', _all, avoid: {'lombar'}, kind: 'acessorio', note: 'cada perna'),
    LibEx('Ponte unilateral', _all, kind: 'isolado', note: 'cada perna'),
  ],
  'adutor': [
    LibEx('Adutor', _gymSmall, kind: 'isolado'),
  ],
  'panturrilha': [
    LibEx('Panturrilha em pé', _gymSmall, kind: 'panturrilha', note: '1 s parado embaixo'),
    LibEx('Panturrilha no leg press', _gymSmall, kind: 'panturrilha'),
    LibEx('Panturrilha unilateral com halter', _all, kind: 'panturrilha', note: 'cada perna, num degrau'),
  ],
  'supino': [
    LibEx('Supino máquina (chest press)', _gym, kind: 'composto'),
    LibEx('Supino reto com halteres', _all, kind: 'composto', note: 'pegada neutra se o ombro reclamar'),
    LibEx('Flexão de braço', _all, kind: 'composto', note: 'apoie os joelhos se precisar'),
  ],
  'supino_inclinado': [
    LibEx('Supino inclinado com halteres', _all, kind: 'composto'),
    LibEx('Supino inclinado na máquina', _gym, kind: 'composto'),
  ],
  'desenvolvimento': [
    LibEx('Desenvolvimento na máquina', _gym, avoid: {'ombro'}, kind: 'composto'),
    LibEx('Desenvolvimento com halteres', _all, avoid: {'ombro'}, kind: 'composto', note: 'sentado, com encosto'),
    LibEx('Elevação lateral', _all, kind: 'isolado'),
  ],
  'crucifixo': [
    LibEx('Crucifixo na polia', _gym, kind: 'isolado'),
    LibEx('Peck deck (voador)', _gymSmall, kind: 'isolado'),
    LibEx('Crucifixo com halteres', _all, avoid: {'ombro'}, kind: 'isolado'),
    LibEx('Flexão de braço', _all, kind: 'acessorio'),
  ],
  'lateral': [
    LibEx('Elevação lateral', _all, kind: 'isolado'),
    LibEx('Elevação lateral na polia', _gym, kind: 'isolado'),
  ],
  'puxada': [
    LibEx('Puxada frontal', _gymSmall, kind: 'composto'),
    LibEx('Puxada pegada neutra', _gym, kind: 'composto'),
    LibEx('Pullover com halter', _all, avoid: {'ombro'}, kind: 'acessorio'),
    LibEx('Remada unilateral com halter', _all, kind: 'composto', note: 'cada lado'),
  ],
  'remada': [
    LibEx('Remada baixa na polia', _gymSmall, kind: 'composto'),
    LibEx('Remada máquina com apoio no peito', _gym, kind: 'composto'),
    LibEx('Remada serrote com halter', _all, kind: 'composto', note: 'cada lado'),
    LibEx('Remada curvada com halteres', _all, avoid: {'lombar'}, kind: 'composto'),
  ],
  'posterior_ombro': [
    LibEx('Face pull', _gym, kind: 'isolado', note: 'puxe até a testa, cotovelos altos'),
    LibEx('Crucifixo inverso', _gymSmall, kind: 'isolado'),
    LibEx('Crucifixo inverso com halteres', _all, kind: 'isolado', note: 'tronco inclinado, apoiado no banco'),
  ],
  'biceps': [
    LibEx('Rosca direta na polia', _gym, kind: 'isolado'),
    LibEx('Rosca alternada com halteres', _all, kind: 'isolado'),
    LibEx('Rosca martelo', _all, kind: 'isolado'),
    LibEx('Rosca scott', _gymSmall, avoid: {'punho'}, kind: 'isolado'),
  ],
  'triceps': [
    LibEx('Tríceps na polia com corda', _gymSmall, kind: 'isolado'),
    LibEx('Tríceps francês com halter', _all, avoid: {'ombro', 'punho'}, kind: 'isolado'),
    LibEx('Tríceps coice com halter', _all, kind: 'isolado'),
  ],
  'core': [
    LibEx('Dead bug', _all, kind: 'core', note: 'cada lado · lombar colada no chão'),
    LibEx('Prancha', _all, kind: 'core', timed: true, note: 'segundos'),
    LibEx('Abdominal na polia', _gym, avoid: {'lombar'}, kind: 'core'),
  ],
};

/// Treino da divisão: nome e padrões em ordem de prioridade.
/// "padrao:2" pega a 2ª opção válida (para variar entre dias).
class _Day {
  final String name;
  final List<String> slots;
  const _Day(this.name, this.slots);
}

const _fullA = _Day('Corpo inteiro A',
    ['agachar', 'supino', 'remada', 'quadril', 'lateral', 'posterior', 'biceps', 'core']);
const _fullB = _Day('Corpo inteiro B',
    ['quadril', 'supino_inclinado', 'puxada', 'unilateral', 'posterior_ombro', 'triceps', 'panturrilha', 'core:2']);
const _fullC = _Day('Corpo inteiro C',
    ['agachar:2', 'desenvolvimento', 'remada:2', 'posterior', 'crucifixo', 'biceps:2', 'panturrilha', 'core']);

const _upper1 = _Day('Superiores A',
    ['supino', 'puxada', 'desenvolvimento', 'remada', 'lateral', 'biceps', 'triceps', 'posterior_ombro']);
const _upper2 = _Day('Superiores B',
    ['supino_inclinado', 'remada:2', 'puxada:2', 'crucifixo', 'posterior_ombro', 'triceps:2', 'biceps:2', 'lateral']);
const _lower1 = _Day('Inferiores A',
    ['agachar', 'posterior', 'quadriceps', 'gluteo:2', 'adutor', 'panturrilha', 'core']);
const _lower2 = _Day('Inferiores B',
    ['quadril', 'unilateral', 'posterior:2', 'gluteo', 'quadriceps', 'panturrilha:2', 'core:2']);

const _legsQuad = _Day('Pernas (quadríceps)',
    ['agachar', 'agachar:2', 'quadriceps', 'posterior', 'adutor', 'panturrilha', 'core']);
const _push = _Day('Empurrar (peito, ombro, tríceps)',
    ['supino_inclinado', 'supino', 'crucifixo', 'desenvolvimento', 'lateral', 'triceps', 'triceps:2']);
const _pull = _Day('Puxar (costas, bíceps)',
    ['puxada', 'remada', 'remada:2', 'posterior_ombro', 'biceps', 'biceps:3', 'puxada:3']);
const _legsPost = _Day('Pernas (posterior e glúteo)',
    ['quadril', 'gluteo', 'posterior', 'unilateral', 'gluteo:2', 'panturrilha:2', 'core:2']);
const _upperFull = _Day('Superiores completo',
    ['puxada:2', 'supino:2', 'remada:3', 'desenvolvimento:2', 'crucifixo:2', 'lateral', 'posterior_ombro', 'biceps:2', 'triceps']);
const _push2 = _Day('Empurrar B', ['supino', 'desenvolvimento', 'supino_inclinado:2', 'crucifixo:2', 'lateral:2', 'triceps:2']);
const _pull2 = _Day('Puxar B', ['remada:2', 'puxada:2', 'remada:3', 'posterior_ombro:2', 'biceps:2', 'biceps:4']);
const _legs2 = _Day('Pernas B', ['quadril', 'unilateral', 'posterior:2', 'quadriceps', 'gluteo:2', 'panturrilha:2', 'core:2']);

/// Divisão e dias da semana (1 = segunda) para cada quantidade de treinos.
(List<_Day>, List<int>) _split(int days) {
  switch (days) {
    case <= 2:
      return ([_fullA, _fullB], [1, 4]);
    case 3:
      return ([_fullA, _fullB, _fullC], [1, 3, 5]);
    case 4:
      return ([_upper1, _lower1, _upper2, _lower2], [1, 2, 4, 5]);
    case 5:
      return ([_legsQuad, _push, _pull, _legsPost, _upperFull], [1, 2, 3, 4, 5]);
    default:
      return ([_push, _pull, _legsQuad, _push2, _pull2, _legs2], [1, 2, 3, 4, 5, 6]);
  }
}

/// Explica a divisão escolhida (aparece na prévia).
String splitDescription(int days) {
  switch (days) {
    case <= 2:
      return 'Corpo inteiro A/B: cada músculo 2x por semana.';
    case 3:
      return 'Corpo inteiro A/B/C: cada músculo 2–3x por semana.';
    case 4:
      return 'Superiores/Inferiores: cada músculo 2x por semana.';
    case 5:
      return 'Pernas, Empurrar, Puxar, Pernas, Superiores: cada músculo ~2x por semana.';
    default:
      return 'Empurrar/Puxar/Pernas 2x: cada músculo 2x por semana.';
  }
}

class PlanInput {
  final int days; // treinos por semana (2–6)
  final int minutes; // tempo por treino
  final String experience;
  final String equipment;
  final Set<String> limitations;
  final String goal;
  const PlanInput({
    required this.days,
    required this.minutes,
    required this.experience,
    required this.equipment,
    required this.limitations,
    required this.goal,
  });
}

/// Opções válidas de um padrão para o equipamento e as limitações.
List<LibEx> validOptions(String pattern, String equipment, Set<String> limitations) {
  final list = exerciseLibrary[pattern] ?? const <LibEx>[];
  return list.where((e) => e.equipment.contains(equipment) && e.avoid.intersection(limitations).isEmpty).toList();
}

(int, int) _reps(LibEx e, String experience) {
  if (e.timed) return (30, 60);
  switch (e.kind) {
    case 'composto':
      return experience == 'avancado' ? (6, 10) : (8, 12);
    case 'acessorio':
      return (10, 12);
    case 'panturrilha':
      return (12, 20);
    case 'core':
      return (8, 12);
    default:
      return (10, 15);
  }
}

int _sets(LibEx e, String experience, int index) {
  if (e.kind == 'core') return 2;
  switch (experience) {
    case 'iniciante':
      return index < 2 ? 3 : 2;
    case 'avancado':
      return 3;
    default:
      return e.kind == 'composto' || index < 3 ? 3 : 2;
  }
}

/// Minutos por série (execução + descanso + troca de aparelho), para caber no tempo.
const double planMinutesPerSet = 3.0;

/// Gera os treinos. Exercícios repetidos no mesmo dia são evitados; se faltar opção,
/// o padrão é pulado.
List<WorkoutTemplate> generatePlan(PlanInput input) {
  final (days, weekdays) = _split(input.days);
  const codes = 'ABCDEF';
  final out = <WorkoutTemplate>[];
  for (var d = 0; d < days.length; d++) {
    final day = days[d];
    final used = <String>{};
    final exercises = <ExerciseTemplate>[];
    var minutes = 0.0;
    for (final slot in day.slots) {
      final parts = slot.split(':');
      final pattern = parts[0];
      final pick = parts.length > 1 ? (int.tryParse(parts[1]) ?? 1) : 1;
      final options = validOptions(pattern, input.equipment, input.limitations)
          .where((e) => !used.contains(e.name))
          .toList();
      if (options.isEmpty) continue;
      final lib = options[math.min(pick, options.length) - 1];
      final index = exercises.length;
      final sets = _sets(lib, input.experience, index);
      final warmups = index == 0 ? (input.experience == 'iniciante' ? 1 : 2) : (lib.kind == 'composto' ? 1 : 0);
      final cost = (sets + warmups * 0.5) * planMinutesPerSet + 1;
      // Sempre ao menos 4 exercícios; depois disso, para quando o tempo acabar.
      if (exercises.length >= 4 && minutes + cost > input.minutes) break;
      minutes += cost;
      used.add(lib.name);
      final (rMin, rMax) = _reps(lib, input.experience);
      final alts = <String>{
        ...options.where((o) => o.name != lib.name).map((o) => o.name),
        ...validOptions(pattern, input.equipment, input.limitations)
            .where((o) => o.name != lib.name)
            .map((o) => o.name),
        ...(defaultAlternatives[lib.name] ?? const <String>[]),
      }.toList();
      exercises.add(ExerciseTemplate(
        name: lib.name,
        sets: sets,
        repMin: rMin,
        repMax: rMax,
        note: lib.note.isEmpty ? 'testar carga' : lib.note,
        alternatives: alts,
        timed: lib.timed,
        warmups: warmups,
        restTip: defaultRestTips[lib.name] ?? '',
      ));
    }
    out.add(WorkoutTemplate(code: codes[d], name: day.name, weekday: weekdays[d], exercises: exercises));
  }
  return out;
}

/// Nível de atividade (chave de activityLevels) a partir dos treinos e do trabalho.
double activityFor(int days, String work) {
  if (work == 'fisico') return 1.7;
  if (days <= 1) return 1.2;
  if (days <= 3) return work == 'em_pe' ? 1.4 : 1.3;
  if (days <= 5) return work == 'em_pe' ? 1.55 : 1.4;
  return 1.55;
}

/// Cardápio-base genérico, dividido pelas metas de calorias e proteína.
List<Meal> genericMeals(double? kcal, double? protein) {
  const split = [
    ('07:30', 'Café da manhã', 0.25, 'Proteína (2–3 ovos, iogurte natural ou queijo) + pão, tapioca ou aveia + 1 fruta'),
    ('12:30', 'Almoço', 0.35,
        'Prato: metade salada e legumes, 1/4 proteína magra (frango, carne, peixe, ovos), 1/4 arroz e feijão ou batata'),
    ('16:00', 'Lanche', 0.15, 'Iogurte ou whey + 1 fruta, ou sanduíche com frango, atum ou ovo'),
    ('20:00', 'Jantar', 0.25, 'Mesma montagem do almoço, porção um pouco menor de carboidrato'),
  ];
  return [
    for (final m in split)
      Meal(
        time: m.$1,
        title: m.$2,
        description: m.$4,
        kcal: kcal == null ? null : (kcal * m.$3 / 10).round() * 10.0,
        protein: protein == null ? null : (protein * m.$3).roundToDouble(),
      ),
  ];
}

/// Orientações gerais conforme o objetivo (vão para as anotações).
String planNotes(PlanInput input) {
  final b = StringBuffer();
  b.writeln('Plano gerado pelo MyMooscles (beta). Ajuste à vontade em Treinos → editar.');
  b.writeln('• ${splitDescription(input.days)}');
  b.writeln('• Progressão: quando todas as séries chegarem ao topo da faixa de repetições, suba a carga.');
  b.writeln('• Séries válidas perto da falha (1–2 repetições sobrando), com boa execução.');
  if (input.experience == 'iniciante') {
    b.writeln('• Primeiras 2 semanas: aprenda os movimentos com carga confortável antes de puxar perto da falha.');
  }
  switch (input.goal) {
    case 'emagrecer':
    case 'recomp':
    case 'definicao':
      b.writeln('• Para perder gordura: passos diários (meta 7–10 mil) e déficit calórico; a musculação segura o músculo.');
      break;
    case 'hipertrofia':
      b.writeln('• Para ganhar massa: superávit pequeno e proteína alta todos os dias; cardio leve 2x/semana para a saúde.');
      break;
  }
  if (input.limitations.isNotEmpty) {
    b.writeln('• Exercícios trocados por causa de: '
        '${input.limitations.map((l) => limitationOptions[l] ?? l).join(', ')}. '
        'Dor durante o exercício é sinal para parar e procurar avaliação profissional.');
  }
  return b.toString().trim();
}
