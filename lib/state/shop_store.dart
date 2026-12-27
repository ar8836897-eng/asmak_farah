import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/shop_models.dart';
import '../services/format_helpers.dart';
import '../services/booking_sync_service.dart';

class ShopStore extends ChangeNotifier {
  static const String _storageKey = 'asmak_farah_state_v1';

  bool _loaded = false;
  bool get loaded => _loaded;

  int _idSeq = 1;
  final Random _rng = Random();

  ShopSettings _settings = const ShopSettings();
  List<FishCategory> _fishCategories = [];
  List<UnitOption> _unitOptions = [];
  List<PrepOption> _prepOptions = [];
  List<PaymentMethodOption> _paymentMethods = [];
  List<ExpenseCategory> _expenseCategories = [];
  List<FishItem> _fishCatalog = [];
  List<SaleRecord> _sales = [];
  List<ExpenseRecord> _expenses = [];
  List<BookingRecord> _bookings = [];
  BookingSyncService? _bookingSync;

  @override
  void dispose() {
    final sync = _bookingSync;
    if (sync != null) unawaited(sync.dispose());
    super.dispose();
  }

  ShopSettings get settings => _settings;
  List<FishCategory> get fishCategories => List.unmodifiable(_fishCategories);
  List<FishCategory> get enabledFishCategories =>
      List.unmodifiable(_fishCategories.where((e) => e.enabled));
  List<UnitOption> get unitOptions => List.unmodifiable(_unitOptions);
  List<UnitOption> get enabledUnitOptions =>
      List.unmodifiable(_unitOptions.where((e) => e.enabled));
  List<PrepOption> get prepOptions => List.unmodifiable(_prepOptions);
  List<PrepOption> get enabledPrepOptions =>
      List.unmodifiable(_prepOptions.where((e) => e.enabled));
  List<PaymentMethodOption> get paymentMethods =>
      List.unmodifiable(_paymentMethods);
  List<PaymentMethodOption> get enabledPaymentMethods =>
      List.unmodifiable(_paymentMethods.where((e) => e.enabled));
  List<ExpenseCategory> get expenseCategories =>
      List.unmodifiable(_expenseCategories);
  List<ExpenseCategory> get enabledExpenseCategories =>
      List.unmodifiable(_expenseCategories.where((e) => e.enabled));
  List<FishItem> get fishCatalog => List.unmodifiable(_fishCatalog);
  List<SaleRecord> get sales => List.unmodifiable(_sales);
  List<ExpenseRecord> get expenses => List.unmodifiable(_expenses);
  List<BookingRecord> get bookings => List.unmodifiable(_bookings);

  List<FishItem> get customerVisibleCatalog {
    final list = _fishCatalog
        .where((f) => f.available && f.visibleToCustomers)
        .toList();
    list.sort((a, b) {
      if (a.featured != b.featured) return a.featured ? -1 : 1;
      return a.name.compareTo(b.name);
    });
    return list;
  }

  int get pendingBookingsCount => _bookings
      .where((b) =>
          b.status == BookingStatus.pending ||
          b.status == BookingStatus.confirmed ||
          b.status == BookingStatus.ready)
      .length;

  double get todaySalesTotal {
    final today = startOfDay(DateTime.now());
    return _sales
        .where((s) => !s.createdAt.isBefore(today))
        .fold(0.0, (sum, s) => sum + s.total);
  }

  int get todaySalesCount {
    final today = startOfDay(DateTime.now());
    return _sales.where((s) => !s.createdAt.isBefore(today)).length;
  }

  double get todayExpensesTotal {
    final today = startOfDay(DateTime.now());
    return _expenses
        .where((e) => !e.createdAt.isBefore(today))
        .fold(0.0, (sum, e) => sum + e.amount);
  }

  double get todayNetProfit => todaySalesTotal - todayExpensesTotal;

  String newId(String prefix) {
    _idSeq++;
    final ts = DateTime.now().microsecondsSinceEpoch;
    final r = _rng.nextInt(9999);
    return '${prefix}_${ts}_${_idSeq}_$r';
  }

  FishCategory? fishCategoryById(String id) {
    for (final c in _fishCategories) {
      if (c.id == id) return c;
    }
    return null;
  }

  UnitOption? unitById(String id) {
    for (final u in _unitOptions) {
      if (u.id == id) return u;
    }
    return null;
  }

  PrepOption? prepById(String id) {
    for (final p in _prepOptions) {
      if (p.id == id) return p;
    }
    return null;
  }

  PaymentMethodOption? paymentMethodById(String id) {
    for (final p in _paymentMethods) {
      if (p.id == id) return p;
    }
    return null;
  }

  ExpenseCategory? expenseCategoryById(String id) {
    for (final c in _expenseCategories) {
      if (c.id == id) return c;
    }
    return null;
  }

  FishItem? fishById(String id) {
    for (final f in _fishCatalog) {
      if (f.id == id) return f;
    }
    return null;
  }

  Future<void> load({bool seedIfEmpty = true}) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_storageKey);
      if (raw != null && raw.isNotEmpty) {
        final decoded = jsonDecode(raw) as Map<String, dynamic>;
        _loadFromJson(decoded);
      } else if (seedIfEmpty) {
        _seedDemoData();
        await _persist();
      } else {
        _seedDefaultsOnly();
      }
    } catch (_) {
      if (seedIfEmpty) {
        _seedDemoData();
      } else {
        _seedDefaultsOnly();
      }
    }
    _loaded = true;
    notifyListeners();
  }

  Future<void> enableOnlineBookings({
    required String projectId,
    required String apiKey,
    required String appId,
    required String messagingSenderId,
  }) async {
    _bookingSync = await BookingSyncService.initialize(
      store: this,
      projectId: projectId,
      apiKey: apiKey,
      appId: appId,
      messagingSenderId: messagingSenderId,
    );
  }

  void applyCloudBookings(List<BookingRecord> bookings) {
    _bookings = bookings;
    notifyListeners();
    _persist();
  }

  Future<bool> isCloudOwner(String uid) async {
    try {
      return await _bookingSync?.isOwner(uid) ?? false;
    } catch (error) {
      debugPrint('Unable to verify owner access: $error');
      return false;
    }
  }

  Future<void> signInOwner({
    required String email,
    required String password,
  }) async {
    final sync = _bookingSync;
    if (sync == null) {
      throw StateError('Firebase is not configured for this app.');
    }
    await sync.signInOwner(email: email, password: password);
  }

  void _loadFromJson(Map<String, dynamic> json) {
    _settings = json['settings'] is Map<String, dynamic>
        ? ShopSettings.fromJson(json['settings'] as Map<String, dynamic>)
        : const ShopSettings();
    _fishCategories = (json['fishCategories'] as List<dynamic>? ?? [])
        .map((e) => FishCategory.fromJson(e as Map<String, dynamic>))
        .toList();
    _unitOptions = (json['unitOptions'] as List<dynamic>? ?? [])
        .map((e) => UnitOption.fromJson(e as Map<String, dynamic>))
        .toList();
    _prepOptions = (json['prepOptions'] as List<dynamic>? ?? [])
        .map((e) => PrepOption.fromJson(e as Map<String, dynamic>))
        .toList();
    _paymentMethods = (json['paymentMethods'] as List<dynamic>? ?? [])
        .map((e) => PaymentMethodOption.fromJson(e as Map<String, dynamic>))
        .toList();
    _expenseCategories = (json['expenseCategories'] as List<dynamic>? ?? [])
        .map((e) => ExpenseCategory.fromJson(e as Map<String, dynamic>))
        .toList();
    _fishCatalog = (json['fishCatalog'] as List<dynamic>? ?? [])
        .map((e) => FishItem.fromJson(e as Map<String, dynamic>))
        .toList();
    _sales = (json['sales'] as List<dynamic>? ?? [])
        .map((e) => SaleRecord.fromJson(e as Map<String, dynamic>))
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    _expenses = (json['expenses'] as List<dynamic>? ?? [])
        .map((e) => ExpenseRecord.fromJson(e as Map<String, dynamic>))
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    _bookings = (json['bookings'] as List<dynamic>? ?? [])
        .map((e) => BookingRecord.fromJson(e as Map<String, dynamic>))
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

    if (_fishCategories.isEmpty ||
        _unitOptions.isEmpty ||
        _prepOptions.isEmpty ||
        _paymentMethods.isEmpty ||
        _expenseCategories.isEmpty) {
      _seedDefaultsOnly(keepExisting: true);
    }
  }

  Map<String, dynamic> toJson() => {
        'settings': _settings.toJson(),
        'fishCategories': _fishCategories.map((e) => e.toJson()).toList(),
        'unitOptions': _unitOptions.map((e) => e.toJson()).toList(),
        'prepOptions': _prepOptions.map((e) => e.toJson()).toList(),
        'paymentMethods': _paymentMethods.map((e) => e.toJson()).toList(),
        'expenseCategories': _expenseCategories.map((e) => e.toJson()).toList(),
        'fishCatalog': _fishCatalog.map((e) => e.toJson()).toList(),
        'sales': _sales.map((e) => e.toJson()).toList(),
        'expenses': _expenses.map((e) => e.toJson()).toList(),
        'bookings': _bookings.map((e) => e.toJson()).toList(),
      };

  String exportBackupJson() =>
      const JsonEncoder.withIndent('  ').convert(toJson());

  Future<void> _persist() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_storageKey, jsonEncode(toJson()));
    } catch (_) {
      // Ignore storage errors gracefully (e.g., restricted environments)
    }
  }

  void _seedDefaultsOnly({bool keepExisting = false}) {
    if (!keepExisting || _fishCategories.isEmpty) {
      _fishCategories = [
        const FishCategory(
            id: 'sea',
            name: 'بحري طازج',
            iconKey: 'water',
            colorValue: 0xFF11546E),
        const FishCategory(
            id: 'shell',
            name: 'قشريات',
            iconKey: 'restaurant',
            colorValue: 0xFFD97706),
        const FishCategory(
            id: 'fillet',
            name: 'فيليه ومجهز',
            iconKey: 'star',
            colorValue: 0xFF0F766E),
        const FishCategory(
            id: 'frozen',
            name: 'مجمد ومستورد',
            iconKey: 'ice',
            colorValue: 0xFF3730A3),
      ];
    }
    if (!keepExisting || _unitOptions.isEmpty) {
      _unitOptions = [
        const UnitOption(id: 'kg', name: 'كجم'),
        const UnitOption(id: 'half_kg', name: 'نصف كجم'),
        const UnitOption(id: 'piece', name: 'حبة'),
        const UnitOption(id: 'plate', name: 'طبق'),
        const UnitOption(id: 'carton', name: 'كرتون'),
      ];
    }
    if (!keepExisting || _prepOptions.isEmpty) {
      _prepOptions = [
        const PrepOption(id: 'none', name: 'بدون تجهيز', fee: 0),
        const PrepOption(id: 'clean', name: 'تنظيف فقط', fee: 5),
        const PrepOption(id: 'grill', name: 'تنظيف + شوي', fee: 15),
        const PrepOption(id: 'fry', name: 'تنظيف + قلي', fee: 15),
        const PrepOption(id: 'fillet', name: 'فيليه وتقطيع', fee: 10),
      ];
    }
    if (!keepExisting || _paymentMethods.isEmpty) {
      _paymentMethods = [
        const PaymentMethodOption(id: 'cash', name: 'نقدي'),
        const PaymentMethodOption(id: 'mada', name: 'مدى'),
        const PaymentMethodOption(id: 'transfer', name: 'تحويل بنكي'),
        const PaymentMethodOption(id: 'credit', name: 'آجل'),
      ];
    }
    if (!keepExisting || _expenseCategories.isEmpty) {
      _expenseCategories = [
        const ExpenseCategory(
            id: 'supply',
            name: 'شراء أسماك',
            iconKey: 'bag',
            colorValue: 0xFFDC2626),
        const ExpenseCategory(
            id: 'ice',
            name: 'ثلج وتبريد',
            iconKey: 'ice',
            colorValue: 0xFF0E6BA8),
        const ExpenseCategory(
            id: 'utilities',
            name: 'إيجار وكهرباء',
            iconKey: 'bolt',
            colorValue: 0xFFD97706),
        const ExpenseCategory(
            id: 'salaries',
            name: 'رواتب وعمالة',
            iconKey: 'people',
            colorValue: 0xFF7C3AED),
        const ExpenseCategory(
            id: 'packaging',
            name: 'تغليف ومستلزمات',
            iconKey: 'box',
            colorValue: 0xFF0F766E),
        const ExpenseCategory(
            id: 'other',
            name: 'أخرى',
            iconKey: 'receipt',
            colorValue: 0xFF475569),
      ];
    }
  }

  void _seedDemoData() {
    _settings = const ShopSettings();
    _seedDefaultsOnly();
    final now = DateTime.now();

    _fishCatalog = [
      const FishItem(
        id: 'fish_hamour',
        name: 'هامور بلدي',
        categoryId: 'sea',
        unitId: 'kg',
        unitLabel: 'كجم',
        price: 85,
        costPrice: 60,
        description: 'صيد اليوم - مناسب للشوي والفرن',
        featured: true,
      ),
      const FishItem(
        id: 'fish_shour',
        name: 'شعور طازج',
        categoryId: 'sea',
        unitId: 'kg',
        unitLabel: 'كجم',
        price: 55,
        costPrice: 38,
        description: 'ممتاز للقلي والمشوي',
        featured: true,
      ),
      const FishItem(
        id: 'fish_najil',
        name: 'ناجل البحر الأحمر',
        categoryId: 'sea',
        unitId: 'kg',
        unitLabel: 'كجم',
        price: 120,
        costPrice: 88,
        description: 'نخب أول طازج يومياً',
        featured: true,
      ),
      const FishItem(
        id: 'fish_kanaad',
        name: 'كنعد شرائح',
        categoryId: 'sea',
        unitId: 'kg',
        unitLabel: 'كجم',
        price: 75,
        costPrice: 54,
        description: 'مقطع شرائح جاهز للقلي أو الإيدام',
      ),
      const FishItem(
        id: 'fish_shrimp',
        name: 'جمبري جامبو',
        categoryId: 'shell',
        unitId: 'kg',
        unitLabel: 'كجم',
        price: 95,
        costPrice: 68,
        description: 'جامبو منظف أو بقشره حسب الطلب',
        featured: true,
      ),
      const FishItem(
        id: 'fish_squid',
        name: 'حبار (سبيط)',
        categoryId: 'shell',
        unitId: 'kg',
        unitLabel: 'كجم',
        price: 60,
        costPrice: 40,
        description: 'طازج ومناسب للحشو أو القلي',
      ),
      const FishItem(
        id: 'fish_fillet',
        name: 'فيليه قشر بياض',
        categoryId: 'fillet',
        unitId: 'kg',
        unitLabel: 'كجم',
        price: 65,
        costPrice: 45,
        description: 'بدون شوك جاهز للطبخ المباشر',
      ),
      const FishItem(
        id: 'fish_salmon',
        name: 'سلمون نرويجي',
        categoryId: 'frozen',
        unitId: 'kg',
        unitLabel: 'كجم',
        price: 110,
        costPrice: 82,
        description: 'شرائح فاخرة غنية بالأوميغا 3',
        visibleToCustomers: true,
      ),
    ];

    _sales = [
      SaleRecord(
        id: 'sale_1',
        invoiceNumber: 1001,
        items: const [
          SaleItem(
            fishId: 'fish_hamour',
            name: 'هامور بلدي',
            unitLabel: 'كجم',
            qty: 2,
            unitPrice: 85,
            prepId: 'grill',
            prepLabel: 'تنظيف + شوي',
            prepFee: 15,
          ),
          SaleItem(
            fishId: 'fish_shrimp',
            name: 'جمبري جامبو',
            unitLabel: 'كجم',
            qty: 1,
            unitPrice: 95,
            prepId: 'clean',
            prepLabel: 'تنظيف فقط',
            prepFee: 5,
          ),
        ],
        paymentMethodId: 'mada',
        paymentMethodLabel: 'مدى',
        customerName: 'أبو محمد',
        createdAt: now.subtract(const Duration(hours: 2)),
      ),
      SaleRecord(
        id: 'sale_2',
        invoiceNumber: 1002,
        items: const [
          SaleItem(
            fishId: 'fish_shour',
            name: 'شعور طازج',
            unitLabel: 'كجم',
            qty: 3,
            unitPrice: 55,
            prepId: 'fry',
            prepLabel: 'تنظيف + قلي',
            prepFee: 15,
          ),
        ],
        paymentMethodId: 'cash',
        paymentMethodLabel: 'نقدي',
        customerName: 'عميل نقدي',
        createdAt: now.subtract(const Duration(hours: 1)),
      ),
      SaleRecord(
        id: 'sale_3',
        invoiceNumber: 1003,
        items: const [
          SaleItem(
            fishId: 'fish_najil',
            name: 'ناجل البحر الأحمر',
            unitLabel: 'كجم',
            qty: 1.5,
            unitPrice: 120,
            prepId: 'grill',
            prepLabel: 'تنظيف + شوي',
            prepFee: 15,
          ),
          SaleItem(
            fishId: 'fish_fillet',
            name: 'فيليه قشر بياض',
            unitLabel: 'كجم',
            qty: 2,
            unitPrice: 65,
            prepId: 'none',
            prepLabel: 'بدون تجهيز',
            prepFee: 0,
          ),
        ],
        discount: 12.5,
        paymentMethodId: 'transfer',
        paymentMethodLabel: 'تحويل بنكي',
        customerName: 'سارة العتيبي',
        createdAt: now.subtract(const Duration(days: 2, hours: 3)),
      ),
      SaleRecord(
        id: 'sale_4',
        invoiceNumber: 1004,
        items: const [
          SaleItem(
            fishId: 'fish_salmon',
            name: 'سلمون نرويجي',
            unitLabel: 'كجم',
            qty: 2,
            unitPrice: 110,
            prepId: 'fillet',
            prepLabel: 'فيليه وتقطيع',
            prepFee: 10,
          ),
        ],
        paymentMethodId: 'mada',
        paymentMethodLabel: 'مدى',
        customerName: 'خالد الحربي',
        createdAt: now.subtract(const Duration(days: 5)),
      ),
    ];

    _expenses = [
      ExpenseRecord(
        id: 'exp_1',
        categoryId: 'supply',
        categoryName: 'شراء أسماك',
        title: 'توريد أسماك الفجر (سوق السمك)',
        amount: 280,
        notes: 'هامور وشعور طازج',
        createdAt: now.subtract(const Duration(hours: 4)),
      ),
      ExpenseRecord(
        id: 'exp_2',
        categoryId: 'ice',
        categoryName: 'ثلج وتبريد',
        title: 'أكياس ثلج مبشور',
        amount: 35,
        createdAt: now.subtract(const Duration(hours: 3)),
      ),
      ExpenseRecord(
        id: 'exp_3',
        categoryId: 'packaging',
        categoryName: 'تغليف ومستلزمات',
        title: 'صحون فوم وأكياس حرارية',
        amount: 90,
        createdAt: now.subtract(const Duration(days: 3)),
      ),
    ];

    _bookings = [
      BookingRecord(
        id: 'book_1',
        bookingNumber: 201,
        items: const [
          SaleItem(
            fishId: 'fish_hamour',
            name: 'هامور بلدي',
            unitLabel: 'كجم',
            qty: 3,
            unitPrice: 85,
            prepId: 'grill',
            prepLabel: 'تنظيف + شوي',
            prepFee: 15,
          ),
        ],
        customerName: 'فهد الدوسري',
        customerPhone: '0551234567',
        pickupTime: 'اليوم 8:00 م',
        notes: 'شوي خفيف مع ليمون وكمون',
        status: BookingStatus.confirmed,
        source: 'customer',
        deposit: 100,
        createdAt: now.subtract(const Duration(minutes: 45)),
      ),
      BookingRecord(
        id: 'book_2',
        bookingNumber: 202,
        items: const [
          SaleItem(
            fishId: 'fish_shrimp',
            name: 'جمبري جامبو',
            unitLabel: 'كجم',
            qty: 2,
            unitPrice: 95,
            prepId: 'clean',
            prepLabel: 'تنظيف فقط',
            prepFee: 5,
          ),
        ],
        customerName: 'أم فيصل',
        customerPhone: '0509876543',
        pickupTime: 'غداً 1:30 م',
        status: BookingStatus.pending,
        source: 'customer',
        createdAt: now.subtract(const Duration(hours: 1, minutes: 20)),
      ),
    ];

    _settings = _settings.copyWith(
      nextInvoiceNumber: 1005,
      nextBookingNumber: 203,
    );
  }

  // ---- Settings ----
  Future<void> updateSettings(ShopSettings updated) async {
    _settings = updated;
    notifyListeners();
    await _persist();
  }

  Future<void> resetDemoData() async {
    _seedDemoData();
    notifyListeners();
    await _persist();
  }

  Future<void> clearAllTransactions() async {
    _sales = [];
    _expenses = [];
    _bookings = [];
    _settings = _settings.copyWith(
      nextInvoiceNumber: 1001,
      nextBookingNumber: 201,
    );
    notifyListeners();
    await _persist();
  }

  // ---- Fish Catalog ----
  Future<void> saveFishItem(FishItem item) async {
    final idx = _fishCatalog.indexWhere((e) => e.id == item.id);
    if (idx >= 0) {
      _fishCatalog[idx] = item;
    } else {
      _fishCatalog.insert(0, item);
    }
    notifyListeners();
    await _persist();
  }

  Future<void> deleteFishItem(String id) async {
    _fishCatalog.removeWhere((e) => e.id == id);
    notifyListeners();
    await _persist();
  }

  Future<void> toggleFishAvailability(String id) async {
    final idx = _fishCatalog.indexWhere((e) => e.id == id);
    if (idx < 0) return;
    _fishCatalog[idx] = _fishCatalog[idx].copyWith(
      available: !_fishCatalog[idx].available,
    );
    notifyListeners();
    await _persist();
  }

  // ---- Categories & Options ----
  Future<void> saveFishCategory(FishCategory cat) async {
    final idx = _fishCategories.indexWhere((e) => e.id == cat.id);
    if (idx >= 0) {
      _fishCategories[idx] = cat;
    } else {
      _fishCategories.add(cat);
    }
    notifyListeners();
    await _persist();
  }

  Future<void> deleteFishCategory(String id) async {
    _fishCategories.removeWhere((e) => e.id == id);
    notifyListeners();
    await _persist();
  }

  Future<void> saveUnitOption(UnitOption unit) async {
    final idx = _unitOptions.indexWhere((e) => e.id == unit.id);
    if (idx >= 0) {
      _unitOptions[idx] = unit;
    } else {
      _unitOptions.add(unit);
    }
    notifyListeners();
    await _persist();
  }

  Future<void> deleteUnitOption(String id) async {
    _unitOptions.removeWhere((e) => e.id == id);
    notifyListeners();
    await _persist();
  }

  Future<void> savePrepOption(PrepOption prep) async {
    final idx = _prepOptions.indexWhere((e) => e.id == prep.id);
    if (idx >= 0) {
      _prepOptions[idx] = prep;
    } else {
      _prepOptions.add(prep);
    }
    notifyListeners();
    await _persist();
  }

  Future<void> deletePrepOption(String id) async {
    _prepOptions.removeWhere((e) => e.id == id);
    notifyListeners();
    await _persist();
  }

  Future<void> savePaymentMethod(PaymentMethodOption method) async {
    final idx = _paymentMethods.indexWhere((e) => e.id == method.id);
    if (idx >= 0) {
      _paymentMethods[idx] = method;
    } else {
      _paymentMethods.add(method);
    }
    notifyListeners();
    await _persist();
  }

  Future<void> deletePaymentMethod(String id) async {
    _paymentMethods.removeWhere((e) => e.id == id);
    notifyListeners();
    await _persist();
  }

  Future<void> saveExpenseCategory(ExpenseCategory cat) async {
    final idx = _expenseCategories.indexWhere((e) => e.id == cat.id);
    if (idx >= 0) {
      _expenseCategories[idx] = cat;
    } else {
      _expenseCategories.add(cat);
    }
    notifyListeners();
    await _persist();
  }

  Future<void> deleteExpenseCategory(String id) async {
    _expenseCategories.removeWhere((e) => e.id == id);
    notifyListeners();
    await _persist();
  }

  // ---- Sales ----
  Future<SaleRecord> addSale({
    required List<SaleItem> items,
    double discount = 0,
    required String paymentMethodId,
    required String paymentMethodLabel,
    String customerName = '',
    String customerPhone = '',
    String notes = '',
    String? bookingId,
  }) async {
    final record = SaleRecord(
      id: newId('sale'),
      invoiceNumber: _settings.nextInvoiceNumber,
      items: List.unmodifiable(items),
      discount: discount < 0 ? 0 : discount,
      paymentMethodId: paymentMethodId,
      paymentMethodLabel: paymentMethodLabel,
      customerName: customerName.trim(),
      customerPhone: customerPhone.trim(),
      notes: notes.trim(),
      createdAt: DateTime.now(),
      bookingId: bookingId,
    );
    _sales.insert(0, record);
    _settings = _settings.copyWith(
      nextInvoiceNumber: _settings.nextInvoiceNumber + 1,
    );
    notifyListeners();
    await _persist();
    return record;
  }

  Future<void> deleteSale(String id) async {
    _sales.removeWhere((e) => e.id == id);
    notifyListeners();
    await _persist();
  }

  // ---- Expenses ----
  Future<void> saveExpense(ExpenseRecord expense) async {
    final idx = _expenses.indexWhere((e) => e.id == expense.id);
    if (idx >= 0) {
      _expenses[idx] = expense;
    } else {
      _expenses.insert(0, expense);
    }
    _expenses.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    notifyListeners();
    await _persist();
  }

  Future<void> deleteExpense(String id) async {
    _expenses.removeWhere((e) => e.id == id);
    notifyListeners();
    await _persist();
  }

  // ---- Bookings ----
  Future<BookingRecord> addBooking({
    required List<SaleItem> items,
    required String customerName,
    String customerPhone = '',
    String pickupTime = '',
    String notes = '',
    String source = 'shop',
    double deposit = 0,
    String paymentMethod = 'cash',
    String paymentStatus = 'unpaid',
    String paymentReference = '',
    String paymentPhone = '',
  }) async {
    final record = BookingRecord(
      id: newId('book'),
      bookingNumber: _settings.nextBookingNumber,
      items: List.unmodifiable(items),
      customerName: customerName.trim(),
      customerPhone: customerPhone.trim(),
      pickupTime: pickupTime.trim(),
      notes: notes.trim(),
      status: source == 'customer'
          ? BookingStatus.pending
          : BookingStatus.confirmed,
      source: source,
      deposit: deposit < 0 ? 0 : deposit,
      paymentMethod: paymentMethod,
      paymentStatus: paymentStatus,
      paymentReference: paymentReference.trim(),
      paymentPhone: paymentPhone.trim(),
      createdAt: DateTime.now(),
    );
    _bookings.insert(0, record);
    _settings = _settings.copyWith(
      nextBookingNumber: _settings.nextBookingNumber + 1,
    );
    notifyListeners();
    await _persist();
    await _bookingSync?.upsert(record);
    return record;
  }

  Future<void> updateBookingStatus(String id, BookingStatus status) async {
    final idx = _bookings.indexWhere((e) => e.id == id);
    if (idx < 0) return;
    _bookings[idx] = _bookings[idx].copyWith(status: status);
    notifyListeners();
    await _persist();
    await _bookingSync?.upsert(_bookings[idx]);
  }

  Future<void> updateBookingPayment(
    String id, {
    required String paymentStatus,
  }) async {
    final idx = _bookings.indexWhere((e) => e.id == id);
    if (idx < 0) return;
    _bookings[idx] =
        _bookings[idx].copyWith(paymentStatus: paymentStatus);
    notifyListeners();
    await _persist();
    await _bookingSync?.upsert(_bookings[idx]);
  }

  Future<void> addBookingMessage({
    required String bookingId,
    required String text,
    required String sender,
  }) async {
    final idx = _bookings.indexWhere((e) => e.id == bookingId);
    if (idx < 0) return;
    final message = BookingMessage(
      id: newId('message'),
      text: text.trim(),
      sender: sender == 'shop' ? 'shop' : 'customer',
      createdAt: DateTime.now(),
    );
    if (message.text.isEmpty) return;
    final messages = List<BookingMessage>.from(_bookings[idx].messages)
      ..add(message);
    _bookings[idx] = _bookings[idx].copyWith(messages: messages);
    notifyListeners();
    await _persist();
    await _bookingSync?.upsert(_bookings[idx]);
  }

  Future<void> deleteBooking(String id) async {
    _bookings.removeWhere((e) => e.id == id);
    notifyListeners();
    await _persist();
    await _bookingSync?.delete(id);
  }

  Future<SaleRecord?> convertBookingToSale(
    String bookingId, {
    required String paymentMethodId,
    required String paymentMethodLabel,
    double discount = 0,
  }) async {
    final idx = _bookings.indexWhere((e) => e.id == bookingId);
    if (idx < 0) return null;
    final b = _bookings[idx];
    if (b.convertedSaleId != null) return null;

    final sale = await addSale(
      items: b.items,
      discount: discount,
      paymentMethodId: paymentMethodId,
      paymentMethodLabel: paymentMethodLabel,
      customerName: b.customerName,
      customerPhone: b.customerPhone,
      notes: b.notes.isNotEmpty
          ? 'تحويل من حجز #${b.bookingNumber} • ${b.notes}'
          : 'تحويل من حجز #${b.bookingNumber}',
      bookingId: b.id,
    );
    _bookings[idx] = b.copyWith(
      status: BookingStatus.completed,
      convertedSaleId: sale.id,
    );
    notifyListeners();
    await _persist();
    return sale;
  }

  // ---- Receipts & Formatted Text ----
  String buildSaleReceipt(SaleRecord s) {
    final c = _settings.currencySymbol;
    final buf = StringBuffer();
    buf.writeln('🐟 ${_settings.shopName}');
    if (_settings.address.isNotEmpty) buf.writeln(_settings.address);
    if (_settings.phone.isNotEmpty) buf.writeln('هاتف: ${_settings.phone}');
    buf.writeln('══════════════════');
    buf.writeln('فاتورة بيع #${s.invoiceNumber}');
    buf.writeln('التاريخ: ${formatDateTime(s.createdAt)}');
    if (s.customerName.isNotEmpty) buf.writeln('العميل: ${s.customerName}');
    if (s.customerPhone.isNotEmpty) buf.writeln('الجوال: ${s.customerPhone}');
    buf.writeln('طريقة الدفع: ${s.paymentMethodLabel}');
    buf.writeln('──────────────────');
    for (final it in s.items) {
      final prepNote =
          it.prepFee > 0 ? ' (${it.prepLabel} +${formatMoney(it.linePrepTotal, c)})' : (it.prepLabel != 'بدون تجهيز' ? ' (${it.prepLabel})' : '');
      buf.writeln(
        '• ${it.name} — ${formatQty(it.qty)} ${it.unitLabel} × ${formatQty(it.unitPrice)} = ${formatMoney(it.lineFishTotal, c)}$prepNote',
      );
    }
    buf.writeln('──────────────────');
    if (s.prepSubtotal > 0) {
      buf.writeln('قيمة الأسماك: ${formatMoney(s.fishSubtotal, c)}');
      buf.writeln('رسوم التجهيز: ${formatMoney(s.prepSubtotal, c)}');
    }
    if (s.discount > 0) {
      buf.writeln('الخصم: -${formatMoney(s.discount, c)}');
    }
    buf.writeln('الإجمالي: ${formatMoney(s.total, c)}');
    if (s.notes.isNotEmpty) {
      buf.writeln('ملاحظات: ${s.notes}');
    }
    if (_settings.receiptFooter.isNotEmpty) {
      buf.writeln('══════════════════');
      buf.writeln(_settings.receiptFooter);
    }
    return buf.toString();
  }

  String buildBookingReceipt(BookingRecord b) {
    final c = _settings.currencySymbol;
    final buf = StringBuffer();
    buf.writeln('🐟 حجز ${_settings.shopName} #${b.bookingNumber}');
    buf.writeln('الحالة: ${b.status.label}');
    buf.writeln('المصدر: ${b.source == 'customer' ? 'طلب عميل' : 'تسجيل المحل'}');
    buf.writeln('══════════════════');
    buf.writeln('العميل: ${b.customerName}');
    if (b.customerPhone.isNotEmpty) buf.writeln('الجوال: ${b.customerPhone}');
    if (b.pickupTime.isNotEmpty) buf.writeln('موعد الاستلام: ${b.pickupTime}');
    buf.writeln('التاريخ: ${formatDateTime(b.createdAt)}');
    buf.writeln('──────────────────');
    for (final it in b.items) {
      final prepNote =
          it.prepLabel != 'بدون تجهيز' ? ' (${it.prepLabel})' : '';
      buf.writeln(
        '• ${it.name} — ${formatQty(it.qty)} ${it.unitLabel}$prepNote = ${formatMoney(it.lineTotal, c)}',
      );
    }
    buf.writeln('──────────────────');
    buf.writeln('الإجمالي: ${formatMoney(b.total, c)}');
    if (b.deposit > 0) {
      buf.writeln('العربون: ${formatMoney(b.deposit, c)}');
      buf.writeln('المتبقي: ${formatMoney(b.remaining, c)}');
    }
    if (b.paymentMethod == 'vodafone_cash') {
      buf.writeln('الدفع: فودافون كاش');
      buf.writeln(
        'حالة الدفع: ${b.paymentStatus == 'paid' ? 'تم التأكيد' : 'بانتظار التحقق'}',
      );
      if (b.paymentPhone.isNotEmpty) {
        buf.writeln('رقم المحفظة المرسل منها: ${b.paymentPhone}');
      }
      if (b.paymentReference.isNotEmpty) {
        buf.writeln('رقم العملية: ${b.paymentReference}');
      }
    }
    if (b.notes.isNotEmpty) buf.writeln('ملاحظات: ${b.notes}');
    if (_settings.phone.isNotEmpty) {
      buf.writeln('══════════════════');
      buf.writeln('للاستفسار: ${_settings.phone}');
    }
    return buf.toString();
  }
}
