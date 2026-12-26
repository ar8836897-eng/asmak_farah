import 'package:material_ui/material_ui.dart';
import '../services/format_helpers.dart';
import '../state/shop_store.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';

class ReportsScreen extends StatefulWidget {
  final ShopStore store;
  const ReportsScreen({super.key, required this.store});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  int _days = 30; // 1 = today, 7, 30, 3650 = all

  @override
  Widget build(BuildContext context) {
    final store = widget.store;
    final c = store.settings.currencySymbol;
    final now = DateTime.now();
    final from = _days == 1
        ? startOfDay(now)
        : (_days >= 3650
            ? DateTime(2020)
            : startOfDay(now.subtract(Duration(days: _days - 1))));
    final salesIn =
        store.sales.where((s) => !s.createdAt.isBefore(from)).toList();
    final expIn =
        store.expenses.where((e) => !e.createdAt.isBefore(from)).toList();
    final bookingsIn =
        store.bookings.where((b) => !b.createdAt.isBefore(from)).toList();
    final totalSales = salesIn.fold<double>(0, (s, e) => s + e.total);
    final totalExp = expIn.fold<double>(0, (s, e) => s + e.amount);
    final netProfit = totalSales - totalExp;
    final salesColor = AppTheme.ledgerTextColor(context, value: totalSales);
    final expenseColor = AppTheme.ledgerTextColor(context,
        value: -totalExp, neutralOnZero: false);
    final netColor = AppTheme.ledgerTextColor(context, value: netProfit);
    final expenseBarColor =
        AppTheme.ledgerColor(value: -totalExp, neutralOnZero: false);
    final byPayment = <String, double>{};
    for (final s in salesIn) {
      byPayment[s.paymentMethodLabel] =
          (byPayment[s.paymentMethodLabel] ?? 0) + s.total;
    }
    final byExpCat = <String, double>{};
    for (final e in expIn) {
      byExpCat[e.categoryName] = (byExpCat[e.categoryName] ?? 0) + e.amount;
    }
    final byFish = <String, double>{};
    for (final s in salesIn) {
      for (final it in s.items) {
        byFish[it.name] = (byFish[it.name] ?? 0) + it.lineFishTotal;
      }
    }
    final topFish = byFish.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    String buildReportText() {
      final periodLabel = _days == 1
          ? 'اليوم'
          : (_days == 7
              ? 'آخر 7 أيام'
              : (_days == 30 ? 'آخر 30 يوم' : 'الكل'));
      final buf = StringBuffer();
      buf.writeln('📊 تقرير ${store.settings.shopName} ($periodLabel)');
      buf.writeln('══════════════════');
      buf.writeln(
          '• إجمالي المبيعات (${salesIn.length} فاتورة): ${formatMoney(totalSales, c)}');
      buf.writeln(
          '• إجمالي المصاريف (${expIn.length} مصروف): ${formatMoney(totalExp, c)}');
      buf.writeln('• صافي الربح: ${formatMoney(netProfit, c)}');
      buf.writeln('• حجوزات الفترة: ${bookingsIn.length}');
      if (byPayment.isNotEmpty) {
        buf.writeln('──────────────────');
        buf.writeln('تفاصيل طرق الدفع:');
        for (final e in byPayment.entries) {
          buf.writeln('  - ${e.key}: ${formatMoney(e.value, c)}');
        }
      }
      if (byExpCat.isNotEmpty) {
        buf.writeln('──────────────────');
        buf.writeln('تفاصيل المصاريف:');
        for (final e in byExpCat.entries) {
          buf.writeln('  - ${e.key}: ${formatMoney(e.value, c)}');
        }
      }
      return buf.toString();
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('التقارير والأرباح'),
        actions: [
          IconButton(
            tooltip: 'مشاركة التقرير',
            onPressed: () => showReceiptSheet(
              context,
              title: 'تقرير الأداء والأرباح',
              text: buildReportText(),
            ),
            icon: const Icon(Icons.share_rounded),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _rangeChip('اليوم فقط', 1),
                _rangeChip('آخر 7 أيام', 7),
                _rangeChip('آخر 30 يوم', 30),
                _rangeChip('الكل', 3650),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _metricRow(
                    'إجمالي المبيعات (${salesIn.length})',
                    formatMoney(totalSales, c),
                    salesColor,
                  ),
                  const Divider(height: 20),
                  _metricRow(
                    'إجمالي المصاريف (${expIn.length})',
                    formatMoney(totalExp, c),
                    expenseColor,
                  ),
                  const Divider(height: 20),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    decoration: AppTheme.ledgerCardDecoration(
                      context,
                      value: netProfit,
                      radius: 14,
                    ),
                    child: _metricRow(
                      netProfit < 0 ? 'صافي العجز' : 'صافي الربح',
                      formatMoney(netProfit, c),
                      netColor,
                      big: true,
                    ),
                  ),
                  const Divider(height: 20),
                  _metricRow(
                    'حجوزات الفترة',
                    '${bookingsIn.length} (منها ${bookingsIn.where((b) => b.source == "customer").length} من العملاء)',
                    Theme.of(context).colorScheme.primary,
                  ),
                ],
              ),
            ),
          ),
          if (byPayment.isNotEmpty) ...[
            const SizedBox(height: 18),
            const Text('المبيعات حسب طريقة الدفع',
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15.5)),
            const SizedBox(height: 8),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  children: byPayment.entries.map((e) {
                    final ratio = totalSales > 0 ? e.value / totalSales : 0.0;
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(e.key,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w700)),
                              Text(formatMoney(e.value, c)),
                            ],
                          ),
                          const SizedBox(height: 4),
                          LinearProgressIndicator(
                            value: ratio.clamp(0.0, 1.0),
                            minHeight: 7,
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
          ],
          if (byExpCat.isNotEmpty) ...[
            const SizedBox(height: 18),
            const Text('المصاريف حسب الفئة',
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15.5)),
            const SizedBox(height: 8),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  children: byExpCat.entries.map((e) {
                    final ratio = totalExp > 0 ? e.value / totalExp : 0.0;
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(e.key,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w700)),
                              Text(
                                formatMoney(e.value, c),
                                style: TextStyle(color: expenseColor),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          LinearProgressIndicator(
                            value: ratio.clamp(0.0, 1.0),
                            minHeight: 7,
                            color: expenseBarColor,
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
          ],
          if (topFish.isNotEmpty) ...[
            const SizedBox(height: 18),
            const Text('الأصناف الأعلى إيراداً',
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15.5)),
            const SizedBox(height: 8),
            Card(
              child: Column(
                children: topFish
                    .take(8)
                    .map((e) => ListTile(
                          dense: true,
                          leading: const Icon(Icons.set_meal_rounded),
                          title: Text(e.key,
                              style:
                                  const TextStyle(fontWeight: FontWeight.w700)),
                          trailing: Text(formatMoney(e.value, c),
                              style: const TextStyle(
                                  fontWeight: FontWeight.w800)),
                        ))
                    .toList(),
              ),
            ),
          ],
          const SizedBox(height: 18),
          ElevatedButton.icon(
            onPressed: () => showReceiptSheet(
              context,
              title: 'تصدير ومشاركة التقرير',
              text: buildReportText(),
            ),
            icon: const Icon(Icons.share_rounded),
            label: const Text('تصدير ومشاركة التقرير'),
          ),
        ],
      ),
    );
  }

  Widget _rangeChip(String label, int days) {
    return Padding(
      padding: const EdgeInsets.only(left: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: _days == days,
        onSelected: (_) => setState(() => _days = days),
      ),
    );
  }

  Widget _metricRow(String label, String value, Color color,
      {bool big = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
            style: TextStyle(
                fontWeight: big ? FontWeight.w800 : FontWeight.w600,
                fontSize: big ? 16 : 14)),
        Text(
          value,
          style: TextStyle(
            color: color,
            fontWeight: FontWeight.w800,
            fontSize: big ? 20 : 15,
          ),
        ),
      ],
    );
  }
}
