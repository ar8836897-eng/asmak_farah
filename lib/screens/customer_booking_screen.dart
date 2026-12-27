import 'package:material_ui/material_ui.dart';

import '../models/shop_models.dart';
import '../services/format_helpers.dart';
import '../state/shop_store.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';
import 'booking_chat_screen.dart';
import 'owner_login_screen.dart';
import 'sales_screen.dart';

class CustomerBookingScreen extends StatefulWidget {
  final ShopStore store;
  const CustomerBookingScreen({super.key, required this.store});

  @override
  State<CustomerBookingScreen> createState() => _CustomerBookingScreenState();
}

class _CustomerBookingScreenState extends State<CustomerBookingScreen> {
  final List<SaleItem> _cart = [];
  String _query = '';
  String _catFilter = 'all';

  double get _cartTotal => _cart.fold(0.0, (s, e) => s + e.lineTotal);

  @override
  Widget build(BuildContext context) {
    final store = widget.store;
    final c = store.settings.currencySymbol;
    final visible = store.customerVisibleCatalog.where((f) {
      if (_catFilter != 'all' && f.categoryId != _catFilter) return false;
      if (_query.trim().isEmpty) return true;
      final q = _query.trim().toLowerCase();
      return f.name.toLowerCase().contains(q) ||
          f.description.toLowerCase().contains(q);
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text('واجهة حجز ${store.settings.shopName}'),
        actions: [
          IconButton(
            tooltip: 'دخول المالك',
            icon: const Icon(Icons.admin_panel_settings_outlined),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => OwnerLoginScreen(store: store),
              ),
            ),
          ),
          IconButton(
            tooltip: 'محادثات حجوزاتي',
            icon: const Icon(Icons.chat_bubble_outline_rounded),
            onPressed: () => _openBookingChats(context, store),
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            margin: const EdgeInsets.fromLTRB(16, 12, 16, 6),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              gradient: AppTheme.heroGradient(
                Color(store.settings.primaryColorValue),
              ),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              children: [
                const CircleAvatar(
                  backgroundColor: Colors.white24,
                  child: Icon(Icons.set_meal_rounded, color: Colors.white),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'صيد طازج يومياً حسب طلبك',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: 15,
                        ),
                      ),
                      Text(
                        store.settings.address.isNotEmpty
                            ? store.settings.address
                            : 'اختر الأصناف وطريقة التجهيز وأرسل حجزك فوراً',
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 4),
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'ابحث عن السمك المفضل لديك...',
                prefixIcon: Icon(Icons.search_rounded),
              ),
              onChanged: (v) => setState(() => _query = v),
            ),
          ),
          SizedBox(
            height: 46,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
              children: [
                FilterChip(
                  label: const Text('الكل'),
                  selected: _catFilter == 'all',
                  onSelected: (_) => setState(() => _catFilter = 'all'),
                ),
                const SizedBox(width: 8),
                ...store.enabledFishCategories.map((cat) => Padding(
                      padding: const EdgeInsets.only(left: 8),
                      child: FilterChip(
                        label: Text(cat.name),
                        selected: _catFilter == cat.id,
                        onSelected: (_) => setState(() => _catFilter = cat.id),
                      ),
                    )),
              ],
            ),
          ),
          Expanded(
            child: visible.isEmpty
                ? const EmptyStateCard(
                    icon: Icons.set_meal_rounded,
                    title: 'لا توجد أصناف معروضة حالياً',
                    subtitle: 'يمكن تفعيل عرض الأصناف من شاشة الأصناف والأسعار',
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                    itemCount: visible.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (ctx, i) {
                      final f = visible[i];
                      final cat = store.fishCategoryById(f.categoryId);
                      return Card(
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor:
                                (cat?.color ?? AppTheme.oceanTeal)
                                    .withValues(alpha: 0.14),
                            child: Icon(
                              cat?.icon ?? Icons.set_meal_rounded,
                              color: cat?.color ?? AppTheme.oceanTeal,
                            ),
                          ),
                          title: Row(
                            children: [
                              Expanded(
                                child: Text(f.name,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w800)),
                              ),
                              if (f.featured)
                                const StatusBadge(
                                  label: 'مميز',
                                  color: AppTheme.warningAmber,
                                  icon: Icons.star_rounded,
                                ),
                            ],
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (f.description.isNotEmpty)
                                Text(f.description,
                                    style: const TextStyle(fontSize: 12)),
                              const SizedBox(height: 2),
                              Text(
                                '${formatMoney(f.price, c)} / ${f.unitLabel}',
                                style: TextStyle(
                                  fontWeight: FontWeight.w800,
                                  color: Theme.of(ctx).colorScheme.primary,
                                ),
                              ),
                            ],
                          ),
                          trailing: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 8),
                            ),
                            onPressed: () async {
                              final item = await showFishLinePickerDialog(
                                ctx,
                                store,
                                customerMode: true,
                                preselectedFish: f,
                              );
                              if (item != null) {
                                setState(() => _cart.add(item));
                                if (ctx.mounted) {
                                  showSnack(ctx, 'تمت إضافة ${f.name} للسلة');
                                }
                              }
                            },
                            child: const Text('أضف'),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      bottomNavigationBar: _cart.isEmpty
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: ElevatedButton.icon(
                  onPressed: () => _openCartSubmit(context, store),
                  icon: const Icon(Icons.shopping_bag_rounded),
                  label: Text(
                    'إتمام الحجز (${_cart.length}) • ${formatMoney(_cartTotal, c)}',
                  ),
                ),
              ),
            ),
    );
  }

  Future<void> _openBookingChats(
    BuildContext context,
    ShopStore store,
  ) async {
    final bookings =
              store.bookings.where((b) => b.source == 'customer').toList();
    if (!context.mounted) return;
    await showModalBottomSheet<void>(
            context: context,
            isScrollControlled: true,
            showDragHandle: true,
            builder: (ctx) => SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'محادثات حجوزاتي',
                      style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
                    ),
                    const SizedBox(height: 10),
                    if (bookings.isEmpty)
                      const EmptyStateCard(
                        icon: Icons.chat_bubble_outline_rounded,
                        title: 'لا توجد محادثات بعد',
                        subtitle: 'أرسل حجزاً أولاً، ثم يمكنك التواصل حوله',
                      )
                    else
                      ...bookings.take(8).map(
                            (booking) => Card(
                              child: ListTile(
                                leading: const CircleAvatar(
                                  child: Icon(Icons.chat_rounded),
                                ),
                                title: Text(
                                  '#${booking.bookingNumber} • ${booking.customerName}',
                                ),
                                subtitle: Text(
                                  booking.messages.isEmpty
                                      ? 'ابدأ المحادثة'
                                      : booking.messages.last.text,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                trailing: const Icon(
                                  Icons.chevron_left_rounded,
                                ),
                                onTap: () {
                                  Navigator.pop(ctx);
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => BookingChatScreen(
                                        store: store,
                                        booking: booking,
                                        sender: 'customer',
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),
                  ],
                ),
              ),
            ),
    );
  }

  Future<void> _openCartSubmit(BuildContext context, ShopStore store) async {
    final nameCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    final pickupCtrl = TextEditingController();
    final notesCtrl = TextEditingController();
    final paymentPhoneCtrl = TextEditingController();
    final paymentReferenceCtrl = TextEditingController();
    String paymentMethod = 'cash';
    final c = store.settings.currencySymbol;

    final booking = await showModalBottomSheet<BookingRecord>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => SafeArea(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
                16, 4, 16, 16 + MediaQuery.of(ctx).viewInsets.bottom),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'مراجعة وتأكيد طلب الحجز',
                    style:
                        TextStyle(fontWeight: FontWeight.w800, fontSize: 16.5),
                  ),
                  const SizedBox(height: 10),
                  ..._cart.asMap().entries.map((e) => Card(
                        margin: const EdgeInsets.only(bottom: 6),
                        child: ListTile(
                          dense: true,
                          title: Text(e.value.name,
                              style:
                                  const TextStyle(fontWeight: FontWeight.w700)),
                          subtitle: Text(
                            '${formatQty(e.value.qty)} ${e.value.unitLabel} • ${e.value.prepLabel}',
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(formatMoney(e.value.lineTotal, c),
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w800)),
                              IconButton(
                                icon: const Icon(Icons.delete_outline_rounded,
                                    color: AppTheme.expenseRed, size: 18),
                                onPressed: () {
                                  setState(() => _cart.removeAt(e.key));
                                  setSheetState(() {});
                                  if (_cart.isEmpty && ctx.mounted) {
                                    Navigator.pop(ctx);
                                  }
                                },
                              ),
                            ],
                          ),
                        ),
                      )),
                  const SizedBox(height: 10),
                  TextField(
                    controller: nameCtrl,
                    decoration:
                        const InputDecoration(labelText: 'الاسم الكامل *'),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: phoneCtrl,
                    keyboardType: TextInputType.phone,
                    decoration:
                        const InputDecoration(labelText: 'رقم الجوال *'),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: pickupCtrl,
                    decoration: const InputDecoration(
                        labelText: 'الوقت المفضل للاستلام',
                        hintText: 'مثال: اليوم الساعة 7:30 م'),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: notesCtrl,
                    decoration: const InputDecoration(
                        labelText: 'ملاحظات إضافية (تتبيلة، تقطيع...)'),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'طريقة الدفع',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                  RadioGroup<String>(
                    groupValue: paymentMethod,
                    onChanged: (value) {
                      setSheetState(
                        () => paymentMethod = value ?? 'cash',
                      );
                    },
                    child: Column(
                      children: [
                        RadioListTile<String>(
                          contentPadding: EdgeInsets.zero,
                          value: 'cash',
                          title: const Text('الدفع عند الاستلام'),
                        ),
                        RadioListTile<String>(
                          contentPadding: EdgeInsets.zero,
                          value: 'vodafone_cash',
                          title: const Text('تحويل فودافون كاش'),
                        ),
                      ],
                    ),
                  ),
                  if (paymentMethod == 'vodafone_cash') ...[
                    Card(
                      child: ListTile(
                        leading: const Icon(Icons.account_balance_wallet_rounded),
                        title: const Text('رقم محفظة فودافون كاش'),
                        subtitle: Text(
                          store.settings.vodafoneCashNumber.isNotEmpty
                              ? store.settings.vodafoneCashNumber
                              : 'لم يتم ضبط رقم المحفظة',
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: paymentPhoneCtrl,
                      keyboardType: TextInputType.phone,
                      decoration: const InputDecoration(
                        labelText: 'رقم المحفظة التي حوّلت منها *',
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: paymentReferenceCtrl,
                      decoration: const InputDecoration(
                        labelText: 'رقم عملية التحويل *',
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  Text(
                    'الإجمالي التقديري: ${formatMoney(_cartTotal, c)}',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        fontWeight: FontWeight.w800, fontSize: 16),
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton.icon(
                    onPressed: () async {
                      if (nameCtrl.text.trim().isEmpty ||
                          phoneCtrl.text.trim().isEmpty) {
                        showSnack(ctx, 'أدخل الاسم ورقم الجوال',
                            isError: true);
                        return;
                      }
                      if (paymentMethod == 'vodafone_cash' &&
                          (paymentPhoneCtrl.text.trim().isEmpty ||
                              paymentReferenceCtrl.text.trim().isEmpty ||
                              store.settings.vodafoneCashNumber.isEmpty)) {
                        showSnack(ctx, 'أدخل رقم المحفظة ورقم العملية',
                            isError: true);
                        return;
                      }
                      final b = await store.addBooking(
                        items: List.from(_cart),
                        customerName: nameCtrl.text,
                        customerPhone: phoneCtrl.text,
                        pickupTime: pickupCtrl.text,
                        notes: notesCtrl.text,
                        source: 'customer',
                        paymentMethod: paymentMethod,
                        paymentStatus: paymentMethod == 'vodafone_cash'
                            ? 'pending'
                            : 'unpaid',
                        paymentPhone: paymentPhoneCtrl.text,
                        paymentReference: paymentReferenceCtrl.text,
                      );
                      if (ctx.mounted) Navigator.pop(ctx, b);
                    },
                    icon: const Icon(Icons.check_rounded),
                    label: const Text('إرسال الحجز'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    nameCtrl.dispose();
    phoneCtrl.dispose();
    pickupCtrl.dispose();
    notesCtrl.dispose();
    paymentPhoneCtrl.dispose();
    paymentReferenceCtrl.dispose();

    if (booking != null && context.mounted) {
      setState(() => _cart.clear());
      showSnack(context, 'تم إرسال حجزك بنجاح رقم #${booking.bookingNumber}');
      await showReceiptSheet(
        context,
        title: 'تأكيد الحجز #${booking.bookingNumber}',
        text: store.buildBookingReceipt(booking),
      );
      if (context.mounted) {
        await Navigator.push<void>(
          context,
          MaterialPageRoute(
            builder: (_) => BookingChatScreen(
              store: store,
              booking: booking,
              sender: 'customer',
            ),
          ),
        );
      }
    }
  }
}
