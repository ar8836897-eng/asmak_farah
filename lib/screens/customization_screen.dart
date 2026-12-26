import 'package:material_ui/material_ui.dart';

import '../models/shop_models.dart';
import '../services/format_helpers.dart';
import '../state/shop_store.dart';
import '../widgets/common_widgets.dart';

class CustomizationScreen extends StatelessWidget {
  final ShopStore store;
  final int initialTab;

  const CustomizationScreen({
    super.key,
    required this.store,
    this.initialTab = 0,
  });

  static const _swatchColors = [
    0xFF11546E,
    0xFF0D3750,
    0xFF0F766E,
    0xFF15803D,
    0xFF3730A3,
    0xFF7C3AED,
    0xFFD97706,
    0xFFDC2626,
    0xFF475569,
  ];

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 5,
      initialIndex: initialTab.clamp(0, 4),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('تخصيص القوائم والخيارات'),
          bottom: const TabBar(
            isScrollable: true,
            tabs: [
              Tab(text: 'أنواع الأسماك'),
              Tab(text: 'الوحدات'),
              Tab(text: 'التجهيز'),
              Tab(text: 'طرق الدفع'),
              Tab(text: 'فئات المصاريف'),
            ],
          ),
        ),
        body: ListenableBuilder(
          listenable: store,
          builder: (context, _) {
            return TabBarView(
              children: [
                _buildFishCategoriesTab(context),
                _buildUnitsTab(context),
                _buildPrepTab(context),
                _buildPaymentsTab(context),
                _buildExpenseCategoriesTab(context),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildFishCategoriesTab(BuildContext context) {
    final items = store.fishCategories;
    return _ListTabScaffold(
      addLabel: 'إضافة نوع سمك',
      onAdd: () => _editFishCategory(context),
      itemCount: items.length,
      itemBuilder: (_, i) {
        final cat = items[i];
        return Card(
          child: ListTile(
            onTap: () => _editFishCategory(context, existing: cat),
            leading: CircleAvatar(
              backgroundColor: cat.color.withValues(alpha: 0.14),
              child: Icon(cat.icon, color: cat.color),
            ),
            title: Text(cat.name,
                style: const TextStyle(fontWeight: FontWeight.w700)),
            subtitle: Text(cat.enabled ? 'مفعّل' : 'موقوف'),
            trailing: Switch(
              value: cat.enabled,
              onChanged: (v) =>
                  store.saveFishCategory(cat.copyWith(enabled: v)),
            ),
          ),
        );
      },
    );
  }

  Widget _buildUnitsTab(BuildContext context) {
    final items = store.unitOptions;
    return _ListTabScaffold(
      addLabel: 'إضافة وحدة',
      onAdd: () => _editUnit(context),
      itemCount: items.length,
      itemBuilder: (_, i) {
        final u = items[i];
        return Card(
          child: ListTile(
            onTap: () => _editUnit(context, existing: u),
            leading: const CircleAvatar(child: Icon(Icons.scale_rounded)),
            title: Text(u.name,
                style: const TextStyle(fontWeight: FontWeight.w700)),
            subtitle: Text(u.enabled ? 'مفعّل' : 'موقوف'),
            trailing: Switch(
              value: u.enabled,
              onChanged: (v) => store.saveUnitOption(u.copyWith(enabled: v)),
            ),
          ),
        );
      },
    );
  }

  Widget _buildPrepTab(BuildContext context) {
    final items = store.prepOptions;
    final c = store.settings.currencySymbol;
    return _ListTabScaffold(
      addLabel: 'إضافة طريقة تجهيز',
      onAdd: () => _editPrep(context),
      itemCount: items.length,
      itemBuilder: (_, i) {
        final p = items[i];
        return Card(
          child: ListTile(
            onTap: () => _editPrep(context, existing: p),
            leading: const CircleAvatar(child: Icon(Icons.restaurant_rounded)),
            title: Text(p.name,
                style: const TextStyle(fontWeight: FontWeight.w700)),
            subtitle: Text(
              p.fee > 0
                  ? 'رسوم التجهيز: ${formatMoney(p.fee, c)} / وحدة'
                  : 'مجاناً',
            ),
            trailing: Switch(
              value: p.enabled,
              onChanged: (v) => store.savePrepOption(p.copyWith(enabled: v)),
            ),
          ),
        );
      },
    );
  }

  Widget _buildPaymentsTab(BuildContext context) {
    final items = store.paymentMethods;
    return _ListTabScaffold(
      addLabel: 'إضافة طريقة دفع',
      onAdd: () => _editPayment(context),
      itemCount: items.length,
      itemBuilder: (_, i) {
        final m = items[i];
        return Card(
          child: ListTile(
            onTap: () => _editPayment(context, existing: m),
            leading: const CircleAvatar(child: Icon(Icons.payments_rounded)),
            title: Text(m.name,
                style: const TextStyle(fontWeight: FontWeight.w700)),
            subtitle: Text(m.enabled ? 'مفعّل' : 'موقوف'),
            trailing: Switch(
              value: m.enabled,
              onChanged: (v) =>
                  store.savePaymentMethod(m.copyWith(enabled: v)),
            ),
          ),
        );
      },
    );
  }

  Widget _buildExpenseCategoriesTab(BuildContext context) {
    final items = store.expenseCategories;
    return _ListTabScaffold(
      addLabel: 'إضافة فئة مصروف',
      onAdd: () => _editExpenseCategory(context),
      itemCount: items.length,
      itemBuilder: (_, i) {
        final cat = items[i];
        return Card(
          child: ListTile(
            onTap: () => _editExpenseCategory(context, existing: cat),
            leading: CircleAvatar(
              backgroundColor: cat.color.withValues(alpha: 0.14),
              child: Icon(cat.icon, color: cat.color),
            ),
            title: Text(cat.name,
                style: const TextStyle(fontWeight: FontWeight.w700)),
            subtitle: Text(cat.enabled ? 'مفعّل' : 'موقوف'),
            trailing: Switch(
              value: cat.enabled,
              onChanged: (v) =>
                  store.saveExpenseCategory(cat.copyWith(enabled: v)),
            ),
          ),
        );
      },
    );
  }

  Future<void> _editFishCategory(BuildContext context,
      {FishCategory? existing}) async {
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    String iconKey = existing?.iconKey ?? 'fish';
    int colorValue = existing?.colorValue ?? _swatchColors.first;

    await showModalBottomSheet<void>(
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
                          existing == null ? 'إضافة نوع سمك' : 'تعديل نوع السمك',
                          style: const TextStyle(
                              fontWeight: FontWeight.w800, fontSize: 16),
                        ),
                      ),
                      if (existing != null)
                        IconButton(
                          onPressed: () async {
                            final ok = await confirmDelete(ctx,
                                title: 'حذف الفئة؟',
                                message: 'سيتم حذف "${existing.name}".');
                            if (ok) {
                              await store.deleteFishCategory(existing.id);
                              if (ctx.mounted) Navigator.pop(ctx);
                            }
                          },
                          icon: const Icon(Icons.delete_outline_rounded,
                              color: Color(0xFFDC2626)),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: nameCtrl,
                    decoration: const InputDecoration(labelText: 'اسم الفئة *'),
                  ),
                  const SizedBox(height: 12),
                  const Text('اللون',
                      style: TextStyle(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _swatchColors.map((cv) {
                      final selected = colorValue == cv;
                      return InkWell(
                        onTap: () => setState(() => colorValue = cv),
                        borderRadius: BorderRadius.circular(20),
                        child: Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            color: Color(cv),
                            shape: BoxShape.circle,
                            border: selected
                                ? Border.all(
                                    color: Theme.of(ctx).colorScheme.onSurface,
                                    width: 2.5)
                                : null,
                          ),
                          child: selected
                              ? const Icon(Icons.check_rounded,
                                  color: Colors.white, size: 18)
                              : null,
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 12),
                  const Text('الأيقونة',
                      style: TextStyle(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: appIconOptions.take(6).map((opt) {
                      return ChoiceChip(
                        avatar: Icon(opt.icon, size: 16),
                        label: Text(opt.label),
                        selected: iconKey == opt.key,
                        onSelected: (_) => setState(() => iconKey = opt.key),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 14),
                  ElevatedButton.icon(
                    onPressed: () async {
                      if (nameCtrl.text.trim().isEmpty) {
                        showSnack(ctx, 'أدخل اسم الفئة', isError: true);
                        return;
                      }
                      await store.saveFishCategory(FishCategory(
                        id: existing?.id ?? store.newId('cat'),
                        name: nameCtrl.text.trim(),
                        iconKey: iconKey,
                        colorValue: colorValue,
                        enabled: existing?.enabled ?? true,
                      ));
                      if (ctx.mounted) Navigator.pop(ctx);
                    },
                    icon: const Icon(Icons.save_rounded),
                    label: const Text('حفظ'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    nameCtrl.dispose();
  }

  Future<void> _editUnit(BuildContext context, {UnitOption? existing}) async {
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(
              16, 4, 16, 16 + MediaQuery.of(ctx).viewInsets.bottom),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      existing == null ? 'إضافة وحدة بيع' : 'تعديل الوحدة',
                      style: const TextStyle(
                          fontWeight: FontWeight.w800, fontSize: 16),
                    ),
                  ),
                  if (existing != null)
                    IconButton(
                      onPressed: () async {
                        final ok = await confirmDelete(ctx,
                            title: 'حذف الوحدة؟',
                            message: 'سيتم حذف "${existing.name}".');
                        if (ok) {
                          await store.deleteUnitOption(existing.id);
                          if (ctx.mounted) Navigator.pop(ctx);
                        }
                      },
                      icon: const Icon(Icons.delete_outline_rounded,
                          color: Color(0xFFDC2626)),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(
                    labelText: 'اسم الوحدة *', hintText: 'مثال: كجم، حبة...'),
              ),
              const SizedBox(height: 14),
              ElevatedButton.icon(
                onPressed: () async {
                  if (nameCtrl.text.trim().isEmpty) return;
                  await store.saveUnitOption(UnitOption(
                    id: existing?.id ?? store.newId('unit'),
                    name: nameCtrl.text.trim(),
                    enabled: existing?.enabled ?? true,
                  ));
                  if (ctx.mounted) Navigator.pop(ctx);
                },
                icon: const Icon(Icons.save_rounded),
                label: const Text('حفظ'),
              ),
            ],
          ),
        ),
      ),
    );
    nameCtrl.dispose();
  }

  Future<void> _editPrep(BuildContext context, {PrepOption? existing}) async {
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final feeCtrl = TextEditingController(
      text: existing != null ? formatQty(existing.fee) : '0',
    );
    final c = store.settings.currencySymbol;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(
              16, 4, 16, 16 + MediaQuery.of(ctx).viewInsets.bottom),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      existing == null
                          ? 'إضافة طريقة تجهيز'
                          : 'تعديل طريقة التجهيز',
                      style: const TextStyle(
                          fontWeight: FontWeight.w800, fontSize: 16),
                    ),
                  ),
                  if (existing != null)
                    IconButton(
                      onPressed: () async {
                        final ok = await confirmDelete(ctx,
                            title: 'حذف طريقة التجهيز؟',
                            message: 'سيتم حذف "${existing.name}".');
                        if (ok) {
                          await store.deletePrepOption(existing.id);
                          if (ctx.mounted) Navigator.pop(ctx);
                        }
                      },
                      icon: const Icon(Icons.delete_outline_rounded,
                          color: Color(0xFFDC2626)),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(
                    labelText: 'الاسم *', hintText: 'مثال: تنظيف + شوي'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: feeCtrl,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration:
                    InputDecoration(labelText: 'رسوم التجهيز للوحدة ($c)'),
              ),
              const SizedBox(height: 14),
              ElevatedButton.icon(
                onPressed: () async {
                  if (nameCtrl.text.trim().isEmpty) return;
                  final fee = parseArabicNumber(feeCtrl.text);
                  await store.savePrepOption(PrepOption(
                    id: existing?.id ?? store.newId('prep'),
                    name: nameCtrl.text.trim(),
                    fee: fee < 0 ? 0 : fee,
                    enabled: existing?.enabled ?? true,
                  ));
                  if (ctx.mounted) Navigator.pop(ctx);
                },
                icon: const Icon(Icons.save_rounded),
                label: const Text('حفظ'),
              ),
            ],
          ),
        ),
      ),
    );
    nameCtrl.dispose();
    feeCtrl.dispose();
  }

  Future<void> _editPayment(BuildContext context,
      {PaymentMethodOption? existing}) async {
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(
              16, 4, 16, 16 + MediaQuery.of(ctx).viewInsets.bottom),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      existing == null
                          ? 'إضافة طريقة دفع'
                          : 'تعديل طريقة الدفع',
                      style: const TextStyle(
                          fontWeight: FontWeight.w800, fontSize: 16),
                    ),
                  ),
                  if (existing != null)
                    IconButton(
                      onPressed: () async {
                        final ok = await confirmDelete(ctx,
                            title: 'حذف طريقة الدفع؟',
                            message: 'سيتم حذف "${existing.name}".');
                        if (ok) {
                          await store.deletePaymentMethod(existing.id);
                          if (ctx.mounted) Navigator.pop(ctx);
                        }
                      },
                      icon: const Icon(Icons.delete_outline_rounded,
                          color: Color(0xFFDC2626)),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(
                    labelText: 'طريقة الدفع *',
                    hintText: 'مثال: نقدي، مدى، تحويل بنكي'),
              ),
              const SizedBox(height: 14),
              ElevatedButton.icon(
                onPressed: () async {
                  if (nameCtrl.text.trim().isEmpty) return;
                  await store.savePaymentMethod(PaymentMethodOption(
                    id: existing?.id ?? store.newId('pay'),
                    name: nameCtrl.text.trim(),
                    enabled: existing?.enabled ?? true,
                  ));
                  if (ctx.mounted) Navigator.pop(ctx);
                },
                icon: const Icon(Icons.save_rounded),
                label: const Text('حفظ'),
              ),
            ],
          ),
        ),
      ),
    );
    nameCtrl.dispose();
  }

  Future<void> _editExpenseCategory(BuildContext context,
      {ExpenseCategory? existing}) async {
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    String iconKey = existing?.iconKey ?? 'receipt';
    int colorValue = existing?.colorValue ?? 0xFFDC2626;
    await showModalBottomSheet<void>(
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
                          existing == null
                              ? 'إضافة فئة مصروف'
                              : 'تعديل فئة المصروف',
                          style: const TextStyle(
                              fontWeight: FontWeight.w800, fontSize: 16),
                        ),
                      ),
                      if (existing != null)
                        IconButton(
                          onPressed: () async {
                            final ok = await confirmDelete(ctx,
                                title: 'حذف فئة المصروف؟',
                                message: 'سيتم حذف "${existing.name}".');
                            if (ok) {
                              await store.deleteExpenseCategory(existing.id);
                              if (ctx.mounted) Navigator.pop(ctx);
                            }
                          },
                          icon: const Icon(Icons.delete_outline_rounded,
                              color: Color(0xFFDC2626)),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: nameCtrl,
                    decoration:
                        const InputDecoration(labelText: 'اسم الفئة *'),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: appIconOptions.skip(5).map((opt) {
                      return ChoiceChip(
                        avatar: Icon(opt.icon, size: 16),
                        label: Text(opt.label),
                        selected: iconKey == opt.key,
                        onSelected: (_) => setState(() => iconKey = opt.key),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _swatchColors.map((cv) {
                      final selected = colorValue == cv;
                      return InkWell(
                        onTap: () => setState(() => colorValue = cv),
                        borderRadius: BorderRadius.circular(20),
                        child: Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: Color(cv),
                            shape: BoxShape.circle,
                            border: selected
                                ? Border.all(
                                    color: Theme.of(ctx).colorScheme.onSurface,
                                    width: 2.5)
                                : null,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 14),
                  ElevatedButton.icon(
                    onPressed: () async {
                      if (nameCtrl.text.trim().isEmpty) return;
                      await store.saveExpenseCategory(ExpenseCategory(
                        id: existing?.id ?? store.newId('expcat'),
                        name: nameCtrl.text.trim(),
                        iconKey: iconKey,
                        colorValue: colorValue,
                        enabled: existing?.enabled ?? true,
                      ));
                      if (ctx.mounted) Navigator.pop(ctx);
                    },
                    icon: const Icon(Icons.save_rounded),
                    label: const Text('حفظ'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    nameCtrl.dispose();
  }
}

class _ListTabScaffold extends StatelessWidget {
  final String addLabel;
  final VoidCallback onAdd;
  final int itemCount;
  final Widget Function(BuildContext, int) itemBuilder;

  const _ListTabScaffold({
    required this.addLabel,
    required this.onAdd,
    required this.itemCount,
    required this.itemBuilder,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
          child: SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: onAdd,
              icon: const Icon(Icons.add_rounded),
              label: Text(addLabel),
            ),
          ),
        ),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 32),
            itemCount: itemCount,
            separatorBuilder: (_, _) => const SizedBox(height: 8),
            itemBuilder: itemBuilder,
          ),
        ),
      ],
    );
  }
}
