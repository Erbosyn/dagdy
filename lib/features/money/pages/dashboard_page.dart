import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';

import '../models/aqsha_tx.dart';
import '../services/tx_store.dart';
import 'add_tx_page.dart';
import 'tx_list_page.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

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

  int _sum(List<AqshaTx> list, TxType type, String period) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final week = _weekRange(now);
    final month = _monthRange(now);

    bool inPeriod(DateTime dt) {
      if (period == 'today') return _isSameDay(dt, today);
      if (period == 'week') return dt.isAfter(week.start.subtract(const Duration(milliseconds: 1))) && dt.isBefore(week.end);
      return dt.isAfter(month.start.subtract(const Duration(milliseconds: 1))) && dt.isBefore(month.end);
    }

    int total = 0;
    for (final tx in list) {
      if (!_isKzt(tx)) continue; // тек KZT
      if (tx.type != type) continue;
      if (!inPeriod(tx.createdAt)) continue;
      total += tx.amount;
    }
    return total;
  }

  int _balanceMonth(List<AqshaTx> list) {
    final income = _sum(list, TxType.income, 'month');
    final expense = _sum(list, TxType.expense, 'month');
    return income - expense;
  }

  @override
  Widget build(BuildContext context) {
    final box = TxStore.box();
    final f = NumberFormat.decimalPattern();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Aqsha'),
        centerTitle: true,
      ),
      body: ValueListenableBuilder(
        valueListenable: box.listenable(),
        builder: (context, _, __) {
          final all = box.values.toList();

          final expToday = _sum(all, TxType.expense, 'today');
          final expWeek = _sum(all, TxType.expense, 'week');
          final expMonth = _sum(all, TxType.expense, 'month');

          final incMonth = _sum(all, TxType.income, 'month');
          final balMonth = _balanceMonth(all);

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _CardBlock(
                title: 'Шығындар',
                badgeText: 'KZT',
                actionIcon: Icons.add,
                onAction: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const AddTxPage(),
                    ),
                  );
                },
                rows: [
                  _RowItem(label: 'Бүгін', value: '${f.format(expToday)} ₸'),
                  _RowItem(label: 'Апта', value: '${f.format(expWeek)} ₸'),
                  _RowItem(label: 'Ай', value: '${f.format(expMonth)} ₸'),
                ],
              ),
              const SizedBox(height: 12),

              _CardBlock(
                title: 'Табыс',
                badgeText: 'KZT',
                actionIcon: Icons.add,
                onAction: () async {
                  // Табыс қосу үшін AddTxPage ашып, бірден income таңдап жібереміз
                  await Navigator.push(
                    context,

MaterialPageRoute(
                      builder: (_) => const AddTxPage(),
                    ),
                  );
                },
                rows: [
                  _RowItem(label: 'Ай', value: '${f.format(incMonth)} ₸'),
                ],
              ),
              const SizedBox(height: 12),

              _CardBlock(
                title: 'Баланс',
                badgeText: 'KZT',
                actionIcon: Icons.pie_chart_outline,
                onAction: () {
                  // Диаграмма кейін қосамыз (келесі қадам)
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Диаграмма: келесі қадам')),
                  );
                },
                rows: [
                  _RowItem(label: 'Ай', value: '${f.format(balMonth)} ₸'),
                ],
              ),
              const SizedBox(height: 18),

              Row(
                children: [
                  Expanded(
                    child: _BigNavButton(
                      icon: Icons.shopping_bag_outlined,
                      label: 'Барлық шығындар',
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const TxListPage(mode: TxListMode.expense),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _BigNavButton(
                      icon: Icons.attach_money,
                      label: 'Барлық кірістер',
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const TxListPage(mode: TxListMode.income),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 40),
            ],
          );
        },
      ),
    );
  }
}

class _CardBlock extends StatelessWidget {
  final String title;
  final String badgeText;
  final IconData actionIcon;
  final VoidCallback onAction;
  final List<_RowItem> rows;

  const _CardBlock({
    required this.title,
    required this.badgeText,
    required this.actionIcon,
    required this.onAction,
    required this.rows,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        color: Colors.white,
        border: Border.all(color: Colors.black.withOpacity(0.06)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(999),
                  color: Colors.black.withOpacity(0.06),
                ),
                child: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
              ),
              const Spacer(),
              Text(badgeText, style: TextStyle(color: Colors.black.withOpacity(0.5))),
              const SizedBox(width: 10),
              InkWell(
                onTap: onAction,
                borderRadius: BorderRadius.circular(999),
                child: CircleAvatar(
                  radius: 18,
                  backgroundColor: Colors.black.withOpacity(0.06),

child: Icon(actionIcon, size: 20),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ...rows.map((r) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  children: [
                    Expanded(child: Text(r.label, style: const TextStyle(fontSize: 15))),
                    Text(r.value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                  ],
                ),
              )),
        ],
      ),
    );
  }
}

class _RowItem {
  final String label;
  final String value;
  _RowItem({required this.label, required this.value});
}

class _BigNavButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _BigNavButton({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          color: Colors.white,
          border: Border.all(color: Colors.black.withOpacity(0.06)),
        ),
        child: Column(
          children: [
            Icon(icon, size: 38),
            const SizedBox(height: 10),
            Text(label, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.w700)),
          ],
        ),
      ),
    );
  }
}
