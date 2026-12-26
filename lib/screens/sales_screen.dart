import 'package:material_ui/material_ui.dart';

import '../models/shop_models.dart';
import '../services/format_helpers.dart';
import '../state/shop_store.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';

class SalesScreen extends StatefulWidget {
  final ShopStore store;
  final bool openComposerOnStart;

  const SalesScreen({
    super.key,
    required this.store,
    this.openComposerOnStart = false,
  });

  @override
  State<SalesScreen> createState() => _SalesScreenState();
}

class _SalesScreenState extends State<SalesScreen> {
  bool _onlyToday = false;

  @override
  void initState() {
    super.initState();
    if (widget.openComposerOnStart) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) openNewSaleSheet(context, widget.store);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final store = widget.store;
    final c = store.settings.currencySymbol;
    final today = startOfDay(DateTime.now());
    final list = _onlyToday
        ? store.sales.where((s) => !s.createdAt.isBefore(today)).toList()
        : store.sales;
    final sumTotal = list.fold<double>(0, (s, e) => s + e.total);

    return Scaffold(
      appBar: AppBar(
        title: const Text('المبيعات والفواتير'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: AppTheme.ledgerCardDecoration(
                context,
                value: sumTotal,
                radius: 16,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _onlyToday ? 'مبيعات اليوم' : 'إجمالي الفواتير المعروضة',
                          style: const TextStyle(fontSize: 12.5),
                        ),
                        Text(
                          formatMoney(sumTotal, c),
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: AppTheme.ledgerTextColor(context,
                                value: sumTotal),
                          ),
                        ),
                      ],
                    ),
                  ),
                  StatusBadge(
                    label: '${list.length} فاتورة',
                    color: AppTheme.oceanTeal,
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Row(
              children: [
                ChoiceChip(
                  label: const Text('الكل'),
                  selected: !_onlyToday,
                  onSelected: (_) => setState(() => _onlyToday = false),
                ),
                const SizedBox(width: 8),
                ChoiceChip(
                  label: const Text('اليوم فقط'),
                  selected: _onlyToday,
                  onSelected: (_) => setState(() => _onlyToday = true),
                ),
              ],
            ),
          ),
          Expanded(
            child: list.isEmpty
                ? EmptyStateCard(
                    icon: Icons.point_of_sale_rounded,
                    title: 'لا توجد فواتير بيع',
                    subtitle: 'سجّل أول عملية بيع لعرض الفواتير والأرباح',
                    action: ElevatedButton.icon(
                      onPressed: () => openNewSaleSheet(context, store),
                      icon: const Icon(Icons.add_shopping_cart_rounded),
                      label: const Text('تسجيل بيع جديد'),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                    itemCount: list.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (ctx, i) {
                      final s = list[i];
                      final itemsSummary = s.items
                          .map((it) => '${it.name} (${formatQty(it.qty)})')
                          .join(' • ');
                      return Card(
                        child: ListTile(
                          onTap: () => showReceiptSheet(
                            ctx,
                            title: 'فاتورة #${s.invoiceNumber}',
                            text: store.buildSaleReceipt(s),
                            shareSubject:
                                'فاتورة ${store.settings.shopName} #${s.invoiceNumber}',
                          ),
                          leading: CircleAvatar(
                            backgroundColor:
                                AppTheme.profitGreen.withValues(alpha: 0.14),
                            child: const Icon(
                              Icons.receipt_long_rounded,
                              color: AppTheme.profitGreen,
                            ),
                          ),
                          title: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  'فاتورة #${s.invoiceNumber}${s.customerName.isNotEmpty ? " • ${s.customerName}" : ""}',
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w800),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              Text(
                                formatMoney(s.total, c),
                                style: TextStyle(
                                  fontWeight: FontWeight.w800,
                                  color: AppTheme.ledgerTextColor(ctx,
                                      value: s.total),
                                ),
                              ),
                            ],
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: 2),
                              Text(
                                itemsSummary,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontSize: 12.5),
                              ),
                              const SizedBox(height: 5),
                              Wrap(
                                spacing: 6,
                                runSpacing: 4,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  StatusBadge(
                                    label: s.paymentMethodLabel,
                                    color: AppTheme.oceanTeal,
                                  ),
                                  if (s.discount > 0)
                                    StatusBadge(
                                      label: 'خصم ${formatMoney(s.discount, c)}',
                                      color: AppTheme.warningAmber,
                                    ),
                                  Text(
                                    formatDateTime(s.createdAt),
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      color: Theme.of(ctx)
                                          .colorScheme
                                          .onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          trailing: IconButton(
                            tooltip: 'حذف الفاتورة',
                            icon: const Icon(Icons.delete_outline_rounded,
                                color: AppTheme.expenseRed),
                            onPressed: () async {
                              final ok = await confirmDelete(
                                ctx,
                                title: 'حذف الفاتورة؟',
                                message:
                                    'سيتم حذف فاتورة #${s.invoiceNumber} نهائياً.',
                              );
                              if (ok) await store.deleteSale(s.id);
                            },
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'fab_sales',
        onPressed: () => openNewSaleSheet(context, store),
        icon: const Icon(Icons.add_shopping_cart_rounded),
        label: const Text('بيع جديد'),
      ),
    );
  }
}

Future<void> openNewSaleSheet(BuildContext context, ShopStore store) async {
  final created = await showModalBottomSheet<SaleRecord>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _SaleComposerSheet(store: store),
  );
  if (created != null && context.mounted) {
    showSnack(context, 'تم تسجيل الفاتورة #${created.invoiceNumber}');
    await showReceiptSheet(
      context,
      title: 'فاتورة بيع #${created.invoiceNumber}',
      text: store.buildSaleReceipt(created),
    );
  }
}

class _SaleComposerSheet extends StatefulWidget {
  final ShopStore store;
  const _SaleComposerSheet({required this.store});

  @override
  State<_SaleComposerSheet> createState() => _SaleComposerSheetState();
}

class _SaleComposerSheetState extends State<_SaleComposerSheet> {
  final List<SaleItem> _cart = [];
  final _customerCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _discountCtrl = TextEditingController(text: '0');
  final _notesCtrl = TextEditingController();
  late String _paymentId;

  @override
  void initState() {
    super.initState();
    final pays = widget.store.enabledPaymentMethods;
    _paymentId = pays.isNotEmpty ? pays.first.id : 'cash';
  }

  @override
  void dispose() {
    _customerCtrl.dispose();
    _phoneCtrl.dispose();
    _discountCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  double get _fishSubtotal => _cart.fold(0.0, (s, e) => s + e.lineFishTotal);
  double get _prepSubtotal => _cart.fold(0.0, (s, e) => s + e.linePrepTotal);
  double get _discount => parseArabicNumber(_discountCtrl.text).clamp(0, 999999);
  double get _grandTotal =>
      (_fishSubtotal + _prepSubtotal - _discount).clamp(0, 999999);

  Future<void> _addItemDialog() async {
    final item = await showFishLinePickerDialog(context, widget.store);
    if (item != null) {
      setState(() => _cart.add(item));
    }
  }

  @override
  Widget build(BuildContext context) {
    final store = widget.store;
    final c = store.settings.currencySymbol;
    final pays = store.enabledPaymentMethods.isNotEmpty
        ? store.enabledPaymentMethods
        : store.paymentMethods;

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
            16, 4, 16, 16 + MediaQuery.of(context).viewInsets.bottom),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'تسجيل فاتورة بيع جديدة',
                      style: Theme.of(context)
                          .textTheme
                          .titleMedium
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                  ),
                  OutlinedButton.icon(
                    onPressed: _addItemDialog,
                    icon: const Icon(Icons.add_rounded),
                    label: const Text('إضافة صنف'),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              if (_cart.isEmpty)
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Theme.of(context).scaffoldBackgroundColor,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: Theme.of(context).dividerTheme.color ??
                          const Color(0xFFDCE6EE),
                    ),
                  ),
                  child: Column(
                    children: [
                      const Text('لم يتم إضافة أصناف بعد',
                          style: TextStyle(fontWeight: FontWeight.w700)),
                      const SizedBox(height: 8),
                      ElevatedButton.icon(
                        onPressed: _addItemDialog,
                        icon: const Icon(Icons.set_meal_rounded),
                        label: const Text('اختر صنف سمك'),
                      ),
                    ],
                  ),
                )
              else
                Column(
                  children: _cart.asMap().entries.map((entry) {
                    final idx = entry.key;
                    final it = entry.value;
                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        dense: true,
                        title: Text(it.name,
                            style:
                                const TextStyle(fontWeight: FontWeight.w700)),
                        subtitle: Text(
                          '${formatQty(it.qty)} ${it.unitLabel} × ${formatQty(it.unitPrice)}'
                          '${it.prepLabel != "بدون تجهيز" ? " • ${it.prepLabel}" : ""}',
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              formatMoney(it.lineTotal, c),
                              style:
                                  const TextStyle(fontWeight: FontWeight.w800),
                            ),
                            IconButton(
                              icon: const Icon(Icons.close_rounded,
                                  color: AppTheme.expenseRed, size: 20),
                              onPressed: () =>
                                  setState(() => _cart.removeAt(idx)),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue: _paymentId,
                      decoration:
                          const InputDecoration(labelText: 'طريقة الدفع'),
                      items: pays
                          .map((p) => DropdownMenuItem(
                                value: p.id,
                                child: Text(p.name),
                              ))
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setState(() => _paymentId = v);
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: _discountCtrl,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      onChanged: (_) => setState(() {}),
                      decoration: InputDecoration(labelText: 'خصم ($c)'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _customerCtrl,
                      decoration: const InputDecoration(
                          labelText: 'اسم العميل (اختياري)'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: _phoneCtrl,
                      keyboardType: TextInputType.phone,
                      decoration:
                          const InputDecoration(labelText: 'الجوال (اختياري)'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _notesCtrl,
                decoration:
                    const InputDecoration(labelText: 'ملاحظات (اختياري)'),
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: AppTheme.ledgerCardDecoration(
                  context,
                  value: _grandTotal,
                  radius: 14,
                ),
                child: Column(
                  children: [
                    if (_prepSubtotal > 0) ...[
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('الأسماك'),
                          Text(formatMoney(_fishSubtotal, c)),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('التجهيز'),
                          Text(formatMoney(_prepSubtotal, c)),
                        ],
                      ),
                      const Divider(height: 14),
                    ],
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('الإجمالي النهائي',
                            style: TextStyle(
                                fontWeight: FontWeight.w800, fontSize: 16)),
                        Text(
                          formatMoney(_grandTotal, c),
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 20,
                            color: AppTheme.ledgerTextColor(context,
                                value: _grandTotal),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              ElevatedButton.icon(
                onPressed: _cart.isEmpty
                    ? null
                    : () async {
                        final pay = store.paymentMethodById(_paymentId);
                        final sale = await store.addSale(
                          items: _cart,
                          discount: _discount,
                          paymentMethodId: _paymentId,
                          paymentMethodLabel: pay?.name ?? 'نقدي',
                          customerName: _customerCtrl.text,
                          customerPhone: _phoneCtrl.text,
                          notes: _notesCtrl.text,
                        );
                        if (context.mounted) Navigator.pop(context, sale);
                      },
                icon: const Icon(Icons.check_circle_rounded),
                label: const Text('حفظ وإصدار الفاتورة'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Shared picker dialog to pick a fish item, quantity, price override, and prep option.
Future<SaleItem?> showFishLinePickerDialog(
  BuildContext context,
  ShopStore store, {
  bool customerMode = false,
  FishItem? preselectedFish,
}) async {
  final pool = customerMode
      ? store.customerVisibleCatalog
      : store.fishCatalog.where((f) => f.available).toList();
  if (pool.isEmpty) {
    showSnack(context, 'لا توجد أصناف متوفرة حالياً', isError: true);
    return null;
  }

  return showDialog<SaleItem>(
    context: context,
    builder: (_) => _FishLinePickerDialog(
      store: store,
      pool: pool,
      customerMode: customerMode,
      preselectedFish: preselectedFish,
    ),
  );
}

class _FishLinePickerDialog extends StatefulWidget {
  final ShopStore store;
  final List<FishItem> pool;
  final bool customerMode;
  final FishItem? preselectedFish;

  const _FishLinePickerDialog({
    required this.store,
    required this.pool,
    required this.customerMode,
    this.preselectedFish,
  });

  @override
  State<_FishLinePickerDialog> createState() => _FishLinePickerDialogState();
}

class _FishLinePickerDialogState extends State<_FishLinePickerDialog> {
  late FishItem _selected;
  late TextEditingController _qtyCtrl;
  late TextEditingController _priceCtrl;
  late String _prepId;

  @override
  void initState() {
    super.initState();
    _selected = widget.preselectedFish ?? widget.pool.first;
    _qtyCtrl = TextEditingController(text: '1');
    _priceCtrl = TextEditingController(text: formatQty(_selected.price));
    final preps = widget.store.enabledPrepOptions;
    _prepId = preps.isNotEmpty ? preps.first.id : 'none';
  }

  @override
  void dispose() {
    _qtyCtrl.dispose();
    _priceCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.store.settings.currencySymbol;
    final preps = widget.store.enabledPrepOptions.isNotEmpty
        ? widget.store.enabledPrepOptions
        : widget.store.prepOptions;
    final qty = parseArabicNumber(_qtyCtrl.text);
    final unitPrice = widget.customerMode
        ? _selected.price
        : parseArabicNumber(_priceCtrl.text);
    final prep = widget.store.prepById(_prepId);
    final prepFee = prep?.fee ?? 0;
    final lineTotal = (qty * unitPrice) + (qty * prepFee);

    return AlertDialog(
      title: const Text('إضافة صنف',
          style: TextStyle(fontWeight: FontWeight.w800)),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DropdownButtonFormField<String>(
              initialValue: _selected.id,
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'الصنف'),
              items: widget.pool
                  .map((f) => DropdownMenuItem(
                        value: f.id,
                        child: Text(
                          '${f.name} (${formatMoney(f.price, c)}/${f.unitLabel})',
                          overflow: TextOverflow.ellipsis,
                        ),
                      ))
                  .toList(),
              onChanged: (v) {
                final found = widget.pool.where((f) => f.id == v).firstOrNull;
                if (found != null) {
                  setState(() {
                    _selected = found;
                    _priceCtrl.text = formatQty(found.price);
                  });
                }
              },
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _qtyCtrl,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                        labelText: 'الكمية (${_selected.unitLabel})'),
                  ),
                ),
                if (!widget.customerMode) ...[
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: _priceCtrl,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      onChanged: (_) => setState(() {}),
                      decoration: InputDecoration(labelText: 'السعر ($c)'),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 10),
            if (preps.isNotEmpty)
              DropdownButtonFormField<String>(
                initialValue: _prepId,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'طريقة التجهيز'),
                items: preps
                    .map((p) => DropdownMenuItem(
                          value: p.id,
                          child: Text(
                            p.fee > 0
                                ? '${p.name} (+${formatMoney(p.fee, c)}/${_selected.unitLabel})'
                                : p.name,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ))
                    .toList(),
                onChanged: (v) {
                  if (v != null) setState(() => _prepId = v);
                },
              ),
            const SizedBox(height: 12),
            Text(
              'إجمالي البند: ${formatMoney(lineTotal, c)}',
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('إلغاء'),
        ),
        ElevatedButton(
          onPressed: qty <= 0 || unitPrice <= 0
              ? null
              : () {
                  Navigator.pop(
                    context,
                    SaleItem(
                      fishId: _selected.id,
                      name: _selected.name,
                      unitLabel: _selected.unitLabel,
                      qty: qty,
                      unitPrice: unitPrice,
                      prepId: _prepId,
                      prepLabel: prep?.name ?? 'بدون تجهيز',
                      prepFee: prepFee,
                    ),
                  );
                },
          child: const Text('إضافة'),
        ),
      ],
    );
  }
}
