import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/shop_models.dart';

class CloudBookingService {
  final CollectionReference<Map<String, dynamic>> _bookings =
      FirebaseFirestore.instance.collection('bookings');

  Stream<List<BookingRecord>> watchBookings() => _bookings
      .orderBy('createdAt', descending: true)
      .snapshots()
      .map(
        (snapshot) => snapshot.docs
            .map(
              (doc) => BookingRecord.fromJson({
                ...doc.data(),
                'id': doc.id,
              }),
            )
            .toList(),
      );

  Future<void> saveBooking(BookingRecord booking) {
    return _bookings.doc(booking.id).set(booking.toJson());
  }

  Future<void> updateBookingStatus(
    String id,
    BookingStatus status,
  ) {
    return _bookings.doc(id).update({'status': status.id});
  }

  Future<void> updateBookingPayment(
    String id,
    String paymentStatus,
  ) {
    return _bookings.doc(id).update({'paymentStatus': paymentStatus});
  }

  Future<void> deleteBooking(String id) {
    return _bookings.doc(id).delete();
  }
}
