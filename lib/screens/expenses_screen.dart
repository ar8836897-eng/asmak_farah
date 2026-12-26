import 'package:material_ui/material_ui.dart';

import '../models/shop_models.dart';
import '../services/format_helpers.dart';
import '../state/shop_store.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';
import 'customization_screen.dart';

class ExpensesScreen extends StatefulWidget {
  final ShopStore store;
  final bool openEditorOnStart;

  const ExpensesScreen({
    super.key,
    required this.store,
    this.openEditorOnStart = false,
  });

  @override
  State<ExpensesScreen> createState() => _ExpensesScreenState();
}

class _ExpensesScreenState extends State<ExpensesScreen> {
  String _catFilter = 'all';

  @override
  void initState() {
    super.initState();
    if (widget.openEditorOnStart) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) openExpenseEditor(context, widget.store);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final store = widget.store;
    final c = store.settings.currencySymbol;
    final filtered = _catFilter == 'all'
        ? store.expenses
        : store.expenses.where((e) => e.categoryId == _catFilter).toList();
    final sumExp = filtered.fold<double>(0, (s, e) => s + e.amount);

    return Scaffold(
      appBar: AppBar(
        title: const Text('المصاريف والمشتريات'),
        actions: [
          IconButton(
            tooltip: 'تخصيص فئات المصاريف',
            icon: const Icon(Icons.tune_rounded),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      CustomizationScreen(store: store, initialTab: 4),
                ),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: AppTheme.ledgerCardDecoration(
                context,
                value: -sumExp,
                neutralOnZero: false,
                radius: 16,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('إجمالي المصاريف المعروضة',
                            style: TextStyle(fontSize: 12.5)),
                        Text(
                          formatMoney(sumExp, c),
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: AppTheme.ledgerTextColor(
                              context,
                              value: -sumExp,
                              neutralOnZero: false,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  StatusBadge(
                    label: '${filtered.length} مصروف',
                    color: AppTheme.expenseRed,
                  ),
                ],
              ),
            ),
          ),
          SizedBox(
            height: 48,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              children: [
                FilterChip(
                  label: Text('الكل (${store.expenses.length})'),
                  selected: _catFilter == 'all',
                  onSelected: (_) => setState(() => _catFilter = 'all'),
                ),
                const SizedBox(width: 8),
                ...store.expenseCategories.map((cat) => Padding(
                      padding: const EdgeInsets.only(left: 8),
                      child: FilterChip(
                        avatar: Icon(cat.icon, size: 16, color: cat.color),
                        label: Text(cat.name),
                        selected: _catFilter == cat.id,
                        onSelected: (_) => setState(() => _catFilter = cat.id),
                      ),
                    )),
              ],
            ),
          ),
          Expanded(
            child: filtered.isEmpty
                ? EmptyStateCard(
                    icon: Icons.payments_outlined,
                    title: 'لا توجد مصاريف مسجلة',
                    subtitle: 'سجّل مصاريف شراء الأسماك والثلج والرواتب لاحتساب صافي الربح',
                    action: ElevatedButton.icon(
                      onPressed: () => openExpenseEditor(context, store),
                      icon: const Icon(Icons.add_rounded),
                      label: const Text('تسجيل مصروف'),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                    itemCount: filtered.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (ctx, i) {
                      final e = filtered[i];
                      final cat = store.expenseCategoryById(e.categoryId);
                      final color = cat?.color ?? AppTheme.expenseRed;
                      return Card(
                        child: ListTile(
                          onTap: () =>
                              openExpenseEditor(ctx, store, existing: e),
                          leading: CircleAvatar(
                            backgroundColor: color.withValues(alpha: 0.14),
                            child: Icon(
                              cat?.icon ?? Icons.receipt_long_rounded,
                              color: color,
                            ),
                          ),
                          title: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  e.title,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w800),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              Text(
                                formatMoney(e.amount, c),
                                style: TextStyle(
                                  fontWeight: FontWeight.w800,
                                  color: AppTheme.ledgerTextColor(
                                    ctx,
                                    value: -e.amount,
                                    neutralOnZero: false,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: 3),
                              Wrap(
                                spacing: 6,
                                runSpacing: 4,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  StatusBadge(
                                    label: e.categoryName,
                                    color: color,
                                  ),
                                  Text(
                                    formatDateTime(e.createdAt),
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      color: Theme.of(ctx)
                                          .colorScheme
                                          .onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                              if (e.notes.isNotEmpty) ...[
                                const SizedBox(height: 3),
                                Text(e.notes,
                                    style: const TextStyle(fontSize: 12)),
                              ],
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'fab_expenses',
        onPressed: () => openExpenseEditor(context, store),
        icon: const Icon(Icons.add_rounded),
        label: const Text('تسجيل مصروف'),
      ),
    );
  }
}

Future<void> openExpenseEditor(
  BuildContext context,
  ShopStore store, {
  ExpenseRecord? existing,
}) async {
  final cats = store.enabledExpenseCategories.isNotEmpty
      ? store.enabledExpenseCategories
      : store.expenseCategories;
  final titleCtrl = TextEditingController(text: existing?.title ?? '');
  final amountCtrl = TextEditingController(
    text: existing != null ? formatQty(existing.amount) : '',
  );
  final notesCtrl = TextEditingController(text: existing?.notes ?? '');
  String catId = existing?.categoryId ?? (cats.isNotEmpty ? cats.first.id : 'other');
  if (cats.isNotEmpty && !cats.any((c) => c.id == catId)) {
    catId = cats.first.id;
  }
  final c = store.settings.currencySymbol;

  final saved = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setState) => SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(
              16, 4, 16, 16 + MediaQuery.of(ctx).viewInsets.bottom),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        existing == null ? 'تسجيل مصروف جديد' : 'تعديل المصروف',
                        style: Theme.of(ctx)
                            .textTheme
                            .titleMedium
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                    ),
                    if (existing != null)
                      IconButton(
                        icon: const Icon(Icons.delete_outline_rounded,
                            color: AppTheme.expenseRed),
                        onPressed: () async {
                          final ok = await confirmDelete(
                            ctx,
                            title: 'حذف المصروف؟',
                            message: 'سيتم حذف "${existing.title}".',
                          );
                          if (ok) {
                            await store.deleteExpense(existing.id);
                            if (ctx.mounted) Navigator.pop(ctx, false);
                          }
                        },
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: titleCtrl,
                  decoration: const InputDecoration(
                    labelText: 'بيان المصروف *',
                    hintText: 'مثال: شراء هامور، ثلج، فاتورة كهرباء...',
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: amountCtrl,
                        keyboardType: const TextInputType.numberWithOptions(
                            decimal: true),
                        decoration: InputDecoration(labelText: 'المبلغ ($c) *'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: catId,
                        isExpanded: true,
                        decoration: const InputDecoration(labelText: 'الفئة'),
                        items: cats
                            .map((cat) => DropdownMenuItem(
                                  value: cat.id,
                                  child: Text(cat.name,
                                      overflow: TextOverflow.ellipsis),
                                ))
                            .toList(),
                        onChanged: (v) {
                          if (v != null) setState(() => catId = v);
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: notesCtrl,
                  decoration:
                      const InputDecoration(labelText: 'ملاحظات (اختياري)'),
                ),
                const SizedBox(height: 14),
                ElevatedButton.icon(
                  onPressed: () async {
                    final amount = parseArabicNumber(amountCtrl.text);
                    if (titleCtrl.text.trim().isEmpty || amount <= 0) {
                      showSnack(ctx, 'أدخل بيان المصروف ومبلغاً صحيحاً',
                          isError: true);
                      return;
                    }
                    final cat = store.expenseCategoryById(catId);
                    await store.saveExpense(ExpenseRecord(
                      id: existing?.id ?? store.newId('exp'),
                      categoryId: catId,
                      categoryName: cat?.name ?? 'أخرى',
                      title: titleCtrl.text.trim(),
                      amount: amount,
                      notes: notesCtrl.text.trim(),
                      createdAt: existing?.createdAt ?? DateTime.now(),
                    ));
                    if (ctx.mounted) Navigator.pop(ctx, true);
                  },
                  icon: const Icon(Icons.save_rounded),
                  label: const Text('حفظ المصروف'),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );

  titleCtrl.dispose();
  amountCtrl.dispose();
  notesCtrl.dispose();

  if (saved == true && context.mounted) {
    showSnack(context, 'تم حفظ المصروف بنجاح');
  }
}
