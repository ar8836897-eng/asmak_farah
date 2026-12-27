import 'package:material_ui/material_ui.dart';

class IconOption {
  final String key;
  final String label;
  final IconData icon;
  const IconOption(this.key, this.label, this.icon);
}

const List<IconOption> appIconOptions = [
  IconOption('fish', 'سمك', Icons.set_meal_rounded),
  IconOption('water', 'بحري', Icons.waves_rounded),
  IconOption('restaurant', 'مجهز', Icons.restaurant_rounded),
  IconOption('ice', 'مجمد', Icons.ac_unit_rounded),
  IconOption('star', 'مميز', Icons.workspace_premium_rounded),
  IconOption('bag', 'مشتريات', Icons.shopping_bag_rounded),
  IconOption('bolt', 'كهرباء', Icons.bolt_rounded),
  IconOption('home', 'إيجار', Icons.store_rounded),
  IconOption('people', 'رواتب', Icons.groups_rounded),
  IconOption('box', 'تغليف', Icons.inventory_2_rounded),
  IconOption('receipt', 'أخرى', Icons.receipt_long_rounded),
  IconOption('local_shipping', 'توصيل', Icons.local_shipping_rounded),
];

IconData iconFromKey(String key) {
  for (final opt in appIconOptions) {
    if (opt.key == key) return opt.icon;
  }
  return Icons.set_meal_rounded;
}

class FishCategory {
  final String id;
  final String name;
  final String iconKey;
  final int colorValue;
  final bool enabled;

  const FishCategory({
    required this.id,
    required this.name,
    this.iconKey = 'fish',
    this.colorValue = 0xFF11546E,
    this.enabled = true,
  });

  IconData get icon => iconFromKey(iconKey);
  Color get color => Color(colorValue);

  FishCategory copyWith({
    String? id,
    String? name,
    String? iconKey,
    int? colorValue,
    bool? enabled,
  }) =>
      FishCategory(
        id: id ?? this.id,
        name: name ?? this.name,
        iconKey: iconKey ?? this.iconKey,
        colorValue: colorValue ?? this.colorValue,
        enabled: enabled ?? this.enabled,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'iconKey': iconKey,
        'colorValue': colorValue,
        'enabled': enabled,
      };

  factory FishCategory.fromJson(Map<String, dynamic> json) => FishCategory(
        id: json['id'] as String? ?? '',
        name: json['name'] as String? ?? '',
        iconKey: json['iconKey'] as String? ?? 'fish',
        colorValue: (json['colorValue'] as num?)?.toInt() ?? 0xFF11546E,
        enabled: json['enabled'] as bool? ?? true,
      );
}

class UnitOption {
  final String id;
  final String name;
  final bool enabled;

  const UnitOption({
    required this.id,
    required this.name,
    this.enabled = true,
  });

  UnitOption copyWith({String? id, String? name, bool? enabled}) => UnitOption(
        id: id ?? this.id,
        name: name ?? this.name,
        enabled: enabled ?? this.enabled,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'enabled': enabled,
      };

  factory UnitOption.fromJson(Map<String, dynamic> json) => UnitOption(
        id: json['id'] as String? ?? '',
        name: json['name'] as String? ?? '',
        enabled: json['enabled'] as bool? ?? true,
      );
}

class PrepOption {
  final String id;
  final String name;
  final double fee;
  final bool enabled;

  const PrepOption({
    required this.id,
    required this.name,
    this.fee = 0,
    this.enabled = true,
  });

  PrepOption copyWith({String? id, String? name, double? fee, bool? enabled}) =>
      PrepOption(
        id: id ?? this.id,
        name: name ?? this.name,
        fee: fee ?? this.fee,
        enabled: enabled ?? this.enabled,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'fee': fee,
        'enabled': enabled,
      };

  factory PrepOption.fromJson(Map<String, dynamic> json) => PrepOption(
        id: json['id'] as String? ?? '',
        name: json['name'] as String? ?? '',
        fee: (json['fee'] as num?)?.toDouble() ?? 0,
        enabled: json['enabled'] as bool? ?? true,
      );
}

class PaymentMethodOption {
  final String id;
  final String name;
  final bool enabled;

  const PaymentMethodOption({
    required this.id,
    required this.name,
    this.enabled = true,
  });

  PaymentMethodOption copyWith({String? id, String? name, bool? enabled}) =>
      PaymentMethodOption(
        id: id ?? this.id,
        name: name ?? this.name,
        enabled: enabled ?? this.enabled,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'enabled': enabled,
      };

  factory PaymentMethodOption.fromJson(Map<String, dynamic> json) =>
      PaymentMethodOption(
        id: json['id'] as String? ?? '',
        name: json['name'] as String? ?? '',
        enabled: json['enabled'] as bool? ?? true,
      );
}

class ExpenseCategory {
  final String id;
  final String name;
  final String iconKey;
  final int colorValue;
  final bool enabled;

  const ExpenseCategory({
    required this.id,
    required this.name,
    this.iconKey = 'receipt',
    this.colorValue = 0xFFDC2626,
    this.enabled = true,
  });

  IconData get icon => iconFromKey(iconKey);
  Color get color => Color(colorValue);

  ExpenseCategory copyWith({
    String? id,
    String? name,
    String? iconKey,
    int? colorValue,
    bool? enabled,
  }) =>
      ExpenseCategory(
        id: id ?? this.id,
        name: name ?? this.name,
        iconKey: iconKey ?? this.iconKey,
        colorValue: colorValue ?? this.colorValue,
        enabled: enabled ?? this.enabled,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'iconKey': iconKey,
        'colorValue': colorValue,
        'enabled': enabled,
      };

  factory ExpenseCategory.fromJson(Map<String, dynamic> json) =>
      ExpenseCategory(
        id: json['id'] as String? ?? '',
        name: json['name'] as String? ?? '',
        iconKey: json['iconKey'] as String? ?? 'receipt',
        colorValue: (json['colorValue'] as num?)?.toInt() ?? 0xFFDC2626,
        enabled: json['enabled'] as bool? ?? true,
      );
}

class FishItem {
  final String id;
  final String name;
  final String categoryId;
  final String unitId;
  final String unitLabel;
  final double price;
  final double? costPrice;
  final String description;
  final bool available;
  final bool visibleToCustomers;
  final bool featured;

  const FishItem({
    required this.id,
    required this.name,
    required this.categoryId,
    required this.unitId,
    required this.unitLabel,
    required this.price,
    this.costPrice,
    this.description = '',
    this.available = true,
    this.visibleToCustomers = true,
    this.featured = false,
  });

  FishItem copyWith({
    String? id,
    String? name,
    String? categoryId,
    String? unitId,
    String? unitLabel,
    double? price,
    double? costPrice,
    String? description,
    bool? available,
    bool? visibleToCustomers,
    bool? featured,
  }) =>
      FishItem(
        id: id ?? this.id,
        name: name ?? this.name,
        categoryId: categoryId ?? this.categoryId,
        unitId: unitId ?? this.unitId,
        unitLabel: unitLabel ?? this.unitLabel,
        price: price ?? this.price,
        costPrice: costPrice ?? this.costPrice,
        description: description ?? this.description,
        available: available ?? this.available,
        visibleToCustomers: visibleToCustomers ?? this.visibleToCustomers,
        featured: featured ?? this.featured,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'categoryId': categoryId,
        'unitId': unitId,
        'unitLabel': unitLabel,
        'price': price,
        'costPrice': costPrice,
        'description': description,
        'available': available,
        'visibleToCustomers': visibleToCustomers,
        'featured': featured,
      };

  factory FishItem.fromJson(Map<String, dynamic> json) => FishItem(
        id: json['id'] as String? ?? '',
        name: json['name'] as String? ?? '',
        categoryId: json['categoryId'] as String? ?? 'sea',
        unitId: json['unitId'] as String? ?? 'kg',
        unitLabel: json['unitLabel'] as String? ?? 'كجم',
        price: (json['price'] as num?)?.toDouble() ?? 0,
        costPrice: (json['costPrice'] as num?)?.toDouble(),
        description: json['description'] as String? ?? '',
        available: json['available'] as bool? ?? true,
        visibleToCustomers: json['visibleToCustomers'] as bool? ?? true,
        featured: json['featured'] as bool? ?? false,
      );
}

class SaleItem {
  final String fishId;
  final String name;
  final String unitLabel;
  final double qty;
  final double unitPrice;
  final String prepId;
  final String prepLabel;
  final double prepFee;

  const SaleItem({
    required this.fishId,
    required this.name,
    required this.unitLabel,
    required this.qty,
    required this.unitPrice,
    this.prepId = 'none',
    this.prepLabel = 'بدون تجهيز',
    this.prepFee = 0,
  });

  double get lineFishTotal => qty * unitPrice;
  double get linePrepTotal => qty * prepFee;
  double get lineTotal => lineFishTotal + linePrepTotal;

  SaleItem copyWith({
    String? fishId,
    String? name,
    String? unitLabel,
    double? qty,
    double? unitPrice,
    String? prepId,
    String? prepLabel,
    double? prepFee,
  }) =>
      SaleItem(
        fishId: fishId ?? this.fishId,
        name: name ?? this.name,
        unitLabel: unitLabel ?? this.unitLabel,
        qty: qty ?? this.qty,
        unitPrice: unitPrice ?? this.unitPrice,
        prepId: prepId ?? this.prepId,
        prepLabel: prepLabel ?? this.prepLabel,
        prepFee: prepFee ?? this.prepFee,
      );

  Map<String, dynamic> toJson() => {
        'fishId': fishId,
        'name': name,
        'unitLabel': unitLabel,
        'qty': qty,
        'unitPrice': unitPrice,
        'prepId': prepId,
        'prepLabel': prepLabel,
        'prepFee': prepFee,
      };

  factory SaleItem.fromJson(Map<String, dynamic> json) => SaleItem(
        fishId: json['fishId'] as String? ?? '',
        name: json['name'] as String? ?? '',
        unitLabel: json['unitLabel'] as String? ?? 'كجم',
        qty: (json['qty'] as num?)?.toDouble() ?? 1,
        unitPrice: (json['unitPrice'] as num?)?.toDouble() ?? 0,
        prepId: json['prepId'] as String? ?? 'none',
        prepLabel: json['prepLabel'] as String? ?? 'بدون تجهيز',
        prepFee: (json['prepFee'] as num?)?.toDouble() ?? 0,
      );
}

class SaleRecord {
  final String id;
  final int invoiceNumber;
  final List<SaleItem> items;
  final double discount;
  final String paymentMethodId;
  final String paymentMethodLabel;
  final String customerName;
  final String customerPhone;
  final String notes;
  final DateTime createdAt;
  final String? bookingId;

  const SaleRecord({
    required this.id,
    required this.invoiceNumber,
    required this.items,
    this.discount = 0,
    required this.paymentMethodId,
    required this.paymentMethodLabel,
    this.customerName = '',
    this.customerPhone = '',
    this.notes = '',
    required this.createdAt,
    this.bookingId,
  });

  double get fishSubtotal => items.fold(0.0, (s, e) => s + e.lineFishTotal);
  double get prepSubtotal => items.fold(0.0, (s, e) => s + e.linePrepTotal);
  double get total {
    final raw = fishSubtotal + prepSubtotal - discount;
    return raw < 0 ? 0 : raw;
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'invoiceNumber': invoiceNumber,
        'items': items.map((e) => e.toJson()).toList(),
        'discount': discount,
        'paymentMethodId': paymentMethodId,
        'paymentMethodLabel': paymentMethodLabel,
        'customerName': customerName,
        'customerPhone': customerPhone,
        'notes': notes,
        'createdAt': createdAt.toIso8601String(),
        'bookingId': bookingId,
      };

  factory SaleRecord.fromJson(Map<String, dynamic> json) => SaleRecord(
        id: json['id'] as String? ?? '',
        invoiceNumber: (json['invoiceNumber'] as num?)?.toInt() ?? 1,
        items: (json['items'] as List<dynamic>? ?? [])
            .map((e) => SaleItem.fromJson(e as Map<String, dynamic>))
            .toList(),
        discount: (json['discount'] as num?)?.toDouble() ?? 0,
        paymentMethodId: json['paymentMethodId'] as String? ?? 'cash',
        paymentMethodLabel: json['paymentMethodLabel'] as String? ?? 'نقدي',
        customerName: json['customerName'] as String? ?? '',
        customerPhone: json['customerPhone'] as String? ?? '',
        notes: json['notes'] as String? ?? '',
        createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
            DateTime.now(),
        bookingId: json['bookingId'] as String?,
      );
}

class ExpenseRecord {
  final String id;
  final String categoryId;
  final String categoryName;
  final String title;
  final double amount;
  final String notes;
  final DateTime createdAt;

  const ExpenseRecord({
    required this.id,
    required this.categoryId,
    required this.categoryName,
    required this.title,
    required this.amount,
    this.notes = '',
    required this.createdAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'categoryId': categoryId,
        'categoryName': categoryName,
        'title': title,
        'amount': amount,
        'notes': notes,
        'createdAt': createdAt.toIso8601String(),
      };

  factory ExpenseRecord.fromJson(Map<String, dynamic> json) => ExpenseRecord(
        id: json['id'] as String? ?? '',
        categoryId: json['categoryId'] as String? ?? 'other',
        categoryName: json['categoryName'] as String? ?? 'أخرى',
        title: json['title'] as String? ?? '',
        amount: (json['amount'] as num?)?.toDouble() ?? 0,
        notes: json['notes'] as String? ?? '',
        createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
            DateTime.now(),
      );
}

enum BookingStatus {
  pending,
  confirmed,
  ready,
  completed,
  cancelled,
}

extension BookingStatusX on BookingStatus {
  String get label {
    switch (this) {
      case BookingStatus.pending:
        return 'قيد الانتظار';
      case BookingStatus.confirmed:
        return 'مؤكد';
      case BookingStatus.ready:
        return 'جاهز للاستلام';
      case BookingStatus.completed:
        return 'مكتمل';
      case BookingStatus.cancelled:
        return 'ملغي';
    }
  }

  Color get color {
    switch (this) {
      case BookingStatus.pending:
        return const Color(0xFFD97706);
      case BookingStatus.confirmed:
        return const Color(0xFF0E6BA8);
      case BookingStatus.ready:
        return const Color(0xFF0F766E);
      case BookingStatus.completed:
        return const Color(0xFF15803D);
      case BookingStatus.cancelled:
        return const Color(0xFFDC2626);
    }
  }

  String get id => name;

  static BookingStatus fromId(String? value) {
    for (final s in BookingStatus.values) {
      if (s.name == value) return s;
    }
    return BookingStatus.pending;
  }
}

class BookingMessage {
  final String id;
  final String text;
  final String sender; // 'customer' or 'shop'
  final DateTime createdAt;

  const BookingMessage({
    required this.id,
    required this.text,
    required this.sender,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'text': text,
        'sender': sender,
        'createdAt': createdAt.toIso8601String(),
      };

  factory BookingMessage.fromJson(Map<String, dynamic> json) => BookingMessage(
        id: json['id'] as String? ?? '',
        text: json['text'] as String? ?? '',
        sender: json['sender'] as String? ?? 'customer',
        createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
            DateTime.now(),
      );
}

class BookingRecord {
  final String id;
  final int bookingNumber;
  final List<SaleItem> items;
  final String customerName;
  final String customerPhone;
  final String pickupTime;
  final String notes;
  final BookingStatus status;
  final String source; // 'customer' or 'shop'
  final double deposit;
  final String paymentMethod;
  final String paymentStatus;
  final String paymentReference;
  final String paymentPhone;
  final DateTime createdAt;
  final String? convertedSaleId;
  final List<BookingMessage> messages;
  final String customerUid;

  const BookingRecord({
    required this.id,
    required this.bookingNumber,
    required this.items,
    required this.customerName,
    this.customerPhone = '',
    this.pickupTime = '',
    this.notes = '',
    this.status = BookingStatus.pending,
    this.source = 'shop',
    this.deposit = 0,
    this.paymentMethod = 'cash',
    this.paymentStatus = 'unpaid',
    this.paymentReference = '',
    this.paymentPhone = '',
    required this.createdAt,
    this.convertedSaleId,
    this.messages = const [],
    this.customerUid = '',
  });

  double get fishSubtotal => items.fold(0.0, (s, e) => s + e.lineFishTotal);
  double get prepSubtotal => items.fold(0.0, (s, e) => s + e.linePrepTotal);
  double get total => fishSubtotal + prepSubtotal;
  double get remaining => (total - deposit) < 0 ? 0 : (total - deposit);

  BookingRecord copyWith({
    BookingStatus? status,
    String? convertedSaleId,
    double? deposit,
    String? pickupTime,
    String? notes,
    String? paymentMethod,
    String? paymentStatus,
    String? paymentReference,
    String? paymentPhone,
    List<BookingMessage>? messages,
    String? customerUid,
  }) =>
      BookingRecord(
        id: id,
        bookingNumber: bookingNumber,
        items: items,
        customerName: customerName,
        customerPhone: customerPhone,
        pickupTime: pickupTime ?? this.pickupTime,
        notes: notes ?? this.notes,
        status: status ?? this.status,
        source: source,
        deposit: deposit ?? this.deposit,
        paymentMethod: paymentMethod ?? this.paymentMethod,
        paymentStatus: paymentStatus ?? this.paymentStatus,
        paymentReference: paymentReference ?? this.paymentReference,
        paymentPhone: paymentPhone ?? this.paymentPhone,
        createdAt: createdAt,
        convertedSaleId: convertedSaleId ?? this.convertedSaleId,
        messages: messages ?? this.messages,
        customerUid: customerUid ?? this.customerUid,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'bookingNumber': bookingNumber,
        'items': items.map((e) => e.toJson()).toList(),
        'customerName': customerName,
        'customerPhone': customerPhone,
        'pickupTime': pickupTime,
        'notes': notes,
        'status': status.id,
        'source': source,
        'deposit': deposit,
        'paymentMethod': paymentMethod,
        'paymentStatus': paymentStatus,
        'paymentReference': paymentReference,
        'paymentPhone': paymentPhone,
        'createdAt': createdAt.toIso8601String(),
        'convertedSaleId': convertedSaleId,
        'messages': messages.map((e) => e.toJson()).toList(),
        'customerUid': customerUid,
      };

  factory BookingRecord.fromJson(Map<String, dynamic> json) => BookingRecord(
        id: json['id'] as String? ?? '',
        bookingNumber: (json['bookingNumber'] as num?)?.toInt() ?? 1,
        items: (json['items'] as List<dynamic>? ?? [])
            .map((e) => SaleItem.fromJson(e as Map<String, dynamic>))
            .toList(),
        customerName: json['customerName'] as String? ?? '',
        customerPhone: json['customerPhone'] as String? ?? '',
        pickupTime: json['pickupTime'] as String? ?? '',
        notes: json['notes'] as String? ?? '',
        status: BookingStatusX.fromId(json['status'] as String?),
        source: json['source'] as String? ?? 'shop',
        deposit: (json['deposit'] as num?)?.toDouble() ?? 0,
        paymentMethod: json['paymentMethod'] as String? ?? 'cash',
        paymentStatus: json['paymentStatus'] as String? ?? 'unpaid',
        paymentReference: json['paymentReference'] as String? ?? '',
        paymentPhone: json['paymentPhone'] as String? ?? '',
        createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
            DateTime.now(),
        convertedSaleId: json['convertedSaleId'] as String?,
        messages: (json['messages'] as List<dynamic>? ?? [])
            .map((e) => BookingMessage.fromJson(e as Map<String, dynamic>))
            .toList(),
        customerUid: json['customerUid'] as String? ?? '',
      );
}

class ShopSettings {
  final String shopName;
  final String phone;
  final String address;
  final String currencySymbol;
  final String receiptFooter;
  final String vodafoneCashNumber;
  final bool darkMode;
  final int primaryColorValue;
  final bool ownerPinEnabled;
  final String ownerPin;
  final int nextInvoiceNumber;
  final int nextBookingNumber;

  const ShopSettings({
    this.shopName = 'أسماك فرح',
    this.phone = '0500000000',
    this.address = 'الواجهة البحرية - سوق السمك الطازج',
    this.currencySymbol = 'ر.س',
    this.receiptFooter = 'شكراً لتعاملكم مع أسماك فرح - نتطلع لخدمتكم دائماً',
    this.vodafoneCashNumber = '00201011802941',
    this.darkMode = false,
    this.primaryColorValue = 0xFF11546E,
    this.ownerPinEnabled = false,
    this.ownerPin = '1234',
    this.nextInvoiceNumber = 1001,
    this.nextBookingNumber = 201,
  });

  ShopSettings copyWith({
    String? shopName,
    String? phone,
    String? address,
    String? currencySymbol,
    String? receiptFooter,
    String? vodafoneCashNumber,
    bool? darkMode,
    int? primaryColorValue,
    bool? ownerPinEnabled,
    String? ownerPin,
    int? nextInvoiceNumber,
    int? nextBookingNumber,
  }) =>
      ShopSettings(
        shopName: shopName ?? this.shopName,
        phone: phone ?? this.phone,
        address: address ?? this.address,
        currencySymbol: currencySymbol ?? this.currencySymbol,
        receiptFooter: receiptFooter ?? this.receiptFooter,
        vodafoneCashNumber: vodafoneCashNumber ?? this.vodafoneCashNumber,
        darkMode: darkMode ?? this.darkMode,
        primaryColorValue: primaryColorValue ?? this.primaryColorValue,
        ownerPinEnabled: ownerPinEnabled ?? this.ownerPinEnabled,
        ownerPin: ownerPin ?? this.ownerPin,
        nextInvoiceNumber: nextInvoiceNumber ?? this.nextInvoiceNumber,
        nextBookingNumber: nextBookingNumber ?? this.nextBookingNumber,
      );

  Map<String, dynamic> toJson() => {
        'shopName': shopName,
        'phone': phone,
        'address': address,
        'currencySymbol': currencySymbol,
        'receiptFooter': receiptFooter,
        'vodafoneCashNumber': vodafoneCashNumber,
        'darkMode': darkMode,
        'primaryColorValue': primaryColorValue,
        'ownerPinEnabled': ownerPinEnabled,
        'ownerPin': ownerPin,
        'nextInvoiceNumber': nextInvoiceNumber,
        'nextBookingNumber': nextBookingNumber,
      };

  factory ShopSettings.fromJson(Map<String, dynamic> json) => ShopSettings(
        shopName: json['shopName'] as String? ?? 'أسماك فرح',
        phone: json['phone'] as String? ?? '',
        address: json['address'] as String? ?? '',
        currencySymbol: json['currencySymbol'] as String? ?? 'ر.س',
        receiptFooter: json['receiptFooter'] as String? ??
            'شكراً لتعاملكم مع أسماك فرح',
        vodafoneCashNumber:
            json['vodafoneCashNumber'] as String? ?? '00201011802941',
        darkMode: json['darkMode'] as bool? ?? false,
        primaryColorValue:
            (json['primaryColorValue'] as num?)?.toInt() ?? 0xFF11546E,
        ownerPinEnabled: json['ownerPinEnabled'] as bool? ?? false,
        ownerPin: json['ownerPin'] as String? ?? '1234',
        nextInvoiceNumber: (json['nextInvoiceNumber'] as num?)?.toInt() ?? 1001,
        nextBookingNumber: (json['nextBookingNumber'] as num?)?.toInt() ?? 201,
      );
}
