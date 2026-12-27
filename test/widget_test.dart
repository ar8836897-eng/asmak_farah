import 'package:asmak_farah/main.dart';
import 'package:asmak_farah/models/shop_models.dart';
import 'package:asmak_farah/screens/catalog_screen.dart';
import 'package:asmak_farah/screens/reports_screen.dart';
import 'package:asmak_farah/services/format_helpers.dart';
import 'package:asmak_farah/state/shop_store.dart';
import 'package:asmak_farah/theme/app_theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('formatQty', () {
    test('formats whole numbers and trims trailing zeros safely', () {
      expect(formatQty(0), '0');
      expect(formatQty(2.0), '2');
      expect(formatQty(2.001), '2');
      expect(formatQty(1.50), '1.5');
      expect(formatQty(1.25), '1.25');
      expect(formatQty(12.345), '12.35');
      expect(formatQty(100.00), '100');
    });
  });

  group('AppTheme', () {
    test('ledgerColor reflects profit/expense/neutral semantics', () {
      expect(AppTheme.ledgerColor(value: 0), AppTheme.oceanTeal);
      expect(
        AppTheme.ledgerColor(value: 0, neutralOnZero: false),
        AppTheme.profitGreen,
      );
      expect(AppTheme.ledgerColor(value: 50), AppTheme.profitGreen);
      expect(AppTheme.ledgerColor(value: -10), AppTheme.expenseRed);
    });
  });

  group('ShopStore', () {
    test('booking customer ownership survives JSON serialization', () {
      final booking = BookingRecord(
        id: 'booking-test',
        bookingNumber: 1,
        items: const [],
        customerName: 'عميل اختبار',
        customerUid: 'customer-uid',
        createdAt: DateTime.utc(2026, 1, 1),
      );

      final restored = BookingRecord.fromJson(booking.toJson());

      expect(restored.customerUid, 'customer-uid');
    });

    test('seeds demo data and supports CRUD and booking conversion', () async {
      final store = ShopStore();
      await store.load();
      expect(store.fishCatalog, isNotEmpty);
      expect(store.sales, isNotEmpty);

      final item = FishItem(
        id: store.newId('fish'),
        name: 'زبيدي كويتي',
        categoryId: 'sea',
        unitId: 'kg',
        unitLabel: 'كجم',
        price: 130,
        costPrice: 95,
      );
      await store.saveFishItem(item);
      expect(store.fishById(item.id)?.name, 'زبيدي كويتي');

      await store.toggleFishAvailability(item.id);
      expect(store.fishById(item.id)?.available, isFalse);

      final booking = await store.addBooking(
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
        ],
        customerName: 'عميل اختبار',
        customerPhone: '0501112222',
        source: 'customer',
      );
      expect(booking.total, 200);

      final sale = await store.convertBookingToSale(
        booking.id,
        paymentMethodId: 'cash',
        paymentMethodLabel: 'نقدي',
      );
      expect(sale, isNotNull);
      expect(sale!.total, 200);
      expect(
        store.bookings.firstWhere((b) => b.id == booking.id).status,
        BookingStatus.completed,
      );

      await store.addBookingMessage(
        bookingId: booking.id,
        text: 'متى يكون الطلب جاهزاً؟',
        sender: 'customer',
      );
      await store.addBookingMessage(
        bookingId: booking.id,
        text: 'سيكون جاهزاً اليوم مساءً',
        sender: 'shop',
      );
      expect(
        store.bookings
            .firstWhere((b) => b.id == booking.id)
            .messages
            .length,
        2,
      );
    });
  });

  testWidgets('App launches in RTL and renders Catalog & Reports screens',
      (tester) async {
    final store = ShopStore();
    await store.load();

    await tester.pumpWidget(AsmakFarahApp(store: store));
    await tester.pumpAndSettle();

    expect(find.text('أسماك فرح'), findsOneWidget);
    expect(find.text('ملخص اليوم'), findsOneWidget);

    await tester.tap(find.text('الأصناف'));
    await tester.pumpAndSettle();
    expect(find.byType(CatalogScreen), findsOneWidget);
    expect(find.text('أصناف الأسماك والأسعار'), findsOneWidget);

    await tester.tap(find.text('المزيد'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('التقارير والأرباح'));
    await tester.pumpAndSettle();
    expect(find.byType(ReportsScreen), findsOneWidget);
    expect(find.text('صافي الربح'), findsOneWidget);
  });
}
