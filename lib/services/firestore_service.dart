import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/user_model.dart';
import '../models/expense_model.dart';

class FirestoreService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  FirestoreService() {
    _db.settings = const Settings(
      persistenceEnabled: true,
      cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
    );
  }

  // ─── Authentication ───────────────────────────────────────

  /// Sign in with email and password
  Future<bool> signIn(String email, String password) async {
    try {
      await _auth.signInWithEmailAndPassword(email: email, password: password);
      return true;
    } catch (e) {
      return false;
    }
  }

  /// Sign out
  Future<void> signOut() async {
    await _auth.signOut();
  }

  /// Stream of current Firebase Auth user changes
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  /// Get the current logged-in user ID
  String? get currentUserId => _auth.currentUser?.uid;

  // ─── Users ──────────────────────────────────────────────

  /// Stream all users in the flat
  Stream<List<UserModel>> getUsers() {
    return _db.collection('users').snapshots().map((snapshot) {
      return snapshot.docs
          .map((doc) => UserModel.fromMap(doc.data(), doc.id))
          .toList();
    });
  }

  /// Fetch a single user by ID
  Future<UserModel?> getUser(String uid) async {
    try {
      final doc = await _db.collection('users').doc(uid).get();
      if (doc.exists && doc.data() != null) {
        return UserModel.fromMap(doc.data()!, doc.id);
      }
    } catch (e) {
      // If error occurs (e.g. offline and not in cache), we might want to try cache explicitly
      try {
        final doc = await _db.collection('users').doc(uid).get(const GetOptions(source: Source.cache));
        if (doc.exists && doc.data() != null) {
          return UserModel.fromMap(doc.data()!, doc.id);
        }
      } catch (_) {
        // Truly not available
      }
    }
    return null;
  }

  /// Create a new user profile in Firestore
  Future<void> createUser(UserModel user) async {
    await _db.collection('users').doc(user.id).set(user.toMap());
  }

  // ─── Expenses ───────────────────────────────────────────

  /// Stream all expenses, ordered by newest first
  Stream<List<ExpenseModel>> getExpenses() {
    return _db
        .collection('expenses')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => ExpenseModel.fromMap(doc.data(), doc.id))
          .toList();
    });
  }

  /// Add a new expense (starts as pending)
  Future<void> addExpense(ExpenseModel expense) async {
    await _db.collection('expenses').doc(expense.id).set(expense.toMap());
  }

  /// Update the status of an expense (Approve/Reject)
  Future<void> updateExpenseStatus(String expenseId, ExpenseStatus status) async {
    await _db.collection('expenses').doc(expenseId).update({
      'status': status.name,
    });
  }

  /// Update full expense details
  Future<void> updateExpense(ExpenseModel expense) async {
    await _db.collection('expenses').doc(expense.id).update(expense.toMap());
  }

  /// Delete an expense permanently
  Future<void> deleteExpense(String expenseId) async {
    await _db.collection('expenses').doc(expenseId).delete();
  }
}
