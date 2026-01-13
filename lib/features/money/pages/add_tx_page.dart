import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'categories_page.dart';
import '../models/aqsha_tx.dart';
import '../models/aqsha_category.dart';
import '../services/tx_store.dart';
import '../services/category_store.dart';

class AddTxPage extends StatefulWidget {
  final AqshaTx? existing;
  const AddTxPage({super.key, this.existing});

  @override
  State<AddTxPage> createState() => _AddTxPageState();
}

class _AddTxPageState extends State<AddTxPage> {
  late TxType _type;
  final _amountCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();

  String _currency = 'KZT';
  String? _categoryId;

  CategoryType get _catType =>
      _type == TxType.expense ? CategoryType.expense : CategoryType.income;

  @override
  void initState() {
    super.initState();

    _type = widget.existing?.type ?? TxType.expense;
    _currency = widget.existing?.currency ?? 'KZT';
    _categoryId = widget.existing?.categoryId;
    _amountCtrl.text = widget.existing?.amount.toString() ?? '';
    _noteCtrl.text = widget.existing?.note ?? '';
  }

  @override
  void dispose() {
    _amountCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final raw = _amountCtrl.text.replaceAll(' ', '').trim();
    final amount = int.tryParse(raw);

    if (amount == null || amount <= 0) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Сома дұрыс емес')));
      return;
    }

    if (_categoryId == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Категория таңда')));
      return;
    }

    final tx = AqshaTx(
      type: _type,
      amount: amount,
      currency: _currency,
      categoryId: _categoryId!,
      note: _noteCtrl.text.trim().isEmpty ? null : _noteCtrl.text.trim(),
      createdAt: widget.existing?.createdAt ?? DateTime.now(),
    );

    final box = TxStore.box();
    if (widget.existing == null) {
      await TxStore.add(tx);
    } else {
      final key = widget.existing!.key as int;
      await box.put(key, tx);
    }

    if (!mounted) return;
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final cats = CategoryStore.list(_catType);
    _categoryId ??= cats.isNotEmpty ? cats.first.id : null;

    final nowText = DateFormat('dd.MM.yyyy, HH:mm').format(DateTime.now());

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.existing == null ? 'Қосу' : 'Түзету'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              color: Colors.white,
              border: Border.all(color: Colors.black.withOpacity(0.06)),
            ),
            child: SegmentedButton<TxType>(
              segments: const [
                ButtonSegment(value: TxType.expense, label: Text('Шығын')),
                ButtonSegment(value: TxType.income, label: Text('Табыс')),
              ],
              selected: {_type},
              onSelectionChanged: (s) {
                setState(() {
                  _type = s.first;
                  final newCats = CategoryStore.list(_catType);
                  _categoryId = newCats.isNotEmpty ? newCats.first.id : null;
                });
              },
            ),
          ),
          const SizedBox(height: 12),

          _Card(
            title: 'Уақыты',
            child: Text(widget.existing == null ? nowText : 'Сақталған жазба'),
          ),
          const SizedBox(height: 12),

          _Card(
  title: 'Категория',
  child: DropdownButtonFormField<String>(
    value: _categoryId,
    items: [
      ...cats.map((c) => DropdownMenuItem(
            value: c.id,
            child: Row(
              children: [
                Icon(c.icon),
                const SizedBox(width: 10),
                Text(c.name),
              ],
            ),
          )),
      const DropdownMenuItem(
        value: 'add',
        child: Row(
          children: [
            Icon(Icons.add),
            SizedBox(width: 10),
            Text('Категория қосу'),
          ],
        ),
      ),
    ],
    onChanged: (v) async {
      if (v == 'add') {
        // Категория басқару экранына жібереміз
        await Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => CategoriesPage(type: _catType)),
        );

        // Қайтып келгенде, қайтадан cats жаңарады.
        // Бірінші категорияны таңдап қоямыз.
        final refreshed = CategoryStore.list(_catType);
        setState(() {
          _categoryId = refreshed.isNotEmpty ? refreshed.first.id : null;
        });
        return;
      }

      setState(() => _categoryId = v);
    },
  ),
),

          _Card(
            title: 'Сома',
            child: TextField(
              controller: _amountCtrl,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                hintText: 'Мысалы: 1500',
                suffixText: _currency,
                border: const OutlineInputBorder(),
              ),
            ),
          ),
          const SizedBox(height: 12),

          _Card(
            title: 'Валюта',
            child: DropdownButtonFormField<String>(
              value: _currency,
              items: const [
                DropdownMenuItem(value: 'KZT', child: Text('KZT')),
                DropdownMenuItem(value: 'RUB', child: Text('RUB')),
                DropdownMenuItem(value: 'USD', child: Text('USD')),
              ],
              onChanged: (v) => setState(() => _currency = v ?? 'KZT'),
            ),
          ),
          const SizedBox(height: 12),

          _Card(
            title: 'Комментарий (optional)',
            child: TextField(
              controller: _noteCtrl,
              decoration: const InputDecoration(
                hintText: 'Мысалы: такси, кофе, т.б.',
                border: OutlineInputBorder(),
              ),
            ),
          ),
          const SizedBox(height: 16),

          FilledButton.icon(
            onPressed: _save,
            icon: const Icon(Icons.save),
            label: Text(widget.existing == null ? 'Сақтау' : 'Жаңарту'),
          ),
        ],
      ),
    );
  }
}

class _Card extends StatelessWidget {
  final String title;
  final Widget child;

  const _Card({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: Colors.white,
        border: Border.all(color: Colors.black.withOpacity(0.06)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }
}
