import 'package:flutter/material.dart';

import '../food_db.dart';
import '../models.dart';
import '../store.dart';
import '../util.dart';
import 'widgets.dart';

/// Diário em forma de conversa: a pessoa escreve o que comeu e o app estima
/// calorias e proteína pelo banco de alimentos, e pergunta em qual refeição salvar.
class FoodChatPage extends StatefulWidget {
  final DateTime day;
  const FoodChatPage({super.key, required this.day});

  @override
  State<FoodChatPage> createState() => _FoodChatPageState();
}

class _Pending {
  final String text;
  final ParsedMeal parsed;
  double kcal;
  double protein;
  String? mealKey; // null = extra
  _Pending(this.text, this.parsed, this.kcal, this.protein, this.mealKey);
}

class _FoodChatPageState extends State<FoodChatPage> {
  final _input = TextEditingController();
  final _scroll = ScrollController();
  late final DateTime _day = dayOnly(widget.day);
  _Pending? _pending;

  @override
  void dispose() {
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  /// Refeição do plano mais provável para agora (última cujo horário já passou).
  String? _guessMeal() {
    final meals = Store.instance.data.meals;
    if (meals.isEmpty) return null;
    if (!sameDay(_day, DateTime.now())) return null;
    final now = TimeOfDay.now();
    final nowMin = now.hour * 60 + now.minute;
    Meal? best;
    var bestMin = -1;
    for (final m in meals) {
      final parts = m.time.split(':');
      final h = int.tryParse(parts.isNotEmpty ? parts[0] : '');
      final mi = int.tryParse(parts.length > 1 ? parts[1] : '0') ?? 0;
      if (h == null) continue;
      final min = h * 60 + mi;
      if (min <= nowMin + 30 && min > bestMin) {
        best = m;
        bestMin = min;
      }
    }
    return (best ?? meals.first).key;
  }

  void _send() {
    final text = _input.text.trim();
    if (text.isEmpty) return;
    final parsed = parseMeal(text);
    setState(() {
      _pending = _Pending(
        text,
        parsed,
        parsed.kcal.roundToDouble(),
        parsed.protein.roundToDouble(),
        _guessMeal(),
      );
      _input.clear();
    });
    _toEnd();
  }

  void _toEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(_scroll.position.maxScrollExtent,
            duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
      }
    });
  }

  Future<void> _save() async {
    final p = _pending;
    if (p == null) return;
    final store = Store.instance;
    Meal? meal;
    for (final m in store.data.meals) {
      if (m.key == p.mealKey) meal = m;
    }
    if (meal == null) {
      await store.addFood(FoodEntry(date: _day, status: 'extra', text: p.text, kcal: p.kcal, protein: p.protein));
    } else {
      final existing = store.mealEntry(_day, meal);
      if (existing != null && (existing.status == 'troca') && existing.text.trim().isNotEmpty) {
        existing
          ..text = '${existing.text} + ${p.text}'
          ..kcal = (existing.kcal ?? 0) + p.kcal
          ..protein = (existing.protein ?? 0) + p.protein;
        await store.save();
      } else {
        await store.setMealStatus(_day, meal, 'troca', text: p.text);
        final e = store.mealEntry(_day, meal);
        if (e != null) {
          e
            ..kcal = p.kcal
            ..protein = p.protein;
          await store.save();
        }
      }
    }
    if (!mounted) return;
    setState(() => _pending = null);
    _toEnd();
  }

  Future<void> _markOk(Meal m) async {
    await Store.instance.setMealStatus(_day, m, 'ok');
    if (!mounted) return;
    setState(() => _pending = null);
    _toEnd();
  }

  Future<void> _adjust() async {
    final p = _pending;
    if (p == null) return;
    final k = TextEditingController(text: fmtNum(p.kcal, 0));
    final pr = TextEditingController(text: fmtNum(p.protein, 0));
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Ajustar números'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            NumberField(controller: k, label: 'Calorias', suffix: 'kcal', decimal: false),
            const SizedBox(height: 10),
            NumberField(controller: pr, label: 'Proteína', suffix: 'g', decimal: false),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('OK')),
        ],
      ),
    );
    if (ok == true) {
      setState(() {
        p.kcal = parseNum(k.text) ?? p.kcal;
        p.protein = parseNum(pr.text) ?? p.protein;
      });
    }
  }

  String _mealName(String key) {
    for (final m in Store.instance.data.meals) {
      if (m.key == key) return m.title;
    }
    return 'Refeição';
  }

  @override
  Widget build(BuildContext context) {
    final store = Store.instance;
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final t = mt(context);
        final entries = store.foodOn(_day).where((f) => f.status != 'pulou').toList();
        final isToday = sameDay(_day, DateTime.now());
        final bubbles = <Widget>[
          _AppBubble(
            child: Text(
              'Me conta o que você comeu, do jeito que falaria. Ex.: "2 ovos mexidos, 1 pão francês e café" '
              'ou "120 g de frango, 3 colheres de arroz e uma concha de feijão". '
              'Eu estimo calorias e proteína e você escolhe a refeição.',
              style: t.body(14),
            ),
          ),
        ];
        for (final e in entries) {
          if (e.status == 'ok') {
            bubbles.add(_AppBubble(
              child: Text('✓ ${_mealName(e.mealKey)} como no plano', style: t.body(14, weight: FontWeight.w600)),
            ));
            continue;
          }
          if (e.text.trim().isEmpty) continue;
          bubbles.add(_UserBubble(
            text: e.text,
            onLongPress: () async {
              final ok = await confirmDialog(context, 'Apagar registro?', e.text, ok: 'Apagar');
              if (ok) await store.deleteFood(e);
            },
          ));
          final where = e.status == 'extra' ? 'Extra' : _mealName(e.mealKey);
          bubbles.add(_AppBubble(
            child: Text(
              '$where · ~${fmtNum(e.kcal ?? 0, 0)} kcal · ${fmtNum(e.protein ?? 0, 0)} g de proteína',
              style: t.body(14, weight: FontWeight.w600),
            ),
          ));
        }
        final p = _pending;
        if (p != null) {
          bubbles.add(_UserBubble(text: p.text));
          bubbles.add(_AppBubble(child: _pendingReply(context, p)));
        }
        return Scaffold(
          appBar: mooAppBar(
            context,
            'Escrever o que comi',
            subtitle: isToday ? 'Hoje · ${fmtDate(_day)}' : fmtDate(_day),
          ),
          body: Column(
            children: [
              Expanded(
                child: ListView(
                  controller: _scroll,
                  padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
                  children: bubbles,
                ),
              ),
              SafeArea(
                top: false,
                child: Container(
                  padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
                  decoration: BoxDecoration(
                    color: t.surf,
                    border: Border(top: BorderSide(color: t.line)),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _input,
                          minLines: 1,
                          maxLines: 4,
                          textCapitalization: TextCapitalization.sentences,
                          textInputAction: TextInputAction.send,
                          onSubmitted: (_) => _send(),
                          decoration: t.input('O que você comeu?', dense: true),
                        ),
                      ),
                      const SizedBox(width: 6),
                      IconButton.filled(
                        tooltip: 'Enviar',
                        onPressed: _send,
                        icon: const Icon(Icons.send),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _pendingReply(BuildContext context, _Pending p) {
    final t = mt(context);
    final meals = Store.instance.data.meals;
    final known = p.parsed.known;
    final unknown = p.parsed.unknown;
    if (known.isEmpty) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Não reconheci nenhum alimento. Se foi a refeição do plano, marque qual. '
            'Ou salve o texto e ajuste os números.',
            style: t.body(14),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final m in meals)
                ActionChip(label: Text('✓ ${m.title}'), onPressed: () => _markOk(m)),
            ],
          ),
          const SizedBox(height: 8),
          _mealChips(context, p, meals),
          const SizedBox(height: 8),
          _actions(context),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Entendi:', style: t.body(14, weight: FontWeight.w700)),
        const SizedBox(height: 4),
        for (final i in known)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 2),
            child: Row(
              children: [
                Expanded(
                  child: Text('${i.food!.name} · ${i.amount} (~${fmtNum(i.grams, 0)} g)', style: t.body(13)),
                ),
                Text('${fmtNum(i.kcal, 0)} kcal · ${fmtNum(i.protein, 0)} g',
                    style: t.body(13, color: t.muted)),
              ],
            ),
          ),
        if (unknown.isNotEmpty) ...[
          const SizedBox(height: 6),
          Text(
            'Não reconheci: ${unknown.map((u) => '"${u.text}"').join(', ')}. '
            'Se quiser, diga em gramas ou ajuste o total.',
            style: t.body(13, color: t.muted),
          ),
        ],
        const SizedBox(height: 8),
        Text('Total: ~${fmtNum(p.kcal, 0)} kcal · ${fmtNum(p.protein, 0)} g de proteína',
            style: t.body(15, weight: FontWeight.w800, color: t.acc)),
        const SizedBox(height: 10),
        Text('Salvar em:', style: t.body(13, color: t.muted)),
        const SizedBox(height: 4),
        _mealChips(context, p, meals),
        const SizedBox(height: 8),
        _actions(context),
      ],
    );
  }

  Widget _mealChips(BuildContext context, _Pending p, List<Meal> meals) {
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        for (final m in meals)
          ChoiceChip(
            label: Text(m.title),
            selected: p.mealKey == m.key,
            onSelected: (_) => setState(() => p.mealKey = m.key),
          ),
        ChoiceChip(
          label: const Text('Extra'),
          selected: p.mealKey == null,
          onSelected: (_) => setState(() => p.mealKey = null),
        ),
      ],
    );
  }

  Widget _actions(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: MooButton(label: 'Ajustar', icon: Icons.tune, primary: false, expand: true, onPressed: _adjust),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: MooButton(label: 'Salvar', icon: Icons.check, expand: true, onPressed: _save),
        ),
      ],
    );
  }
}

class _UserBubble extends StatelessWidget {
  final String text;
  final VoidCallback? onLongPress;
  const _UserBubble({required this.text, this.onLongPress});

  @override
  Widget build(BuildContext context) {
    final t = mt(context);
    return Align(
      alignment: Alignment.centerRight,
      child: GestureDetector(
        onLongPress: onLongPress,
        child: Container(
          margin: const EdgeInsets.only(top: 8, left: 48),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: t.acc,
            borderRadius: BorderRadius.circular(t.radiusSmall + 4),
          ),
          child: Text(text, style: t.body(14, color: t.onAcc)),
        ),
      ),
    );
  }
}

class _AppBubble extends StatelessWidget {
  final Widget child;
  const _AppBubble({required this.child});

  @override
  Widget build(BuildContext context) {
    final t = mt(context);
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(top: 8, right: 32),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: t.surf2,
          borderRadius: BorderRadius.circular(t.radiusSmall + 4),
        ),
        child: child,
      ),
    );
  }
}
