import 'package:flutter/material.dart';

import '../logic.dart';
import '../models.dart';
import '../util.dart';
import 'widgets.dart';

String _signed(double v, [int d = 1]) => '${v > 0 ? '+' : ''}${fmtNum(v, d)}';

/// Evolução do treino: força por exercício, volume semanal e duração dos treinos.
class TrainingProgressCard extends StatefulWidget {
  final AppData data;
  const TrainingProgressCard({super.key, required this.data});

  @override
  State<TrainingProgressCard> createState() => _TrainingProgressCardState();
}

class _TrainingProgressCardState extends State<TrainingProgressCard> {
  String _view = 'exercicio'; // exercicio | volume | duracao
  String? _exercise;
  String _metric = 'e1rm'; // e1rm | carga | volume

  @override
  Widget build(BuildContext context) {
    final t = mt(context);
    final data = widget.data;
    final names = loggedExercises(data);
    if (data.sessions.isEmpty) {
      return MooCard(
        child: Text('Os treinos finalizados aparecem aqui: força por exercício, volume por semana e duração.',
            style: t.body(14, color: t.muted)),
      );
    }
    final exercise = (_exercise != null && names.contains(_exercise)) ? _exercise! : (names.isEmpty ? null : names.first);

    // Resumo das últimas 4 semanas.
    final since = dayOnly(DateTime.now()).subtract(const Duration(days: 28));
    final recent = data.sessions.where((s) => !s.start.isBefore(since)).toList();
    final durs = [
      for (final s in recent)
        if (s.end != null) s.end!.difference(s.start).inMinutes
    ];
    final avgDur = durs.isEmpty ? null : durs.reduce((a, b) => a + b) / durs.length;
    final vol4 = recent.fold<double>(0, (a, s) => a + s.volume) / 4;

    Widget chart;
    String caption;
    if (_view == 'volume') {
      final pts = weeklyVolume(data);
      chart = SimpleLineChart(points: pts, line: pts);
      caption = 'Volume por semana (carga × repetições, kg)';
    } else if (_view == 'duracao') {
      final pts = sessionDurations(data);
      chart = SimpleLineChart(points: pts, line: pts);
      caption = 'Duração de cada treino (min)';
    } else {
      final hist = exercise == null ? <LiftPoint>[] : liftHistory(data, exercise);
      final bodyweight = hist.isNotEmpty && hist.every((p) => p.topLoad == 0);
      final pts = <MapEntry<DateTime, double>>[
        for (final p in hist)
          MapEntry(
            p.date,
            bodyweight
                ? p.bestReps.toDouble()
                : (_metric == 'carga' ? p.topLoad : (_metric == 'volume' ? p.volume : p.e1rm)),
          ),
      ];
      chart = SimpleLineChart(points: pts, line: pts);
      if (bodyweight) {
        caption = 'Melhor série (repetições) em cada treino';
      } else if (_metric == 'carga') {
        caption = 'Carga mais alta em cada treino (kg${hist.isNotEmpty && hist.last.uni ? ', por lado' : ''})';
      } else if (_metric == 'volume') {
        caption = 'Volume do exercício em cada treino (kg)';
      } else {
        caption = '1RM estimado da melhor série (Epley). Sobe quando a carga ou as reps sobem.';
      }
      if (hist.length >= 2 && !bodyweight) {
        final first = hist.first;
        final last = hist.last;
        final d = _metric == 'carga'
            ? last.topLoad - first.topLoad
            : (_metric == 'volume' ? last.volume - first.volume : last.e1rm - first.e1rm);
        final pct = first.e1rm > 0 && _metric == 'e1rm' ? ' (${_signed(d / first.e1rm * 100, 0)}%)' : '';
        caption += '\n${_signed(d, 1)} kg$pct desde ${fmtDateShort(first.date)} · ${hist.length} treinos';
      }
    }

    return MooCard(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 22,
            runSpacing: 12,
            children: [
              StatTile(label: 'Treinos · 4 sem', value: '${recent.length}'),
              StatTile(
                label: 'Duração média',
                value: avgDur == null ? '—' : avgDur.round().toString(),
                unit: avgDur == null ? null : 'min',
              ),
              StatTile(label: 'Volume/semana', value: fmtNum(vol4 / 1000, 1), unit: 't', sub: 'média 4 sem'),
            ],
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final v in const [('exercicio', 'Por exercício'), ('volume', 'Volume semanal'), ('duracao', 'Duração')])
                ChoiceChip(
                  label: Text(v.$2),
                  selected: _view == v.$1,
                  visualDensity: VisualDensity.compact,
                  onSelected: (_) => setState(() => _view = v.$1),
                ),
            ],
          ),
          if (_view == 'exercicio' && exercise != null) ...[
            const SizedBox(height: 10),
            DropdownButtonFormField<String>(
              key: ValueKey(exercise),
              initialValue: exercise,
              isExpanded: true,
              decoration: t.input('Exercício', dense: true),
              items: [
                for (final n in names) DropdownMenuItem(value: n, child: Text(n, overflow: TextOverflow.ellipsis)),
              ],
              onChanged: (v) => setState(() => _exercise = v),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              children: [
                for (final m in const [('e1rm', 'Força (1RM est.)'), ('carga', 'Carga máx'), ('volume', 'Volume')])
                  ChoiceChip(
                    label: Text(m.$2),
                    selected: _metric == m.$1,
                    visualDensity: VisualDensity.compact,
                    onSelected: (_) => setState(() => _metric = m.$1),
                  ),
              ],
            ),
          ],
          const SizedBox(height: 10),
          chart,
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 6, 0, 0),
            child: Text(caption, style: t.body(12, color: t.muted)),
          ),
        ],
      ),
    );
  }
}
