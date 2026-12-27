import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

import '../models/shop_models.dart';
import '../state/shop_store.dart';

class BookingSyncService {
  final ShopStore store;
  final FirebaseFirestore firestore;

  BookingSyncService._({
    required this.store,
    required this.firestore,
  });

  static Future<BookingSyncService?> initialize({
    required ShopStore store,
    required String projectId,
    required String apiKey,
    required String appId,
    required String messagingSenderId,
  }) async {
    if (projectId.isEmpty || apiKey.isEmpty || appId.isEmpty) return null;

    await Firebase.initializeApp(
      options: FirebaseOptions(
        apiKey: apiKey,
        appId: appId,
        messagingSenderId: messagingSenderId,
        projectId: projectId,
      ),
    );
    final auth = FirebaseAuth.instance;
    if (auth.currentUser == null) {
      await auth.signInAnonymously();
    }
    final service = BookingSyncService._(
      store: store,
      firestore: FirebaseFirestore.instance,
    );
    service._listen();
    return service;
  }

  CollectionReference<Map<String, dynamic>> get _bookings =>
      firestore.collection('shops').doc('asmak-farah').collection('bookings');

  void _listen() {
    _bookings.snapshots().listen((snapshot) {
      final bookings = snapshot.docs
          .map((doc) => BookingRecord.fromJson(doc.data()))
          .toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
      store.applyCloudBookings(bookings);
    });
  }

  Future<void> upsert(BookingRecord booking) =>
      _bookings.doc(booking.id).set(booking.toJson(), SetOptions(merge: true));

  Future<void> delete(String bookingId) => _bookings.doc(bookingId).delete();
}
