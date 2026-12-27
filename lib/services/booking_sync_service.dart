import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

import '../models/shop_models.dart';
import '../state/shop_store.dart';

class BookingSyncService {
  final ShopStore store;
  final FirebaseFirestore firestore;
  final FirebaseAuth auth;
  StreamSubscription<User?>? _authSubscription;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _bookingSubscription;

  BookingSyncService._({
    required this.store,
    required this.firestore,
    required this.auth,
  });

  static Future<BookingSyncService?> initialize({
    required ShopStore store,
    required String projectId,
    required String apiKey,
    required String appId,
    required String messagingSenderId,
  }) async {
    try {
      if (Firebase.apps.isEmpty) {
        if (projectId.isEmpty || apiKey.isEmpty || appId.isEmpty) return null;
        await Firebase.initializeApp(
          options: FirebaseOptions(
            apiKey: apiKey,
            appId: appId,
            authDomain: 'farah-fish-74a5f.firebaseapp.com',
            messagingSenderId: messagingSenderId,
            projectId: projectId,
            storageBucket: 'farah-fish-74a5f.firebasestorage.app',
          ),
        );
      }
      final auth = FirebaseAuth.instance;
      if (auth.currentUser == null) {
        await auth.signInAnonymously();
      }
      final service = BookingSyncService._(
        store: store,
        firestore: FirebaseFirestore.instance,
        auth: auth,
      );
      service._listen();
      return service;
    } catch (error) {
      debugPrint('Firebase booking sync unavailable: $error');
      return null;
    }
  }

  CollectionReference<Map<String, dynamic>> get _bookings =>
      firestore.collection('shops').doc('asmak-farah').collection('bookings');

  Future<bool> isOwner(String uid) async {
    final owner = await firestore
        .collection('shops')
        .doc('asmak-farah')
        .collection('owners')
        .doc(uid)
        .get();
    return owner.exists;
  }

  void _listen() {
    _authSubscription = auth.userChanges().listen((user) async {
      try {
        await _bookingSubscription?.cancel();
        if (user == null) {
          store.applyCloudBookings([]);
          return;
        }
        final owner = await isOwner(user.uid);
        final query = owner
            ? _bookings
            : _bookings.where('customerUid', isEqualTo: user.uid);
        _bookingSubscription = query.snapshots().listen(
          (snapshot) {
            final bookings = snapshot.docs
                .map((doc) => BookingRecord.fromJson(doc.data()))
                .toList()
              ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
            store.applyCloudBookings(bookings);
          },
          onError: (Object error) {
            debugPrint('Unable to receive cloud bookings: $error');
          },
        );
      } catch (error) {
        debugPrint('Unable to update cloud booking access: $error');
      }
    });
  }

  Future<void> upsert(BookingRecord booking) {
    final user = auth.currentUser;
    if (user == null) {
      throw StateError('Sign in before syncing a booking.');
    }
    final data = booking.toJson();
    if (booking.source == 'customer') {
      data['customerUid'] = user.uid;
    }
    return _bookings.doc(booking.id).set(data, SetOptions(merge: true));
  }

  Future<void> delete(String bookingId) => _bookings.doc(bookingId).delete();

  Future<void> signInOwner({
    required String email,
    required String password,
  }) async {
    await auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  Future<void> dispose() async {
    await _authSubscription?.cancel();
    await _bookingSubscription?.cancel();
  }
}
