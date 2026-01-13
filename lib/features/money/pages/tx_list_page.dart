import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';

import '../models/aqsha_tx.dart';
import '../services/tx_store.dart';
import '../services/category_store.dart';
import 'add_tx_page.dart';

enum TxListMode { expense, income }

class TxListPage extends StatefulWidget {
  final TxListMode mode;
  const TxListPage({super.key, required this.mode});

  @override
  State<TxListPage> createState() => _TxListPageState();
}

class _TxListPageState extends State<TxListPage> {
  String _period = 'month'; // today/week/month (income үшін тек month қолданамыз)

  bool _isKzt(AqshaTx tx) => tx.currency.toUpperCase() == 'KZT';

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  ({DateTime start, DateTime end}) _weekRange(DateTime now) {
    final start = DateTime(now.year, now.month, now.day)
        .subtract(Duration(days: now.weekday - 1));
    final end = start.add(const Duration(days: 7));
    return (start: start, end: end);
  }

  ({DateTime start, DateTime end}) _monthRange(DateTime now) {
    final start = DateTime(now.year, now.month, 1);
    final end = DateTime(now.year, now.month + 1, 1);
    return (start: start, end: end);
  }

  bool _inPeriod(DateTime dt) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final week = _weekRange(now);
    final month = _monthRange(now);

    if (_period == 'today') return _isSameDay(dt, today);
    if (_period == 'week') {
      return dt.isAfter(week.start.subtract(const Duration(milliseconds: 1))) &&
          dt.isBefore(week.end);
    }
    return dt.isAfter(month.start.subtract(const Duration(milliseconds: 1))) &&
        dt.isBefore(month.end);
  }

  @override
  Widget build(BuildContext context) {
    final box = TxStore.box();
    final f = NumberFormat.decimalPattern();

    final isExpense = widget.mode == TxListMode.expense;
    final title = isExpense ? 'Барлық шығындар' : 'Барлық кірістер';

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: [
          if (isExpense)
            PopupMenuButton<String>(
              initialValue: _period,
              onSelected: (v) => setState(() => _period = v),
              itemBuilder: (_) => const [
                PopupMenuItem(value: 'today', child: Text('Бүгін')),
                PopupMenuItem(value: 'week', child: Text('Апта')),
                PopupMenuItem(value: 'month', child: Text('Ай')),
              ],
            )
          else
            const Padding(
              padding: EdgeInsets.only(right: 14),
              child: Center(child: Text('Ай')),
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Navigator.push(context, MaterialPageRoute(builder: (_) => const AddTxPage()));
        },
        child: const Icon(Icons.add),
      ),
      body: ValueListenableBuilder(
        valueListenable: box.listenable(),
        builder: (context, _, __) {
          final all = box.values.toList().reversed.toList();

          final txs = all.where((tx) {
            if (!_isKzt(tx)) return false;
            if (isExpense && tx.type != TxType.expense) return false;
            if (!isExpense && tx.type != TxType.income) return false;

            if (!isExpense) {
              // income үшін тек ай
              final now = DateTime.now();
              return tx.createdAt.year == now.year && tx.createdAt.month == now.month;
            }

            return _inPeriod(tx.createdAt);
          }).toList();

          if (txs.isEmpty) {
            return const Center(child: Text('Әзірге жазба жоқ.'));
          }

          return ListView.builder(
padding: const EdgeInsets.all(16),
            itemCount: txs.length,
            itemBuilder: (context, i) {
              final tx = txs[i];
              final dt = DateFormat('dd.MM, HH:mm').format(tx.createdAt);
              final cat = CategoryStore.byId(tx.categoryId);
              final catName = cat?.name ?? 'Категория';
              final catIcon = cat?.icon ?? Icons.category_outlined;
              final sign = tx.type == TxType.income ? '+' : '-';

              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  color: Colors.white,
                  border: Border.all(color: Colors.black.withOpacity(0.06)),
                ),
                child: ListTile(
                  leading: CircleAvatar(child: Icon(catIcon)),
                  title: Text(catName, style: const TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: Text(tx.note?.trim().isNotEmpty == true ? tx.note! : dt),
                  trailing: Text(
                    '$sign${f.format(tx.amount)} ₸',
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
