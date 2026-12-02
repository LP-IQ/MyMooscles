import 'dart:math' as math;

import 'models.dart';
import 'util.dart';

// ---------------------------------------------------------------------------
// Objetivos
// ---------------------------------------------------------------------------

class Goal {
  final String key;
  final String label;
  final String description;
  final double kcalDelta; // somado ao gasto diário estimado
  final double weeklyMin; // ritmo-alvo de mudança de peso (kg/semana)
  final double weeklyMax;

  const Goal(this.key, this.label, this.description, this.kcalDelta, this.weeklyMin, this.weeklyMax);
}

const goals = <Goal>[
  Goal('emagrecer', 'Emagrecer',
      'Prioridade é baixar o peso. Musculação continua para segurar o músculo.', -750.0, -1.0, -0.5),
  Goal('recomp', 'Perder gordura e ganhar músculo',
      'Déficit moderado, proteína alta e progressão de carga.', -600.0, -0.8, -0.3),
  Goal('definicao', 'Definir',
      'Já está mais magro: déficit menor para tirar a gordura final sem perder músculo.', -400.0, -0.5, -0.2),
  Goal('hipertrofia', 'Ganhar massa',
      'Pequeno superávit para crescer com o mínimo de gordura.', 250.0, 0.1, 0.3),
  Goal('manter', 'Manter', 'Manter o peso e seguir evoluindo as cargas.', 0.0, -0.2, 0.2),
];

Goal goalFor(String key) => goals.firstWhere((g) => g.key == key, orElse: () => goals[1]);

final activityLevels = <double, String>{
  1.2: 'Sedentário (sem treino)',
  1.3: 'Leve (treina 2–3x)',
  1.4: 'Moderado (treina 4–5x, trabalho sentado)',
  1.55: 'Ativo (treina 5x + cardio regular)',
  1.7: 'Muito ativo (trabalho físico)',
};

// ---------------------------------------------------------------------------
// Metas de nutrição
// ---------------------------------------------------------------------------

class Targets {
  final double? bmr;
  final double? tdee;
  final double? kcal;
  final double? protein;
  final double? fat;
  final double? carbs;
  final String? missing;

  const Targets({this.bmr, this.tdee, this.kcal, this.protein, this.fat, this.carbs, this.missing});
}

BodyEntry? latestWith(List<BodyEntry> body, double? Function(BodyEntry) field) {
  BodyEntry? best;
  for (final e in body) {
    if (field(e) == null) continue;
    if (best == null || e.date.isAfter(best.date)) best = e;
  }
  return best;
}

Targets computeTargets(AppData data) {
  final p = data.profile;
  final w = latestWith(data.body, (e) => e.weight)?.weight;
  if (w == null || p.heightCm == null || p.age == null) {
    return const Targets(missing: 'Preencha altura e idade no Plano e registre seu peso na aba Corpo.');
  }
  final bmr = 10 * w + 6.25 * p.heightCm! - 5 * p.age! + (p.sex == 'F' ? -161 : 5);
  final tdee = bmr * p.activity;
  final goal = goalFor(p.goal);
  final kcal = p.kcalOverride ?? (tdee + goal.kcalDelta);
  final lean = latestWith(data.body, (e) => e.leanMass)?.leanMass;
  final protein = p.proteinOverride ?? (lean != null ? 2.5 * lean : 1.8 * w);
  final fat = 0.6 * w;
  final carbs = math.max(0.0, (kcal - protein * 4 - fat * 9) / 4);
  return Targets(bmr: bmr, tdee: tdee, kcal: kcal, protein: protein, fat: fat, carbs: carbs);
}

// ---------------------------------------------------------------------------
// Progressão de carga (dupla progressão)
// ---------------------------------------------------------------------------

class Suggestion {
  final double? load;
  final String text;
  final bool increase;

  const Suggestion(this.load, this.text, {this.increase = false});
}

double roundHalf(double v) => (v * 2).roundToDouble() / 2;

/// Modelo efetivo de um exercício da sessão: o do treino salvo (ajustado para a variação feita)
/// ou um modelo montado a partir do próprio registro, quando o exercício foi adicionado na hora.
ExerciseTemplate effectiveTemplate(ExerciseLog log, ExerciseTemplate? tpl) {
  if (tpl != null && tpl.name == log.name && tpl.timed == log.timed) return tpl;
  return ExerciseTemplate(
    id: log.exerciseId,
    name: log.name,
    sets: tpl?.sets ?? math.max(1, log.sets.length),
    repMin: tpl?.repMin ?? log.repMin ?? 8,
    repMax: tpl?.repMax ?? log.repMax ?? 12,
    startLoad: null,
    note: tpl?.note ?? '',
    timed: log.timed,
    warmups: tpl?.warmups ?? 0,
    restTip: tpl?.restTip ?? '',
  );
}

/// Dupla progressão: quando as séries na carga mais alta batem o topo da faixa, sobe a carga.
/// Séries unilaterais têm progressão própria (usadas só quando não há séries normais).
Suggestion suggest(ExerciseTemplate ex, ExerciseLog? last) {
  final done = last?.doneSets ?? <SetLog>[];
  if (ex.timed) {
    final range = ex.repMax >= 20 ? '${ex.repMin}–${ex.repMax} s' : '30–60 s';
    if (done.isEmpty) return Suggestion(null, 'Por tempo: busque $range por série.');
    final best = done.map((s) => s.reps ?? 0).reduce(math.max);
    return Suggestion(done.last.load, 'Última: até $best s. Tente +5 s por série.');
  }
  final bi = done.where((s) => s.load != null && !s.uni).toList();
  final uni = done.where((s) => s.load != null && s.uni).toList();
  final base = bi.isNotEmpty ? bi : uni;
  final prefix = (bi.isEmpty && uni.isNotEmpty) ? 'Unilateral: ' : '';
  if (base.isEmpty) {
    if (ex.startLoad != null) {
      return Suggestion(ex.startLoad,
          'Comece com ${fmtNum(ex.startLoad!)} kg e busque ${ex.repMin}–${ex.repMax} reps.');
    }
    return const Suggestion(null, 'Teste a carga: termine cada série com 1–2 reps na reserva.');
  }
  final top = base.map((s) => s.load!).reduce(math.max);
  final working = base.where((s) => s.load == top).toList();
  final allAtTop = working.every((s) => (s.reps ?? 0) >= ex.repMax);
  if (allAtTop) {
    var inc = top * 0.05;
    if (inc < 1) inc = 1;
    final next = roundHalf(top + inc);
    return Suggestion(next,
        '${prefix}subir para ${fmtNum(next)} kg (fez ${ex.repMax}+ reps com ${fmtNum(top)} kg).'.capitalized,
        increase: true);
  }
  final anyBelow = working.any((s) => (s.reps ?? 0) < ex.repMin);
  if (anyBelow) {
    return Suggestion(top,
        '${prefix}manter ${fmtNum(top)} kg. Se ficar abaixo de ${ex.repMin} reps de novo, reduza ~5%.'.capitalized);
  }
  return Suggestion(top, '${prefix}manter ${fmtNum(top)} kg e tentar +1 rep por série.'.capitalized);
}

extension _Cap on String {
  String get capitalized => isEmpty ? this : this[0].toUpperCase() + substring(1);
}

/// Texto curto das séries feitas: "50×12  32U×8" ou "90 s" (U = unilateral).
String describeLog(ExerciseLog e) => e.doneSets.map((s) {
      if (e.timed) {
        final kg = (s.load != null && s.load! > 0) ? '${fmtNum(s.load!)} kg · ' : '';
        return '$kg${s.reps} s';
      }
      return '${s.load == null ? '—' : fmtNum(s.load!)}${s.uni ? 'U' : ''}×${s.reps}';
    }).join('  ');

// ---------------------------------------------------------------------------
// Estatísticas de peso
// ---------------------------------------------------------------------------

class WeightStats {
  final double? last;
  final DateTime? lastDate;
  final double? avg7;
  final double? avgPrev7;
  final double? first;
  final DateTime? firstDate;
  final int daysOfData;

  const WeightStats({
    this.last,
    this.lastDate,
    this.avg7,
    this.avgPrev7,
    this.first,
    this.firstDate,
    this.daysOfData = 0,
  });

  double? get weeklyChange => (avg7 != null && avgPrev7 != null) ? avg7! - avgPrev7! : null;
}

List<BodyEntry> weightEntries(List<BodyEntry> body) {
  final w = body.where((e) => e.weight != null).toList();
  w.sort((a, b) => a.date.compareTo(b.date));
  return w;
}

double? _mean(Iterable<double> v) {
  if (v.isEmpty) return null;
  return v.reduce((a, b) => a + b) / v.length;
}

WeightStats weightStats(List<BodyEntry> body, DateTime now) {
  final w = weightEntries(body);
  if (w.isEmpty) return const WeightStats();
  final today = dayOnly(now);
  final start7 = today.subtract(const Duration(days: 6));
  final start14 = today.subtract(const Duration(days: 13));
  final last7 = w.where((e) => !dayOnly(e.date).isBefore(start7)).map((e) => e.weight!);
  final prev7 = w
      .where((e) => !dayOnly(e.date).isBefore(start14) && dayOnly(e.date).isBefore(start7))
      .map((e) => e.weight!);
  return WeightStats(
    last: w.last.weight,
    lastDate: w.last.date,
    avg7: _mean(last7),
    avgPrev7: _mean(prev7),
    first: w.first.weight,
    firstDate: w.first.date,
    daysOfData: dayOnly(w.last.date).difference(dayOnly(w.first.date)).inDays + 1,
  );
}

/// Média móvel de 7 dias para cada pesagem (usada no gráfico).
List<MapEntry<DateTime, double>> movingAverage(List<BodyEntry> weights) {
  final out = <MapEntry<DateTime, double>>[];
  for (final e in weights) {
    final from = dayOnly(e.date).subtract(const Duration(days: 6));
    final window = weights
        .where((x) => !dayOnly(x.date).isBefore(from) && !x.date.isAfter(e.date))
        .map((x) => x.weight!);
    out.add(MapEntry(e.date, _mean(window)!));
  }
  return out;
}

/// Orientação de ajuste depois de pelo menos 2 semanas de pesagens.
String? adjustmentAdvice(AppData data, DateTime now) {
  final s = weightStats(data.body, now);
  final change = s.weeklyChange;
  if (change == null || s.daysOfData < 14) return null;
  final g = goalFor(data.profile.goal);
  final c = fmtNum(change, 2);
  if (change > g.weeklyMax) {
    if (g.kcalDelta < 0) {
      return 'Média semanal variou $c kg, abaixo do ritmo-alvo. Reduza 150–200 kcal por dia ou some ~2.000 passos.';
    }
    return 'Média semanal variou $c kg, acima do ritmo-alvo. Reduza 100–150 kcal por dia.';
  }
  if (change < g.weeklyMin) {
    return 'Média semanal variou $c kg, rápido demais. Some 150–200 kcal por dia, de preferência perto do treino.';
  }
  return 'Média semanal variou $c kg: dentro do ritmo-alvo. Mantenha o plano.';
}

// ---------------------------------------------------------------------------
// Sessões
// ---------------------------------------------------------------------------

typedef LastLog = ({ExerciseLog log, DateTime date});

/// Último registro com séries feitas deste exercício/variação.
/// Procura primeiro o mesmo exercício do treino com o mesmo nome; depois o mesmo nome em qualquer treino.
LastLog? lastLog(AppData data, String exerciseId, String name) {
  final sorted = [...data.sessions]..sort((a, b) => b.start.compareTo(a.start));
  for (final s in sorted) {
    for (final e in s.exercises) {
      if (e.exerciseId == exerciseId && e.name == name && e.doneSets.isNotEmpty) return (log: e, date: s.start);
    }
  }
  for (final s in sorted) {
    for (final e in s.exercises) {
      if (e.name == name && e.doneSets.isNotEmpty) return (log: e, date: s.start);
    }
  }
  return null;
}

/// Séries iniciais: repete a estrutura da última vez (normal/unilateral e cargas),
/// já com a carga nova quando a sugestão é subir.
List<SetLog> prefillSets(ExerciseTemplate ex, ExerciseLog? last, Suggestion sug, {int? maxSets}) {
  var done = last?.doneSets ?? <SetLog>[];
  if (done.isEmpty) {
    final n = maxSets == null ? ex.sets : math.min(ex.sets, maxSets);
    return List.generate(n, (_) => SetLog(load: sug.load));
  }
  var count = math.max(ex.sets, done.length);
  if (maxSets != null && count > maxSets) {
    count = maxSets;
    // No treino curto ficam as últimas séries (as mais pesadas, em geral).
    if (done.length > count) done = done.sublist(done.length - count);
  }
  final bi = done.where((s) => s.load != null && !s.uni).toList();
  final baseUni = bi.isEmpty;
  final base = done.where((s) => s.load != null && s.uni == baseUni).toList();
  final top = base.isEmpty ? null : base.map((s) => s.load!).reduce(math.max);
  return List.generate(count, (i) {
    final src = i < done.length ? done[i] : done.last;
    var load = src.load;
    if (sug.increase && src.uni == baseUni && top != null && load == top) load = sug.load;
    return SetLog(load: load, uni: src.uni);
  });
}

ExerciseLog buildExerciseLog(AppData data, ExerciseTemplate ex, {int? maxSets}) {
  final last = lastLog(data, ex.id, ex.name);
  final sug = suggest(ex, last?.log);
  return ExerciseLog(
    exerciseId: ex.id,
    name: ex.name,
    sets: prefillSets(ex, last?.log, sug, maxSets: maxSets),
    timed: ex.timed,
    warmupsTotal: ex.warmups,
    repMin: ex.repMin,
    repMax: ex.repMax,
  );
}

/// Séries por exercício no treino curto.
const int shortModeSets = 2;

/// Descanso padrão (segundos) no treino normal e no curto.
const int restNormal = 90;
const int restShort = 75;

/// Monta a sessão. No treino curto: 2 séries por exercício, aquecimento só no 1º e
/// opcionais pulados; com [pairs], os pares (shortPair) ficam lado a lado como bi-set.
Session buildSession(AppData data, WorkoutTemplate t, {bool short = false, bool pairs = false}) {
  final session = Session(
    templateId: t.id,
    templateCode: t.code,
    templateName: t.name,
    start: DateTime.now(),
    short: short,
  );
  if (!short) {
    for (final ex in t.exercises) {
      session.exercises.add(buildExerciseLog(data, ex));
    }
    return session;
  }
  final ordered = <ExerciseTemplate>[];
  for (final ex in t.exercises) {
    if (ordered.contains(ex)) continue;
    ordered.add(ex);
    if (pairs && ex.shortPair.isNotEmpty) {
      ordered.addAll(t.exercises.where((o) => o != ex && o.shortPair == ex.shortPair && !ordered.contains(o)));
    }
  }
  for (var i = 0; i < ordered.length; i++) {
    final ex = ordered[i];
    final log = buildExerciseLog(data, ex, maxSets: shortModeSets);
    log.warmupsTotal = i == 0 ? math.min(ex.warmups, 1) : 0;
    log.pair = pairs ? ex.shortPair : '';
    if (ex.note.toLowerCase().contains('opcional')) log.skipped = true;
    session.exercises.add(log);
  }
  return session;
}

/// Séries válidas planejadas (sem aquecimento) de uma sessão ainda não feita.
int plannedSets(Session s) => s.exercises.where((e) => !e.skipped).fold(0, (a, e) => a + e.sets.length);

/// Tempo real de um treino salvo, em minutos. Usa a hora em que a última série foi
/// marcada (+2 min), para não contar o tempo em que o treino ficou aberto sem uso
/// antes de tocar em Finalizar. Treinos antigos (sem horário por série) usam o fim.
double? activeMinutes(Session s) {
  DateTime? last;
  for (final e in s.exercises) {
    for (final x in e.sets) {
      final at = x.at;
      if (x.done && at != null && (last == null || at.isAfter(last))) last = at;
    }
  }
  final end = last != null ? last.add(const Duration(minutes: 2)) : s.end;
  if (end == null) return null;
  final mins = end.difference(s.start).inSeconds / 60;
  return (mins < 10 || mins > 300) ? null : mins;
}

/// Ritmo real (minutos por série válida, já incluindo aquecimento, descanso e troca de
/// aparelho) a partir dos treinos salvos. Prefere os treinos do mesmo modelo.
class Pace {
  final double perSet; // minutos por série válida
  final int samples; // treinos usados
  final bool sameTemplate; // calculado só com treinos deste modelo
  final double? typicalMinutes; // mediana da duração real desses treinos
  const Pace(this.perSet, this.samples, this.sameTemplate, this.typicalMinutes);
}

double _median(List<double> v) {
  final x = [...v]..sort();
  final n = x.length;
  return n.isOdd ? x[n ~/ 2] : (x[n ~/ 2 - 1] + x[n ~/ 2]) / 2;
}

Pace paceFor(AppData data, {String? templateId, bool? short}) {
  List<(double, double)> collect(bool Function(Session) keep) {
    final out = <(double, double)>[];
    final sessions = [...data.sessions]..sort((a, b) => a.start.compareTo(b.start));
    for (final s in sessions) {
      if (!keep(s)) continue;
      final n = s.doneSetCount;
      final mins = activeMinutes(s);
      if (mins == null || n < 4) continue;
      out.add((mins / n, mins));
    }
    return out;
  }

  // Mais recentes pesam mais: usa no máximo os 8 últimos treinos.
  List<(double, double)> recent(List<(double, double)> v) => v.length > 8 ? v.sublist(v.length - 8) : v;
  bool sameMode(Session s) => short == null || s.short == short;
  var rows = recent(collect(templateId == null ? sameMode : (s) => s.templateId == templateId && sameMode(s)));
  var same = templateId != null && rows.isNotEmpty;
  if (rows.length < 2) {
    final all = recent(collect(sameMode));
    if (all.length > rows.length) {
      rows = all;
      same = false;
    }
  }
  if (rows.isEmpty && short != null) {
    // Ainda não há treino curto salvo: usa os completos.
    final p = paceFor(data, templateId: templateId);
    return Pace(p.perSet, p.samples, p.sameTemplate, null);
  }
  if (rows.isEmpty) return const Pace(3.5, 0, false, null);
  return Pace(
    _median([for (final r in rows) r.$1]).clamp(1.2, 8.0).toDouble(),
    rows.length,
    same,
    same ? _median([for (final r in rows) r.$2]) : null,
  );
}

/// Duração estimada em minutos, no ritmo real dos treinos salvos.
/// No curto sem histórico de treino curto, o descanso de 75 s tira ~10% por série
/// (bi-sets, ~20%); com treinos curtos salvos, usa o ritmo real deles.
int estimateMinutes(AppData data, Session s) {
  final hasShortHistory = s.short && data.sessions.any((x) => x.short && activeMinutes(x) != null);
  final pace = paceFor(data, templateId: s.templateId, short: s.short ? (hasShortHistory ? true : false) : false);
  var factor = 1.0;
  if (s.short && !hasShortHistory) factor = s.exercises.any((e) => e.pair.isNotEmpty) ? 0.8 : 0.9;
  return (plannedSets(s) * pace.perSet * factor).round();
}

/// Troca o exercício por uma variação; se nenhuma série foi feita ainda, refaz as séries sugeridas.
void switchVariant(AppData data, ExerciseLog log, ExerciseTemplate? tpl, String name) {
  log.name = name;
  if (log.sets.any((s) => s.done)) return;
  final eff = effectiveTemplate(log, tpl);
  final last = lastLog(data, log.exerciseId, name);
  log.sets = prefillSets(eff, last?.log, suggest(eff, last?.log));
}

int sessionsThisWeek(AppData data, DateTime now) {
  final monday = dayOnly(now).subtract(Duration(days: now.weekday - 1));
  return data.sessions.where((s) => !dayOnly(s.start).isBefore(monday)).length;
}

// ---------------------------------------------------------------------------
// Diário alimentar
// ---------------------------------------------------------------------------

class FoodSummary {
  final double kcal;
  final double protein;
  final int followed; // refeições "seguiu"
  final int checked; // refeições com algum check-in
  final int meals; // refeições no plano
  final int extras;
  const FoodSummary(this.kcal, this.protein, this.followed, this.checked, this.meals, this.extras);
}

/// Estimativa do dia: refeições seguidas contam os valores do cardápio; trocas contam o que foi
/// informado (ou o valor do cardápio, se nada foi informado); extras somam o que foi informado.
FoodSummary foodSummary(AppData data, DateTime day) {
  var kcal = 0.0;
  var protein = 0.0;
  var followed = 0;
  var checked = 0;
  var extras = 0;
  final entries = data.food.where((f) => sameDay(f.date, day)).toList();
  for (final m in data.meals) {
    FoodEntry? e;
    for (final f in entries) {
      if (f.mealKey == m.key) e = f;
    }
    if (e == null) continue;
    checked++;
    if (e.status == 'ok') {
      followed++;
      kcal += m.kcal ?? 0;
      protein += m.protein ?? 0;
    } else if (e.status == 'troca') {
      kcal += e.kcal ?? m.kcal ?? 0;
      protein += e.protein ?? m.protein ?? 0;
    }
  }
  for (final f in entries.where((f) => f.status == 'extra')) {
    extras++;
    kcal += f.kcal ?? 0;
    protein += f.protein ?? 0;
  }
  return FoodSummary(kcal, protein, followed, checked, data.meals.length, extras);
}

// ---------------------------------------------------------------------------
// Medidas da avaliação completa
// ---------------------------------------------------------------------------

class MeasureDef {
  final String key;
  final String label;
  final String unit;
  final String group;
  const MeasureDef(this.key, this.label, this.unit, this.group);
}

const measureGroups = ['Tronco', 'Membros', 'Dobras cutâneas', 'Bioimpedância', 'Sinais vitais'];

const measureDefs = <MeasureDef>[
  MeasureDef('torax', 'Tórax', 'cm', 'Tronco'),
  MeasureDef('abdome', 'Abdome', 'cm', 'Tronco'),
  MeasureDef('quadril', 'Quadril', 'cm', 'Tronco'),
  MeasureDef('braco_e', 'Braço E', 'cm', 'Membros'),
  MeasureDef('braco_d', 'Braço D', 'cm', 'Membros'),
  MeasureDef('antebraco_e', 'Antebraço E', 'cm', 'Membros'),
  MeasureDef('antebraco_d', 'Antebraço D', 'cm', 'Membros'),
  MeasureDef('coxa_e', 'Coxa E', 'cm', 'Membros'),
  MeasureDef('coxa_d', 'Coxa D', 'cm', 'Membros'),
  MeasureDef('panturrilha_e', 'Panturrilha E', 'cm', 'Membros'),
  MeasureDef('panturrilha_d', 'Panturrilha D', 'cm', 'Membros'),
  MeasureDef('dc_torax', 'Tórax', 'mm', 'Dobras cutâneas'),
  MeasureDef('dc_axilar', 'Axilar média', 'mm', 'Dobras cutâneas'),
  MeasureDef('dc_triceps', 'Tríceps', 'mm', 'Dobras cutâneas'),
  MeasureDef('dc_biceps', 'Bíceps', 'mm', 'Dobras cutâneas'),
  MeasureDef('dc_subescapular', 'Subescapular', 'mm', 'Dobras cutâneas'),
  MeasureDef('dc_abdominal', 'Abdominal', 'mm', 'Dobras cutâneas'),
  MeasureDef('dc_suprailiaca', 'Supra-ilíaca', 'mm', 'Dobras cutâneas'),
  MeasureDef('dc_coxa', 'Coxa', 'mm', 'Dobras cutâneas'),
  MeasureDef('dc_panturrilha', 'Panturrilha', 'mm', 'Dobras cutâneas'),
  MeasureDef('musculo_esq', 'Músculo esquelético', 'kg', 'Bioimpedância'),
  MeasureDef('agua', 'Água corporal', '%', 'Bioimpedância'),
  MeasureDef('pa_sis', 'Pressão sistólica', 'mmHg', 'Sinais vitais'),
  MeasureDef('pa_dia', 'Pressão diastólica', 'mmHg', 'Sinais vitais'),
  MeasureDef('fc', 'FC de repouso', 'bpm', 'Sinais vitais'),
];

/// Soma das dobras cutâneas registradas no dia (null se nenhuma).
double? skinfoldSum(BodyEntry e) {
  final v = measureDefs.where((d) => d.key.startsWith('dc_')).map((d) => e.extra[d.key]).whereType<double>();
  if (v.isEmpty) return null;
  return v.reduce((a, b) => a + b);
}

/// Valor de uma métrica num registro: campos fixos, medidas extras ou índices calculados.
double? metricValue(BodyEntry e, String key, double? heightCm) {
  switch (key) {
    case 'peso':
      return e.weight;
    case 'cintura':
      return e.waist;
    case 'gordura':
      return e.bodyFat;
    case 'magra':
      return e.leanMass;
    case 'visceral':
      return e.visceral;
    case 'soma_dobras':
      return skinfoldSum(e);
    case 'rcq':
      {
        final q = e.extra['quadril'];
        return (e.waist != null && q != null && q > 0) ? e.waist! / q : null;
      }
    case 'rca':
      return (e.waist != null && heightCm != null && heightCm > 0) ? e.waist! / heightCm : null;
    default:
      return e.extra[key];
  }
}

/// Primeiro e último registro de uma métrica: (primeiro, último), por data.
({BodyEntry first, BodyEntry last, double firstValue, double lastValue})? metricRange(
    List<BodyEntry> body, String key, double? heightCm) {
  final withValue = body.where((e) => metricValue(e, key, heightCm) != null).toList()
    ..sort((a, b) => a.date.compareTo(b.date));
  if (withValue.isEmpty) return null;
  return (
    first: withValue.first,
    last: withValue.last,
    firstValue: metricValue(withValue.first, key, heightCm)!,
    lastValue: metricValue(withValue.last, key, heightCm)!,
  );
}

// ---------------------------------------------------------------------------
// Evolução do treino
// ---------------------------------------------------------------------------

/// Um ponto da evolução de um exercício (melhor série de cada treino).
class LiftPoint {
  final DateTime date;
  final double topLoad; // carga mais alta feita
  final double e1rm; // 1RM estimado (Epley) da melhor série
  final double volume;
  final int bestReps;
  final bool uni;
  const LiftPoint(this.date, this.topLoad, this.e1rm, this.volume, this.bestReps, this.uni);
}

/// 1RM estimado pela fórmula de Epley.
double epley(double load, int reps) => reps <= 1 ? load : load * (1 + reps / 30);

/// Exercícios já registrados, do mais feito ao menos feito (nome realmente feito).
List<String> loggedExercises(AppData data) {
  final count = <String, int>{};
  for (final s in data.sessions) {
    for (final e in s.exercises) {
      if (e.skipped || e.doneSets.isEmpty) continue;
      count[e.name] = (count[e.name] ?? 0) + 1;
    }
  }
  final names = count.keys.toList()..sort((a, b) => count[b]!.compareTo(count[a]!));
  return names;
}

List<LiftPoint> liftHistory(AppData data, String name) {
  final out = <LiftPoint>[];
  final sessions = [...data.sessions]..sort((a, b) => a.start.compareTo(b.start));
  for (final s in sessions) {
    for (final e in s.exercises) {
      if (e.name != name || e.skipped) continue;
      final done = e.doneSets;
      if (done.isEmpty) continue;
      final loaded = done.where((x) => x.load != null && x.load! > 0).toList();
      if (loaded.isEmpty) {
        final reps = done.map((x) => x.reps ?? 0).reduce(math.max);
        out.add(LiftPoint(s.start, 0, 0, 0, reps, false));
        continue;
      }
      final bi = loaded.where((x) => !x.uni).toList();
      final base = bi.isNotEmpty ? bi : loaded;
      var best = base.first;
      for (final x in base) {
        if (epley(x.load!, x.reps ?? 0) > epley(best.load!, best.reps ?? 0)) best = x;
      }
      out.add(LiftPoint(
        s.start,
        base.map((x) => x.load!).reduce(math.max),
        epley(best.load!, best.reps ?? 0),
        e.timed ? 0 : e.volume,
        best.reps ?? 0,
        bi.isEmpty,
      ));
    }
  }
  return out;
}

/// Volume total por semana (segunda-feira de cada semana).
List<MapEntry<DateTime, double>> weeklyVolume(AppData data) {
  final m = <DateTime, double>{};
  for (final s in data.sessions) {
    final d = dayOnly(s.start);
    final monday = d.subtract(Duration(days: d.weekday - 1));
    m[monday] = (m[monday] ?? 0) + s.volume;
  }
  final keys = m.keys.toList()..sort();
  return [for (final k in keys) MapEntry(k, m[k]!)];
}

/// Duração (min) de cada treino salvo.
List<MapEntry<DateTime, double>> sessionDurations(AppData data) {
  final out = <MapEntry<DateTime, double>>[];
  final sessions = [...data.sessions]..sort((a, b) => a.start.compareTo(b.start));
  for (final s in sessions) {
    final mins = activeMinutes(s);
    if (mins != null) out.add(MapEntry(s.start, mins));
  }
  return out;
}
