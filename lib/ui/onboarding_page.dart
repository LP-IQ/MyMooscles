import 'package:flutter/material.dart';

import '../generator.dart';
import '../logic.dart';
import '../models.dart';
import '../store.dart';
import '../util.dart';
import 'widgets.dart';

/// Cadastro inicial (ou refazer o plano): dados da pessoa → plano de treino sugerido.
class OnboardingPage extends StatefulWidget {
  final bool redo;
  const OnboardingPage({super.key, this.redo = false});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final p = Store.instance.data.profile;
  late final _name = TextEditingController(text: p.name);
  late final _age = TextEditingController(text: p.age == null ? '' : '${p.age}');
  late final _height = TextEditingController(text: p.heightCm == null ? '' : fmtNum(p.heightCm!, 1));
  final _weight = TextEditingController();
  final _fat = TextEditingController();
  final _waist = TextEditingController();
  late String _sex = p.sex;
  late String _goal = p.goal;
  late String _experience = widget.redo ? p.experience : 'iniciante';
  late int _days = widget.redo ? p.daysPerWeek : 3;
  late int _minutes = widget.redo ? p.sessionMinutes : 60;
  late String _equipment = p.equipment;
  late final Set<String> _limits = {...p.limitations};
  late String _work = p.work;

  @override
  void dispose() {
    for (final c in [_name, _age, _height, _weight, _fat, _waist]) {
      c.dispose();
    }
    super.dispose();
  }

  Widget _chips<T>(List<(T, String)> options, T selected, ValueChanged<T> onPick) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final o in options)
          ChoiceChip(
            label: Text(o.$2),
            selected: selected == o.$1,
            onSelected: (_) => setState(() => onPick(o.$1)),
          ),
      ],
    );
  }

  Widget _label(String text, {String? sub}) {
    final t = mt(context);
    return Padding(
      padding: const EdgeInsets.only(top: 22, bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(text.toUpperCase(), style: t.kicker()),
          if (sub != null) ...[
            const SizedBox(height: 2),
            Text(sub, style: t.body(13, color: t.muted)),
          ],
        ],
      ),
    );
  }

  void _generate() {
    final age = int.tryParse(_age.text.trim());
    final height = parseNum(_height.text);
    final weight = parseNum(_weight.text);
    final hasWeight = Store.instance.data.body.any((e) => e.weight != null);
    String? problem;
    if (age == null || age < 14 || age > 90) problem = 'Informe a idade (14 a 90 anos).';
    if (height == null || height < 120 || height > 230) problem ??= 'Informe a altura em cm (ex.: 175).';
    if (weight == null && !hasWeight) problem ??= 'Informe o peso em kg.';
    if (weight != null && (weight < 30 || weight > 300)) problem ??= 'Peso fora do esperado (30 a 300 kg).';
    if (problem != null) {
      showSnack(context, problem);
      return;
    }
    final input = PlanInput(
      days: _days,
      minutes: _minutes,
      experience: _experience,
      equipment: _equipment,
      limitations: _limits,
      goal: _goal,
    );
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PlanPreviewPage(
          input: input,
          redo: widget.redo,
          apply: () => _apply(input, age!, height!, weight),
        ),
      ),
    );
  }

  Future<void> _apply(PlanInput input, int age, double height, double? weight) async {
    final store = Store.instance;
    final data = store.data;
    final prof = data.profile
      ..name = _name.text.trim()
      ..age = age
      ..heightCm = height
      ..sex = _sex
      ..goal = _goal
      ..experience = _experience
      ..daysPerWeek = _days
      ..sessionMinutes = _minutes
      ..equipment = _equipment
      ..limitations = _limits.toList()
      ..work = _work
      ..activity = activityFor(_days, _work);
    if (weight != null) {
      data.body.add(BodyEntry(
        date: DateTime.now(),
        weight: weight,
        waist: parseNum(_waist.text),
        bodyFat: parseNum(_fat.text),
        note: widget.redo ? '' : 'Cadastro inicial',
      ));
      data.body.sort((a, b) => a.date.compareTo(b.date));
    }
    data.templates = generatePlan(input);
    if (data.meals.isEmpty) {
      final tg = computeTargets(data);
      data.meals = genericMeals(tg.kcal, tg.protein);
    }
    if (data.notes.trim().isEmpty) data.notes = planNotes(input);
    prof.onboarded = true;
    await store.save();
  }

  @override
  Widget build(BuildContext context) {
    final t = mt(context);
    final goal = goalFor(_goal);
    final hasWeight = Store.instance.data.body.any((e) => e.weight != null);
    return Scaffold(
      appBar: widget.redo ? mooAppBar(context, 'Refazer plano de treino') : null,
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.fromLTRB(18, widget.redo ? 4 : 20, 18, 24),
          children: [
            if (!widget.redo) ...[
              const MooLogo(),
              const SizedBox(height: 14),
              Text('Bem-vindo! (versão beta)', style: t.head(24, weight: FontWeight.w800)),
              const SizedBox(height: 6),
              Text(
                'Conte um pouco sobre você e o app monta um plano de treino inicial. '
                'Depois dá para trocar, adicionar e editar qualquer exercício. '
                'Tudo fica salvo só neste celular.',
                style: t.body(14, color: t.muted),
              ),
            ] else
              Text(
                'Os treinos atuais serão substituídos pelo novo plano. O histórico e as cargas ficam: '
                'exercícios com o mesmo nome continuam de onde parou.',
                style: t.body(14, color: t.muted),
              ),
            _label('Sobre você'),
            MooTextField(controller: _name, label: 'Nome', capitalization: TextCapitalization.words),
            const SizedBox(height: 10),
            _chips([('M', 'Masculino'), ('F', 'Feminino')], _sex, (v) => _sex = v),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: NumberField(controller: _age, label: 'Idade', suffix: 'anos', decimal: false)),
                const SizedBox(width: 10),
                Expanded(child: NumberField(controller: _height, label: 'Altura', suffix: 'cm')),
              ],
            ),
            const SizedBox(height: 10),
            NumberField(
                controller: _weight, label: hasWeight ? 'Peso de hoje (opcional)' : 'Peso', suffix: 'kg'),
            _label('Se souber (opcional)', sub: 'Ajuda a acompanhar a evolução. Pode deixar em branco.'),
            Row(
              children: [
                Expanded(child: NumberField(controller: _fat, label: 'Gordura', suffix: '%')),
                const SizedBox(width: 10),
                Expanded(child: NumberField(controller: _waist, label: 'Cintura', suffix: 'cm')),
              ],
            ),
            _label('Objetivo'),
            _chips([for (final g in goals) (g.key, g.label)], _goal, (v) => _goal = v),
            const SizedBox(height: 6),
            Text(goal.description, style: t.body(13, color: t.muted)),
            _label('Experiência com musculação'),
            _chips([for (final e in experienceOptions.entries) (e.key, e.value)], _experience, (v) => _experience = v),
            _label('Treinos por semana'),
            _chips([for (final d in [2, 3, 4, 5, 6]) (d, '${d}x')], _days, (v) => _days = v),
            const SizedBox(height: 6),
            Text(splitDescription(_days), style: t.body(13, color: t.muted)),
            _label('Tempo por treino'),
            _chips([for (final m in [45, 60, 75, 90]) (m, m == 90 ? '90 min ou mais' : '$m min')], _minutes,
                (v) => _minutes = v),
            _label('Onde você treina'),
            _chips([for (final e in equipmentOptions.entries) (e.key, e.value)], _equipment, (v) => _equipment = v),
            _label('Alguma região pede cuidado?',
                sub: 'Troca exercícios que costumam incomodar. Não substitui avaliação profissional.'),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final l in limitationOptions.entries)
                  FilterChip(
                    label: Text(l.value),
                    selected: _limits.contains(l.key),
                    onSelected: (v) => setState(() => v ? _limits.add(l.key) : _limits.remove(l.key)),
                  ),
              ],
            ),
            _label('Rotina fora da academia', sub: 'Usado para estimar o gasto de calorias.'),
            _chips([
              ('sentado', 'Mais sentado'),
              ('em_pe', 'Em pé / caminhando'),
              ('fisico', 'Trabalho físico'),
            ], _work, (v) => _work = v),
            const SizedBox(height: 28),
            MooButton(label: 'Gerar meu plano', icon: Icons.auto_awesome, expand: true, onPressed: _generate),
            if (!widget.redo) ...[
              const SizedBox(height: 8),
              TextButton(
                onPressed: () => _restore(context),
                child: const Text('Já usa o app em outro celular? Restaurar backup'),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _restore(BuildContext context) async {
    final c = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Restaurar backup'),
        content: MooTextField(controller: c, label: 'Cole aqui o texto do backup', minLines: 4, maxLines: 8),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Restaurar')),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await Store.instance.importJson(c.text);
      Store.instance.data.profile.onboarded = true;
      await Store.instance.save();
    } catch (_) {
      if (context.mounted) showSnack(context, 'Texto inválido: não é um backup do MyMooscles.');
    }
  }
}

/// Mostra o plano gerado antes de salvar.
class PlanPreviewPage extends StatelessWidget {
  final PlanInput input;
  final bool redo;
  final Future<void> Function() apply;
  const PlanPreviewPage({super.key, required this.input, required this.redo, required this.apply});

  @override
  Widget build(BuildContext context) {
    final t = mt(context);
    final plan = generatePlan(input);
    return Scaffold(
      appBar: mooAppBar(context, 'Seu plano', subtitle: splitDescription(input.days)),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 12),
          child: Row(
            children: [
              Expanded(
                child: MooButton(
                  label: 'Mudar respostas',
                  icon: Icons.arrow_back,
                  primary: false,
                  expand: true,
                  onPressed: () => Navigator.pop(context),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: MooButton(
                  label: redo ? 'Substituir' : 'Começar',
                  icon: Icons.check,
                  expand: true,
                  onPressed: () async {
                    final nav = Navigator.of(context);
                    await apply();
                    nav.popUntil((r) => r.isFirst);
                  },
                ),
              ),
            ],
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
        children: [
          Text(
            'Cada exercício pode ser trocado, editado ou removido depois em Treinos. '
            'Na primeira semana, descubra as cargas: termine cada série com 1–2 repetições sobrando.',
            style: t.body(14, color: t.muted),
          ),
          const SizedBox(height: 12),
          for (final w in plan)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: MooCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        CodeBadge(w.code, size: 36),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(w.name, style: t.body(16, weight: FontWeight.w700)),
                              Text(weekdayNames[w.weekday], style: t.body(13, color: t.muted)),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    for (final e in w.exercises)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 3),
                        child: Row(
                          children: [
                            Expanded(child: Text(e.name, style: t.body(14))),
                            Text(
                              '${e.sets} × ${e.repMin}–${e.repMax}${e.timed ? ' s' : ''}',
                              style: t.body(14, weight: FontWeight.w600, color: t.muted),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
