import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// Thrown when the current user doesn't have enough balance to
/// complete a debit (bill payment, shop purchase, etc).
class InsufficientBalanceException implements Exception {
  final String message;
  InsufficientBalanceException([this.message = 'Saldo tidak mencukupi']);

  @override
  String toString() => message;
}

/// Handles debits that only ever touch the CURRENT user's own balance
/// (bill payments, shop purchases, top-ups). Because it never writes
/// to another user's document, it works fine under Firestore rules
/// that only allow a user to write their own /users/{uid} doc.
///
/// This is intentionally different from a peer-to-peer transfer
/// (see qr_payment.dart's _makePayment), which updates two different
/// users' balances at once and therefore needs looser rules or,
/// ideally, a Cloud Function in a production app.
class WalletService {
  WalletService._();

  static Future<Map<String, dynamic>> debitBalance({
    required double amount,
    required String description,
    required String category,
    String? note,
  }) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      throw Exception('User not logged in');
    }

    final firestore = FirebaseFirestore.instance;
    final userRef = firestore.collection('users').doc(user.uid);

    final userSnap = await userRef.get();
    final currentBalance = (userSnap.data()?['account_balance'] ?? 0.0) as num;

    if (currentBalance < amount) {
      throw InsufficientBalanceException();
    }

    final transactionRef = firestore.collection('transactions').doc();

    final data = <String, dynamic>{
      'userId': user.uid,
      'type': 'debit',
      'amount': amount,
      'description': description,
      'category': category,
      'note': note,
      'timestamp': FieldValue.serverTimestamp(),
    };

    final batch = firestore.batch();
    batch.update(userRef, {'account_balance': currentBalance - amount});
    batch.set(transactionRef, data);
    await batch.commit();

    // Return a copy with a real (local) Timestamp instead of the
    // FieldValue sentinel, so a receipt screen can render it right
    // away without waiting for the server round-trip.
    return {
      ...data,
      'timestamp': Timestamp.fromDate(DateTime.now()),
      '_docId': transactionRef.id,
    };
  }
}
