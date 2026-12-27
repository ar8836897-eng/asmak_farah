import 'package:material_ui/material_ui.dart';

import '../state/shop_store.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';

class SettingsScreen extends StatefulWidget {
  final ShopStore store;
  const SettingsScreen({super.key, required this.store});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late TextEditingController _nameCtrl;
  late TextEditingController _phoneCtrl;
  late TextEditingController _addressCtrl;
  late TextEditingController _currencyCtrl;
  late TextEditingController _footerCtrl;
  late TextEditingController _vodafoneCashCtrl;
  late TextEditingController _pinCtrl;

  @override
  void initState() {
    super.initState();
    final s = widget.store.settings;
    _nameCtrl = TextEditingController(text: s.shopName);
    _phoneCtrl = TextEditingController(text: s.phone);
    _addressCtrl = TextEditingController(text: s.address);
    _currencyCtrl = TextEditingController(text: s.currencySymbol);
    _footerCtrl = TextEditingController(text: s.receiptFooter);
    _vodafoneCashCtrl =
        TextEditingController(text: s.vodafoneCashNumber);
    _pinCtrl = TextEditingController(text: s.ownerPin);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _addressCtrl.dispose();
    _currencyCtrl.dispose();
    _footerCtrl.dispose();
    _vodafoneCashCtrl.dispose();
    _pinCtrl.dispose();
    super.dispose();
  }

  Future<void> _saveShopInfo() async {
    final s = widget.store.settings;
    await widget.store.updateSettings(s.copyWith(
      shopName:
          _nameCtrl.text.trim().isEmpty ? 'أسماك فرح' : _nameCtrl.text.trim(),
      phone: _phoneCtrl.text.trim(),
      address: _addressCtrl.text.trim(),
      currencySymbol:
          _currencyCtrl.text.trim().isEmpty ? 'ر.س' : _currencyCtrl.text.trim(),
      receiptFooter: _footerCtrl.text.trim(),
      vodafoneCashNumber: _vodafoneCashCtrl.text.trim(),
      ownerPin:
          _pinCtrl.text.trim().isEmpty ? s.ownerPin : _pinCtrl.text.trim(),
    ));
    if (mounted) showSnack(context, 'تم حفظ الإعدادات بنجاح');
  }

  @override
  Widget build(BuildContext context) {
    final store = widget.store;
    final s = store.settings;

    return Scaffold(
      appBar: AppBar(
        title: const Text('إعدادات المتجر والمظهر'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 40),
        children: [
          const SectionHeader(title: 'المظهر واللون'),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    secondary: Icon(
                      s.darkMode ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
                    ),
                    title: const Text('الوضع الداكن',
                        style: TextStyle(fontWeight: FontWeight.w700)),
                    value: s.darkMode,
                    onChanged: (v) =>
                        store.updateSettings(s.copyWith(darkMode: v)),
                  ),
                  const Divider(height: 18),
                  const Text('اللون الأساسي للتطبيق',
                      style: TextStyle(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: AppTheme.accentOptions.map((entry) {
                      final selected = s.primaryColorValue == entry.value;
                      return ChoiceChip(
                        avatar: CircleAvatar(
                          backgroundColor: Color(entry.value),
                          radius: 9,
                          child: selected
                              ? const Icon(Icons.check_rounded,
                                  size: 12, color: Colors.white)
                              : null,
                        ),
                        label: Text(entry.key),
                        selected: selected,
                        onSelected: (_) => store.updateSettings(
                          s.copyWith(primaryColorValue: entry.value),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          const SectionHeader(title: 'بيانات المحل والفاتورة'),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextField(
                    controller: _nameCtrl,
                    decoration: const InputDecoration(labelText: 'اسم المحل'),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: TextField(
                          controller: _phoneCtrl,
                          keyboardType: TextInputType.phone,
                          decoration:
                              const InputDecoration(labelText: 'رقم الهاتف'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          controller: _currencyCtrl,
                          decoration:
                              const InputDecoration(labelText: 'العملة'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _addressCtrl,
                    decoration: const InputDecoration(labelText: 'العنوان'),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _footerCtrl,
                    maxLines: 2,
                    decoration: const InputDecoration(
                        labelText: 'تذييل الفاتورة / رسالة الشكر'),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _vodafoneCashCtrl,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                      labelText: 'رقم محفظة فودافون كاش',
                      prefixIcon: Icon(Icons.account_balance_wallet_rounded),
                    ),
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton.icon(
                    onPressed: _saveShopInfo,
                    icon: const Icon(Icons.save_rounded),
                    label: const Text('حفظ بيانات المحل'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          const SectionHeader(title: 'الحماية ورمز المالك'),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    secondary: const Icon(Icons.lock_rounded),
                    title: const Text('تفعيل رمز حماية المالك (PIN)',
                        style: TextStyle(fontWeight: FontWeight.w700)),
                    subtitle: const Text(
                        'يُطلب قبل فتح شاشة التخصيص والإعدادات الحساسة'),
                    value: s.ownerPinEnabled,
                    onChanged: (v) => store.updateSettings(
                      s.copyWith(ownerPinEnabled: v),
                    ),
                  ),
                  if (s.ownerPinEnabled) ...[
                    const SizedBox(height: 8),
                    TextField(
                      controller: _pinCtrl,
                      keyboardType: TextInputType.number,
                      obscureText: true,
                      decoration: const InputDecoration(
                        labelText: 'رمز المالك الجديد',
                        prefixIcon: Icon(Icons.pin_rounded),
                      ),
                    ),
                    const SizedBox(height: 10),
                    OutlinedButton.icon(
                      onPressed: _saveShopInfo,
                      icon: const Icon(Icons.check_rounded),
                      label: const Text('تحديث رمز المالك'),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          const SectionHeader(title: 'النسخ الاحتياطي والبيانات'),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.download_rounded),
                  title: const Text('تصدير نسخة احتياطية (JSON)'),
                  subtitle: const Text('عرض أو نسخ أو مشاركة جميع بيانات المتجر'),
                  onTap: () => showReceiptSheet(
                    context,
                    title: 'نسخة احتياطية - ${s.shopName}',
                    text: store.exportBackupJson(),
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.restore_rounded,
                      color: AppTheme.warningAmber),
                  title: const Text('استعادة البيانات التجريبية'),
                  subtitle: const Text('إعادة تحميل الأصناف والفواتير الافتراضية'),
                  onTap: () async {
                    final ok = await confirmDelete(
                      context,
                      title: 'استعادة البيانات التجريبية؟',
                      message: 'سيتم استبدال البيانات الحالية ببيانات تجريبية جاهزة.',
                      confirmLabel: 'استعادة',
                    );
                    if (ok) {
                      await store.resetDemoData();
                      if (context.mounted) {
                        showSnack(context, 'تمت استعادة البيانات التجريبية');
                      }
                    }
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.delete_forever_rounded,
                      color: AppTheme.expenseRed),
                  title: const Text('مسح جميع العمليات',
                      style: TextStyle(color: AppTheme.expenseRed)),
                  subtitle: const Text('حذف الفواتير والمصاريف والحجوزات مع إبقاء الأصناف'),
                  onTap: () async {
                    final ok = await confirmDelete(
                      context,
                      title: 'مسح جميع العمليات؟',
                      message: 'لا يمكن التراجع عن حذف جميع الفواتير والمصاريف والحجوزات.',
                      confirmLabel: 'مسح الكل',
                    );
                    if (ok) {
                      await store.clearAllTransactions();
                      if (context.mounted) {
                        showSnack(context, 'تم مسح جميع العمليات');
                      }
                    }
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
