import 'package:material_ui/material_ui.dart';

import '../models/shop_models.dart';
import '../services/format_helpers.dart';
import '../state/shop_store.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';
import 'bookings_screen.dart';
import 'catalog_screen.dart';
import 'customer_booking_screen.dart';
import 'customization_screen.dart';
import 'expenses_screen.dart';
import 'reports_screen.dart';
import 'sales_screen.dart';
import 'settings_screen.dart';

class HomeShell extends StatefulWidget {
  final ShopStore store;
  const HomeShell({super.key, required this.store});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final store = widget.store;
    final pendingCount = store.pendingBookingsCount;

    final pages = [
      _DashboardTab(
        store: store,
        onNavigateTab: (idx) => setState(() => _index = idx),
      ),
      SalesScreen(store: store),
      BookingsScreen(store: store),
      CatalogScreen(store: store),
      _MoreTab(store: store),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: pages,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'الرئيسية',
          ),
          const NavigationDestination(
            icon: Icon(Icons.point_of_sale_outlined),
            selectedIcon: Icon(Icons.point_of_sale_rounded),
            label: 'المبيعات',
          ),
          NavigationDestination(
            icon: Badge(
              isLabelVisible: pendingCount > 0,
              label: Text('$pendingCount'),
              child: const Icon(Icons.event_available_outlined),
            ),
            selectedIcon: Badge(
              isLabelVisible: pendingCount > 0,
              label: Text('$pendingCount'),
              child: const Icon(Icons.event_available_rounded),
            ),
            label: 'الحجوزات',
          ),
          const NavigationDestination(
            icon: Icon(Icons.set_meal_outlined),
            selectedIcon: Icon(Icons.set_meal_rounded),
            label: 'الأصناف',
          ),
          const NavigationDestination(
            icon: Icon(Icons.grid_view_outlined),
            selectedIcon: Icon(Icons.grid_view_rounded),
            label: 'المزيد',
          ),
        ],
      ),
    );
  }
}

class _DashboardTab extends StatelessWidget {
  final ShopStore store;
  final ValueChanged<int> onNavigateTab;

  const _DashboardTab({
    required this.store,
    required this.onNavigateTab,
  });

  @override
  Widget build(BuildContext context) {
    final c = store.settings.currencySymbol;
    final primary = Color(store.settings.primaryColorValue);
    final todaySales = store.todaySalesTotal;
    final todayExp = store.todayExpensesTotal;
    final todayNet = store.todayNetProfit;
    final pendingBookings = store.bookings
        .where((b) =>
            b.status == BookingStatus.pending ||
            b.status == BookingStatus.confirmed ||
            b.status == BookingStatus.ready)
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: primary.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(Icons.set_meal_rounded, color: primary, size: 22),
            ),
            const SizedBox(width: 10),
            Text(store.settings.shopName),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'التبديل للوضع الداكن/الفاتح',
            icon: Icon(store.settings.darkMode
                ? Icons.light_mode_rounded
                : Icons.dark_mode_rounded),
            onPressed: () => store.updateSettings(
              store.settings.copyWith(darkMode: !store.settings.darkMode),
            ),
          ),
          IconButton(
            tooltip: 'واجهة حجز العملاء',
            icon: const Icon(Icons.storefront_rounded),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => CustomerBookingScreen(store: store),
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
        children: [
          // Hero summary card
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: AppTheme.heroGradient(primary),
              borderRadius: BorderRadius.circular(22),
              boxShadow: [
                BoxShadow(
                  color: primary.withValues(alpha: 0.25),
                  blurRadius: 16,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'ملخص اليوم',
                      style: TextStyle(
                        color: Colors.white70,
                        fontWeight: FontWeight.w700,
                        fontSize: 13.5,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 3),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        formatDate(DateTime.now()),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  todayNet < 0 ? 'صافي العجز اليوم' : 'صافي الربح اليوم',
                  style: const TextStyle(color: Colors.white70, fontSize: 12.5),
                ),
                Text(
                  formatMoney(todayNet, c),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: _heroStat(
                        label: 'مبيعات اليوم (${store.todaySalesCount})',
                        value: formatMoney(todaySales, c),
                        icon: Icons.trending_up_rounded,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _heroStat(
                        label: 'مصاريف اليوم',
                        value: formatMoney(todayExp, c),
                        icon: Icons.trending_down_rounded,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          // Quick Actions
          const SectionHeader(title: 'إجراءات سريعة'),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _QuickActionCard(
                  icon: Icons.add_shopping_cart_rounded,
                  label: 'بيع جديد',
                  color: AppTheme.profitGreen,
                  onTap: () => openNewSaleSheet(context, store),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _QuickActionCard(
                  icon: Icons.event_available_rounded,
                  label: 'حجز جديد',
                  color: AppTheme.oceanBright,
                  onTap: () => openNewBookingSheet(context, store),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _QuickActionCard(
                  icon: Icons.money_off_rounded,
                  label: 'تسجيل مصروف',
                  color: AppTheme.expenseRed,
                  onTap: () => openExpenseEditor(context, store),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _QuickActionCard(
                  icon: Icons.bar_chart_rounded,
                  label: 'التقارير',
                  color: AppTheme.oceanDeep,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ReportsScreen(store: store),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _QuickActionCard(
                  icon: Icons.storefront_rounded,
                  label: 'واجهة العملاء',
                  color: AppTheme.warmGold,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => CustomerBookingScreen(store: store),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _QuickActionCard(
                  icon: Icons.receipt_long_rounded,
                  label: 'المصاريف',
                  color: AppTheme.warningAmber,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ExpensesScreen(store: store),
                    ),
                  ),
                ),
              ),
            ],
          ),

          if (pendingBookings.isNotEmpty) ...[
            const SizedBox(height: 18),
            SectionHeader(
              title: 'حجوزات نشطة (${pendingBookings.length})',
              trailing: TextButton(
                onPressed: () => onNavigateTab(2),
                child: const Text('عرض الكل'),
              ),
            ),
            const SizedBox(height: 6),
            ...pendingBookings.take(2).map((b) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Card(
                    child: ListTile(
                      onTap: () => onNavigateTab(2),
                      leading: CircleAvatar(
                        backgroundColor:
                            b.status.color.withValues(alpha: 0.14),
                        child: Icon(Icons.event_note_rounded,
                            color: b.status.color),
                      ),
                      title: Text(
                        '#${b.bookingNumber} • ${b.customerName}',
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                      subtitle: Text(
                        '${b.pickupTime.isNotEmpty ? b.pickupTime : formatTime(b.createdAt)} • ${formatMoney(b.total, c)}',
                      ),
                      trailing: StatusBadge(
                        label: b.status.label,
                        color: b.status.color,
                      ),
                    ),
                  ),
                )),
          ],

          const SizedBox(height: 18),
          SectionHeader(
            title: 'أحدث المبيعات',
            trailing: TextButton(
              onPressed: () => onNavigateTab(1),
              child: const Text('عرض الكل'),
            ),
          ),
          const SizedBox(height: 6),
          if (store.sales.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: Text('لا توجد مبيعات مسجلة بعد',
                    textAlign: TextAlign.center),
              ),
            )
          else
            ...store.sales.take(4).map((s) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Card(
                    child: ListTile(
                      onTap: () => showReceiptSheet(
                        context,
                        title: 'فاتورة #${s.invoiceNumber}',
                        text: store.buildSaleReceipt(s),
                      ),
                      leading: CircleAvatar(
                        backgroundColor:
                            AppTheme.profitGreen.withValues(alpha: 0.12),
                        child: const Icon(Icons.receipt_rounded,
                            color: AppTheme.profitGreen),
                      ),
                      title: Text(
                        'فاتورة #${s.invoiceNumber}${s.customerName.isNotEmpty ? " • ${s.customerName}" : ""}',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                        overflow: TextOverflow.ellipsis,
                      ),
                      subtitle: Text(
                        '${s.paymentMethodLabel} • ${formatTime(s.createdAt)}',
                      ),
                      trailing: Text(
                        formatMoney(s.total, c),
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          color: AppTheme.ledgerTextColor(context,
                              value: s.total),
                        ),
                      ),
                    ),
                  ),
                )),
        ],
      ),
    );
  }

  Widget _heroStat({
    required String label,
    required String value,
    required IconData icon,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(icon, color: Colors.white, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style:
                        const TextStyle(color: Colors.white70, fontSize: 11)),
                Text(
                  value,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 14,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _QuickActionCard({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 6),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: color.withValues(alpha: 0.14),
                child: Icon(icon, color: color, size: 20),
              ),
              const SizedBox(height: 8),
              Text(
                label,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MoreTab extends StatelessWidget {
  final ShopStore store;
  const _MoreTab({required this.store});

  @override
  Widget build(BuildContext context) {
    final c = store.settings.currencySymbol;
    return Scaffold(
      appBar: AppBar(title: const Text('المزيد والأدوات')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
        children: [
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Color(0x1ADC2626),
                    child: Icon(Icons.money_off_rounded,
                        color: AppTheme.expenseRed),
                  ),
                  title: const Text('المصاريف والمشتريات',
                      style: TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: Text(
                      'مصاريف اليوم: ${formatMoney(store.todayExpensesTotal, c)}'),
                  trailing: const Icon(Icons.chevron_left_rounded),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ExpensesScreen(store: store),
                    ),
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Color(0x1A15803D),
                    child: Icon(Icons.bar_chart_rounded,
                        color: AppTheme.profitGreen),
                  ),
                  title: const Text('التقارير والأرباح',
                      style: TextStyle(fontWeight: FontWeight.w700)),
                  subtitle:
                      const Text('ملخص المبيعات والمصاريف والأصناف الأعلى إيراداً'),
                  trailing: const Icon(Icons.chevron_left_rounded),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ReportsScreen(store: store),
                    ),
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Color(0x1AD4A24C),
                    child: Icon(Icons.storefront_rounded,
                        color: AppTheme.warmGold),
                  ),
                  title: const Text('واجهة حجز العملاء',
                      style: TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: const Text(
                      'عرض الأصناف المتاحة للعميل واستقبال طلبات الحجز'),
                  trailing: const Icon(Icons.chevron_left_rounded),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => CustomerBookingScreen(store: store),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Color(0x1A11546E),
                    child: Icon(Icons.tune_rounded, color: AppTheme.oceanTeal),
                  ),
                  title: const Text('تخصيص أنواع الأسماك والوحدات',
                      style: TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: const Text(
                      'الفئات، الوحدات، التجهيز، طرق الدفع، فئات المصاريف'),
                  trailing: const Icon(Icons.chevron_left_rounded),
                  onTap: () async {
                    final ok = await verifyOwnerPinIfEnabled(context, store);
                    if (!ok || !context.mounted) return;
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            CustomizationScreen(store: store, initialTab: 0),
                      ),
                    );
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Color(0x1A0D3750),
                    child: Icon(Icons.settings_rounded,
                        color: AppTheme.oceanDeep),
                  ),
                  title: const Text('الإعدادات والمظهر',
                      style: TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: const Text(
                      'بيانات المحل، الألوان، الوضع الداكن، رمز المالك، النسخ الاحتياطي'),
                  trailing: const Icon(Icons.chevron_left_rounded),
                  onTap: () async {
                    final ok = await verifyOwnerPinIfEnabled(context, store);
                    if (!ok || !context.mounted) return;
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => SettingsScreen(store: store),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
