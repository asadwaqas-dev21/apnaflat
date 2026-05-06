import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import '../models/user_model.dart';
import '../models/expense_model.dart';
import '../services/firestore_service.dart';

class AppProvider extends ChangeNotifier {
  final FirestoreService _db = FirestoreService();

  UserModel? _currentUser;
  List<UserModel> _allUsers = [];
  List<ExpenseModel> _allExpenses = [];
  bool _isOffline = false;

  StreamSubscription? _authSub;
  StreamSubscription? _usersSub;
  StreamSubscription? _expensesSub;
  StreamSubscription? _connectivitySub;

  AppProvider() {
    _initStreams();
    _initConnectivity();
  }

  void _initConnectivity() {
    _connectivitySub = Connectivity().onConnectivityChanged.listen((List<ConnectivityResult> results) {
      // If any result is none, we are offline. 
      // Note: In newer connectivity_plus, it returns a list of results.
      _isOffline = results.contains(ConnectivityResult.none);
      notifyListeners();
    });
  }

  void _initStreams() {
    // 1. Listen to Auth changes
    _authSub = _db.authStateChanges.listen((firebaseUser) async {
      if (firebaseUser == null) {
        _currentUser = null;
        notifyListeners();
      } else {
        // Try to fetch profile
        var profile = await _db.getUser(firebaseUser.uid);

        // If profile is missing (first time login), create it
        if (profile == null) {
          final isMe = firebaseUser.email == 'asadkambo2021@gmail.com';
          profile = UserModel(
            id: firebaseUser.uid,
            name: isMe
                ? 'Asad Waqas'
                : (firebaseUser.displayName ?? 'New Member'),
            email: firebaseUser.email ?? '',
            role: isMe ? UserRole.admin : UserRole.member,
          );
          await _db.createUser(profile);
        }

        _currentUser = profile;
        notifyListeners();
      }
    });

    // 2. Listen to Users collection
    _usersSub = _db.getUsers().listen((users) {
      _allUsers = users;
      // Refresh current user if it updated
      if (_currentUser != null) {
        try {
          _currentUser = users.firstWhere((u) => u.id == _currentUser!.id);
        } catch (_) {}
      }
      notifyListeners();
    });

    // 3. Listen to Expenses collection
    _expensesSub = _db.getExpenses().listen((expenses) {
      _allExpenses = expenses;
      notifyListeners();
    });
  }

  @override
  void dispose() {
    _authSub?.cancel();
    _usersSub?.cancel();
    _expensesSub?.cancel();
    _connectivitySub?.cancel();
    super.dispose();
  }

  bool get isOffline => _isOffline;

  // ─── Auth Actions ─────────────────────────────────────────

  bool get isLoggedIn => _currentUser != null;
  UserModel? get currentUser => _currentUser;
  bool get isAdmin => _currentUser?.isAdmin ?? false;

  Future<bool> login(String email, String password) async {
    return await _db.signIn(email, password);
  }

  Future<void> logout() async {
    await _db.signOut();
  }

  // ─── Data Access ────────────────────────────────────────

  List<UserModel> get allUsers => _allUsers;

  UserModel getUserById(String id) {
    try {
      return _allUsers.firstWhere((u) => u.id == id);
    } catch (_) {
      // Fallback dummy user if not found (e.g., deleted)
      return UserModel(
        id: id,
        name: 'Unknown',
        email: '',
        role: UserRole.member,
      );
    }
  }

  List<ExpenseModel> get allExpenses => _allExpenses;

  List<ExpenseModel> get approvedExpenses =>
      _allExpenses.where((e) => e.status == ExpenseStatus.approved).toList();

  List<ExpenseModel> get pendingExpenses =>
      _allExpenses.where((e) => e.status == ExpenseStatus.pending).toList();

  List<ExpenseModel> get rejectedExpenses =>
      _allExpenses.where((e) => e.status == ExpenseStatus.rejected).toList();

  List<ExpenseModel> get recentApproved {
    final list = List<ExpenseModel>.from(approvedExpenses);
    // Already sorted by createdAt descending from Firestore query, but to be safe:
    list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list.take(10).toList();
  }

  // ─── Expense Actions ─────────────────────────────────────

  Future<void> addExpense({
    required String title,
    required double amount,
    required String category,
    bool isSettlement = false,
    required String description,
    required String paidByUserId,
  }) async {
    final expense = ExpenseModel(
      id: const Uuid().v4(),
      title: title,
      amount: amount,
      category: category,
      isSettlement: isSettlement,
      description: description,
      paidByUserId: paidByUserId,
      createdAt: DateTime.now(),
      status: ExpenseStatus.pending,
    );
    await _db.addExpense(expense);
  }

  Future<void> approveExpense(String expenseId) async {
    await _db.updateExpenseStatus(expenseId, ExpenseStatus.approved);
  }

  Future<void> rejectExpense(String expenseId) async {
    await _db.updateExpenseStatus(expenseId, ExpenseStatus.rejected);
  }

  Future<void> deleteExpense(String expenseId) async {
    await _db.deleteExpense(expenseId);
  }

  Future<void> updateExpense(ExpenseModel expense) async {
    await _db.updateExpense(expense);
  }

  // ─── Balances ────────────────────────────────────────────

  double getBalance(String userId) {
    // 1. Calculate total bills (excluding settlements)
    final _approvedExpenses = approvedExpenses;
    final Map<String, double> _balances = {};
    final totalBills = _approvedExpenses
        .where((e) => !e.isSettlement)
        .fold(0.0, (sum, e) => sum + e.amount);

    if (_allUsers.isEmpty) return 0.0;

    final sharePerPerson = totalBills / _allUsers.length;

    // 2. Calculate individual standings
    final totalSettlements = _approvedExpenses
        .where((e) => e.isSettlement)
        .fold(0.0, (sum, e) => sum + e.amount);

    for (var user in _allUsers) {
      // Amount they paid (Bills + Settlements)
      final totalPaid = _approvedExpenses
          .where((e) => e.paidByUserId == user.id)
          .fold(0.0, (sum, e) => sum + e.amount);

      double balance = totalPaid - sharePerPerson;

      // If user is admin, they also "receive" all settlements
      if (user.isAdmin) {
        balance -= totalSettlements;
      }

      _balances[user.id] = balance;
    }

    return _balances[userId] ?? 0.0;
  }

  double get currentUserBalance =>
      _currentUser == null ? 0.0 : getBalance(_currentUser!.id);
}
