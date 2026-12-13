import 'dart:convert';

import 'package:flutter/foundation.dart';

import 'logic.dart';
import 'models.dart';
import 'platform/storage.dart';
import 'seed.dart';
import 'util.dart';

/// Guarda todos os dados em JSON: arquivo interno no Android, armazenamento do
/// navegador na web. Atualizações do APK assinadas com a mesma chave mantêm o arquivo.
class Store extends ChangeNotifier {
  Store._();
  static final Store instance = Store._();

  late AppData data;
  Future<void> _pending = Future.value();

  Future<void> load() async {
    final raw = await readStored();
    if (raw != null) {
      try {
        data = AppData.fromJson(jsonDecode(raw) as Map<String, dynamic>);
        if (data.version < 4) {
          migrate(data);
          await _write();
        }
      } catch (_) {
        // Dados ilegíveis: guarda uma cópia e recomeça, sem apagar nada.
        await keepCorrupt(raw);
        data = seedData();
        await _write();
      }
    } else {
      data = seedData();
      await _write();
    }
  }

  Future<void> _write() => writeStored(jsonEncode(data.toJson()));

  /// Notifica a interface e grava em disco (gravações ficam em fila).
  Future<void> save() {
    notifyListeners();
    _pending = _pending.then((_) => _write()).catchError((Object e) {
      debugPrint('Falha ao salvar: $e');
    });
    return _pending;
  }

  // ---- Corpo -------------------------------------------------------------

  Future<void> addBody(BodyEntry e) {
    data.body.add(e);
    data.body.sort((a, b) => a.date.compareTo(b.date));
    return save();
  }

  Future<void> deleteBody(BodyEntry e) {
    data.body.removeWhere((x) => x.id == e.id);
    return save();
  }

  // ---- Treinos -----------------------------------------------------------

  WorkoutTemplate? templateById(String id) {
    for (final t in data.templates) {
      if (t.id == id) return t;
    }
    return null;
  }

  WorkoutTemplate? templateForWeekday(int weekday) {
    for (final t in data.templates) {
      if (t.weekday == weekday) return t;
    }
    return null;
  }

  Future<Session> startSession(WorkoutTemplate t, {bool short = false, bool pairs = false}) async {
    final s = buildSession(data, t, short: short, pairs: pairs);
    data.draft = s;
    await save();
    return s;
  }

  Future<void> saveDraft() => save();

  Future<void> finishDraft() {
    final d = data.draft;
    if (d != null) {
      d.end = DateTime.now();
      // Guarda só os exercícios com alguma série feita.
      d.exercises.removeWhere((e) => e.doneSets.isEmpty);
      for (final e in d.exercises) {
        e.sets.removeWhere((s) => !s.done || s.reps == null);
        e.skipped = false;
      }
      if (d.exercises.isNotEmpty) data.sessions.add(d);
      data.draft = null;
    }
    return save();
  }

  Future<void> discardDraft() {
    data.draft = null;
    return save();
  }

  Future<void> deleteSession(Session s) {
    data.sessions.removeWhere((x) => x.id == s.id);
    return save();
  }

  /// Adiciona um exercício à sessão em andamento (e, se pedido, ao treino salvo).
  Future<void> addExerciseToDraft({
    required String name,
    required int sets,
    required int repMin,
    required int repMax,
    required bool timed,
    required bool addToTemplate,
  }) {
    final d = data.draft;
    if (d == null) return Future.value();
    final tpl = templateById(d.templateId);
    final ex = ExerciseTemplate(
      name: name,
      sets: sets,
      repMin: repMin,
      repMax: repMax,
      timed: timed,
      warmups: 0,
      alternatives: List<String>.from(defaultAlternatives[name] ?? const <String>[]),
    );
    if (addToTemplate && tpl != null) tpl.exercises.add(ex);
    d.exercises.add(buildExerciseLog(data, ex));
    return save();
  }

  // ---- Diário alimentar --------------------------------------------------

  List<FoodEntry> foodOn(DateTime day) => data.food.where((f) => sameDay(f.date, day)).toList();

  FoodEntry? mealEntry(DateTime day, Meal meal) {
    for (final f in data.food) {
      if (f.mealKey == meal.key && sameDay(f.date, day)) return f;
    }
    return null;
  }

  /// status null remove o check-in da refeição naquele dia.
  Future<void> setMealStatus(DateTime day, Meal meal, String? status, {String? text}) {
    final existing = mealEntry(day, meal);
    if (status == null) {
      if (existing != null) data.food.remove(existing);
    } else if (existing != null) {
      existing.status = status;
      if (text != null) existing.text = text;
    } else {
      data.food.add(FoodEntry(date: dayOnly(day), mealKey: meal.key, status: status, text: text ?? ''));
    }
    return save();
  }

  Future<void> addFood(FoodEntry e) {
    data.food.add(e);
    return save();
  }

  Future<void> deleteFood(FoodEntry e) {
    data.food.removeWhere((x) => x.id == e.id);
    return save();
  }

  // ---- Backup ------------------------------------------------------------

  String exportJson() => const JsonEncoder.withIndent(' ').convert(data.toJson());

  /// Texto de "plano" (só treinos, cardápio, anotações e metas) em vez de backup completo.
  static bool isPlan(Map<String, dynamic> j) => j['kind'] == 'mymooscles-plano';

  /// Aplica um plano sem mexer no histórico, peso, medidas e diário.
  /// Devolve o que foi trocado, para mostrar ao usuário.
  Future<List<String>> importPlan(Map<String, dynamic> j) async {
    final changed = <String>[];
    final templates = (j['templates'] as List?)
        ?.map((e) => WorkoutTemplate.fromJson(e as Map<String, dynamic>))
        .toList();
    final meals = (j['meals'] as List?)?.map((e) => Meal.fromJson(e as Map<String, dynamic>)).toList();
    if (templates != null && templates.isNotEmpty) {
      data.templates = templates;
      changed.add('treinos (${templates.length})');
    }
    if (meals != null && meals.isNotEmpty) {
      data.meals = meals;
      changed.add('cardápio (${meals.length} refeições)');
    }
    final notes = j['notes'] as String?;
    if (notes != null && notes.trim().isNotEmpty) {
      data.notes = notes;
      changed.add('anotações');
    }
    final kcal = (j['kcal'] as num?)?.toDouble();
    final protein = (j['protein'] as num?)?.toDouble();
    if (kcal != null) data.profile.kcalOverride = kcal;
    if (protein != null) data.profile.proteinOverride = protein;
    if (kcal != null || protein != null) changed.add('metas do dia');
    if (changed.isEmpty) throw const FormatException('plano vazio');
    await save();
    return changed;
  }

  /// Lança exceção se o texto não for um backup válido.
  Future<void> importJson(String text) {
    final parsed = AppData.fromJson(jsonDecode(text) as Map<String, dynamic>);
    migrate(parsed);
    data = parsed;
    return save();
  }
}
