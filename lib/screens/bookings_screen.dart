import 'package:material_ui/material_ui.dart';

import '../models/shop_models.dart';
import '../services/format_helpers.dart';
import '../state/shop_store.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';
import 'booking_chat_screen.dart';
import 'sales_screen.dart';

class BookingsScreen extends StatefulWidget {
  final ShopStore store;
  const BookingsScreen({super.key, required this.store});

  @override
  State<BookingsScreen> createState() => _BookingsScreenState();
}

class _BookingsScreenState extends State<BookingsScreen> {
  BookingStatus? _statusFilter;

  @override
  Widget build(BuildContext context) {
    final store = widget.store;
    final c = store.settings.currencySymbol;
    final filtered = _statusFilter == null
        ? store.bookings
        : store.bookings.where((b) => b.status == _statusFilter).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('الحجوزات والطلبات'),
      ),
      body: Column(
        children: [
          SizedBox(
            height: 50,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
              children: [
                FilterChip(
                  label: Text('الكل (${store.bookings.length})'),
                  selected: _statusFilter == null,
                  onSelected: (_) => setState(() => _statusFilter = null),
                ),
                const SizedBox(width: 8),
                ...BookingStatus.values.map((s) {
                  final count =
                      store.bookings.where((b) => b.status == s).length;
                  return Padding(
                    padding: const EdgeInsets.only(left: 8),
                    child: FilterChip(
                      label: Text('${s.label} ($count)'),
                      selected: _statusFilter == s,
                      onSelected: (_) => setState(() => _statusFilter = s),
                    ),
                  );
                }),
              ],
            ),
          ),
          Expanded(
            child: filtered.isEmpty
                ? EmptyStateCard(
                    icon: Icons.event_available_rounded,
                    title: 'لا توجد حجوزات مطابقة',
                    subtitle: 'سجّل حجزاً جديداً للعميل أو استلم طلبات من واجهة العملاء',
                    action: ElevatedButton.icon(
                      onPressed: () => openNewBookingSheet(context, store),
                      icon: const Icon(Icons.add_rounded),
                      label: const Text('حجز جديد'),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                    itemCount: filtered.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (ctx, i) {
                      final b = filtered[i];
                      final summary = b.items
                          .map((it) => '${it.name} (${formatQty(it.qty)})')
                          .join(' • ');
                      return Card(
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      '#${b.bookingNumber} • ${b.customerName}',
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w800,
                                          fontSize: 15.5),
                                    ),
                                  ),
                                  Text(
                                    formatMoney(b.total, c),
                                    style: TextStyle(
                                      fontWeight: FontWeight.w800,
                                      fontSize: 15.5,
                                      color:
                                          Theme.of(ctx).colorScheme.primary,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                summary,
                                style: const TextStyle(fontSize: 13),
                              ),
                              if (b.pickupTime.isNotEmpty ||
                                  b.customerPhone.isNotEmpty) ...[
                                const SizedBox(height: 4),
                                Text(
                                  [
                                    if (b.pickupTime.isNotEmpty)
                                      'الاستلام: ${b.pickupTime}',
                                    if (b.customerPhone.isNotEmpty)
                                      'جوال: ${b.customerPhone}',
                                  ].join('  •  '),
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Theme.of(ctx)
                                        .colorScheme
                                        .onSurfaceVariant,
                                  ),
                                ),
                              ],
                              if (b.notes.isNotEmpty) ...[
                                const SizedBox(height: 4),
                                Text(
                                  'ملاحظة: ${b.notes}',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Theme.of(ctx)
                                        .colorScheme
                                        .onSurfaceVariant,
                                  ),
                                ),
                              ],
                              const SizedBox(height: 8),
                              Wrap(
                                spacing: 6,
                                runSpacing: 6,
                                children: [
                                  StatusBadge(
                                    label: b.status.label,
                                    color: b.status.color,
                                  ),
                                  StatusBadge(
                                    label: b.source == 'customer'
                                        ? 'من العميل'
                                        : 'من المحل',
                                    color: b.source == 'customer'
                                        ? const Color(0xFF0E6BA8)
                                        : const Color(0xFF475569),
                                  ),
                                  if (b.deposit > 0)
                                    StatusBadge(
                                      label: 'عربون ${formatMoney(b.deposit, c)}',
                                      color: AppTheme.profitGreen,
                                    ),
                                  if (b.paymentMethod == 'vodafone_cash')
                                    StatusBadge(
                                      label: b.paymentStatus == 'paid'
                                          ? 'فودافون كاش • مؤكد'
                                          : 'فودافون كاش • بانتظار التحقق',
                                      color: b.paymentStatus == 'paid'
                                          ? AppTheme.profitGreen
                                          : AppTheme.warningAmber,
                                      icon: Icons.account_balance_wallet_rounded,
                                    ),
                                ],
                              ),
                              const Divider(height: 20),
                              Row(
                                children: [
                                  IconButton(
                                    tooltip: 'محادثة العميل',
                                    icon: Badge(
                                      isLabelVisible: b.messages.isNotEmpty &&
                                          b.messages.last.sender == 'customer',
                                      child: const Icon(
                                        Icons.chat_bubble_outline_rounded,
                                      ),
                                    ),
                                    onPressed: () => Navigator.push(
                                      ctx,
                                      MaterialPageRoute(
                                        builder: (_) => BookingChatScreen(
                                          store: store,
                                          booking: b,
                                          sender: 'shop',
                                        ),
                                      ),
                                    ),
                                  ),
                                  if (b.paymentMethod == 'vodafone_cash' &&
                                      b.paymentStatus != 'paid')
                                    IconButton(
                                      tooltip: 'تأكيد التحويل',
                                      icon: const Icon(
                                        Icons.verified_rounded,
                                        color: AppTheme.profitGreen,
                                      ),
                                      onPressed: () =>
                                          store.updateBookingPayment(
                                        b.id,
                                        paymentStatus: 'paid',
                                      ),
                                    ),
                                  IconButton(
                                    tooltip: 'مشاركة تفاصيل الحجز',
                                    icon: const Icon(Icons.share_rounded),
                                    onPressed: () => showReceiptSheet(
                                      ctx,
                                      title: 'تفاصيل الحجز #${b.bookingNumber}',
                                      text: store.buildBookingReceipt(b),
                                    ),
                                  ),
                                  PopupMenuButton<BookingStatus>(
                                    tooltip: 'تغيير الحالة',
                                    onSelected: (status) =>
                                        store.updateBookingStatus(b.id, status),
                                    itemBuilder: (_) => BookingStatus.values
                                        .map((s) => PopupMenuItem(
                                              value: s,
                                              child: Text(s.label),
                                            ))
                                        .toList(),
                                    child: const Padding(
                                      padding: EdgeInsets.symmetric(
                                          horizontal: 8, vertical: 6),
                                      child: Row(
                                        children: [
                                          Icon(Icons.swap_horiz_rounded,
                                              size: 18),
                                          SizedBox(width: 4),
                                          Text('الحالة',
                                              style: TextStyle(
                                                  fontWeight: FontWeight.w700)),
                                        ],
                                      ),
                                    ),
                                  ),
                                  const Spacer(),
                                  if (b.convertedSaleId == null &&
                                      b.status != BookingStatus.cancelled)
                                    ElevatedButton.icon(
                                      style: ElevatedButton.styleFrom(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 12, vertical: 8),
                                      ),
                                      onPressed: () =>
                                          _convertBooking(ctx, store, b),
                                      icon: const Icon(
                                          Icons.point_of_sale_rounded,
                                          size: 18),
                                      label: const Text('تحويل لبيع'),
                                    )
                                  else if (b.convertedSaleId != null)
                                    const StatusBadge(
                                      label: 'تم التحويل لفاتورة',
                                      color: AppTheme.profitGreen,
                                      icon: Icons.check_rounded,
                                    ),
                                  IconButton(
                                    tooltip: 'حذف الحجز',
                                    icon: const Icon(
                                        Icons.delete_outline_rounded,
                                        color: AppTheme.expenseRed),
                                    onPressed: () async {
                                      final ok = await confirmDelete(
                                        ctx,
                                        title: 'حذف الحجز؟',
                                        message:
                                            'سيتم حذف حجز "${b.customerName}" #${b.bookingNumber}.',
                                      );
                                      if (ok) await store.deleteBooking(b.id);
                                    },
                                  ),
                                ],
                              ),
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
        heroTag: 'fab_bookings',
        onPressed: () => openNewBookingSheet(context, store),
        icon: const Icon(Icons.add_rounded),
        label: const Text('حجز جديد'),
      ),
    );
  }

  Future<void> _convertBooking(
    BuildContext context,
    ShopStore store,
    BookingRecord b,
  ) async {
    final pays = store.enabledPaymentMethods.isNotEmpty
        ? store.enabledPaymentMethods
        : store.paymentMethods;
    String payId = pays.isNotEmpty ? pays.first.id : 'cash';

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: Text('تحويل حجز #${b.bookingNumber} إلى فاتورة بيع',
              style: const TextStyle(fontWeight: FontWeight.w800)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'الإجمالي: ${formatMoney(b.total, store.settings.currencySymbol)}',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: payId,
                decoration: const InputDecoration(labelText: 'طريقة الدفع'),
                items: pays
                    .map((p) => DropdownMenuItem(
                          value: p.id,
                          child: Text(p.name),
                        ))
                    .toList(),
                onChanged: (v) {
                  if (v != null) setState(() => payId = v);
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('إلغاء'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('تأكيد التحويل'),
            ),
          ],
        ),
      ),
    );
    if (confirmed != true) return;
    final pay = store.paymentMethodById(payId);
    final sale = await store.convertBookingToSale(
      b.id,
      paymentMethodId: payId,
      paymentMethodLabel: pay?.name ?? 'نقدي',
    );
    if (sale != null && context.mounted) {
      showSnack(context, 'تم تحويل الحجز إلى فاتورة #${sale.invoiceNumber}');
      await showReceiptSheet(
        context,
        title: 'فاتورة #${sale.invoiceNumber}',
        text: store.buildSaleReceipt(sale),
      );
    }
  }
}

Future<void> openNewBookingSheet(BuildContext context, ShopStore store) async {
  final booking = await showModalBottomSheet<BookingRecord>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _NewBookingSheet(store: store),
  );
  if (booking != null && context.mounted) {
    showSnack(context, 'تم حفظ الحجز #${booking.bookingNumber}');
  }
}

class _NewBookingSheet extends StatefulWidget {
  final ShopStore store;
  const _NewBookingSheet({required this.store});

  @override
  State<_NewBookingSheet> createState() => _NewBookingSheetState();
}

class _NewBookingSheetState extends State<_NewBookingSheet> {
  final List<SaleItem> _items = [];
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _pickupCtrl = TextEditingController();
  final _depositCtrl = TextEditingController(text: '0');
  final _notesCtrl = TextEditingController();

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _pickupCtrl.dispose();
    _depositCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  double get _total => _items.fold(0.0, (s, e) => s + e.lineTotal);

  @override
  Widget build(BuildContext context) {
    final store = widget.store;
    final c = store.settings.currencySymbol;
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
                      'تسجيل حجز جديد',
                      style: Theme.of(context)
                          .textTheme
                          .titleMedium
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                  ),
                  OutlinedButton.icon(
                    onPressed: () async {
                      final it = await showFishLinePickerDialog(context, store);
                      if (it != null) setState(() => _items.add(it));
                    },
                    icon: const Icon(Icons.add_rounded),
                    label: const Text('إضافة صنف'),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              if (_items.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: Text(
                    'أضف صنفاً واحداً على الأقل لإتمام الحجز',
                    textAlign: TextAlign.center,
                  ),
                )
              else
                ..._items.asMap().entries.map((e) => Card(
                      margin: const EdgeInsets.only(bottom: 6),
                      child: ListTile(
                        dense: true,
                        title: Text(e.value.name,
                            style:
                                const TextStyle(fontWeight: FontWeight.w700)),
                        subtitle: Text(
                            '${formatQty(e.value.qty)} ${e.value.unitLabel} • ${e.value.prepLabel}'),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(formatMoney(e.value.lineTotal, c),
                                style: const TextStyle(
                                    fontWeight: FontWeight.w800)),
                            IconButton(
                              icon: const Icon(Icons.close_rounded,
                                  color: AppTheme.expenseRed, size: 18),
                              onPressed: () =>
                                  setState(() => _items.removeAt(e.key)),
                            ),
                          ],
                        ),
                      ),
                    )),
              const SizedBox(height: 10),
              TextField(
                controller: _nameCtrl,
                decoration:
                    const InputDecoration(labelText: 'اسم العميل *'),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _phoneCtrl,
                      keyboardType: TextInputType.phone,
                      decoration:
                          const InputDecoration(labelText: 'رقم الجوال'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: _depositCtrl,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      decoration:
                          InputDecoration(labelText: 'العربون ($c)'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _pickupCtrl,
                decoration: const InputDecoration(
                    labelText: 'موعد الاستلام',
                    hintText: 'مثال: اليوم 8:00 م'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _notesCtrl,
                decoration:
                    const InputDecoration(labelText: 'ملاحظات (اختياري)'),
              ),
              const SizedBox(height: 12),
              Text(
                'إجمالي الحجز: ${formatMoney(_total, c)}',
                textAlign: TextAlign.center,
                style:
                    const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
              ),
              const SizedBox(height: 12),
              ElevatedButton.icon(
                onPressed: _items.isEmpty
                    ? null
                    : () async {
                        if (_nameCtrl.text.trim().isEmpty) {
                          showSnack(context, 'أدخل اسم العميل', isError: true);
                          return;
                        }
                        final b = await store.addBooking(
                          items: _items,
                          customerName: _nameCtrl.text,
                          customerPhone: _phoneCtrl.text,
                          pickupTime: _pickupCtrl.text,
                          deposit: parseArabicNumber(_depositCtrl.text),
                          notes: _notesCtrl.text,
                          source: 'shop',
                        );
                        if (context.mounted) Navigator.pop(context, b);
                      },
                icon: const Icon(Icons.save_rounded),
                label: const Text('حفظ الحجز'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
