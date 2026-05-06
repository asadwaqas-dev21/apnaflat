import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:rent_manager_app/screens/expense/expenses_list_screen.dart';

import 'providers/app_provider.dart';
import 'screens/home/home_screen.dart';
import 'screens/expense/add_expense_screen.dart';
import 'screens/members/members_screen.dart';
import 'screens/admin/admin_screen.dart';
import 'screens/reports/reports_screen.dart';

import 'screens/auth/login_screen.dart';
import 'screens/splash/splash_screen.dart';

import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  runApp(const RentManagerApp());
}

class RentManagerApp extends StatelessWidget {
  const RentManagerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => AppProvider(),
      child: MaterialApp(
        title: 'ApnaFlat',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          colorSchemeSeed: const Color(0xFF6C63FF),
          brightness: Brightness.light,
          textTheme: GoogleFonts.outfitTextTheme(),
          appBarTheme: AppBarTheme(
            centerTitle: true,
            elevation: 0,
            titleTextStyle: GoogleFonts.outfit(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: Colors.black87,
            ),
          ),
        ),
        home: const SplashScreen(),
      ),
    );
  }
}

/// Decides whether to show Login or AppShell based on auth state
class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppProvider>(
      builder: (context, provider, child) {
        if (provider.isLoggedIn) {
          return const AppShell();
        }
        return const LoginScreen();
      },
    );
  }
}

/// Main navigation shell with bottom nav bar.
/// Shows/hides the Admin tab based on the current user's role.
class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final isAdmin = provider.isAdmin;

    // Build screen list dynamically based on role
    final screens = <Widget>[
      const HomeScreen(),
      const ExpensesListScreen(),
      const MembersScreen(),
      if (isAdmin) const AdminScreen(),
      const ReportsScreen(),
    ];

    // Build nav items dynamically based on role
    final navItems = <BottomNavigationBarItem>[
      const BottomNavigationBarItem(
        icon: Icon(Iconsax.grid_1_copy),
        label: 'Home',
      ),
      const BottomNavigationBarItem(
        icon: Icon(Iconsax.receipt_copy),
        label: 'Expenses',
      ),
      const BottomNavigationBarItem(
        icon: Icon(Iconsax.people_copy),
        label: 'Members',
      ),
      if (isAdmin)
        BottomNavigationBarItem(
          icon: Badge(
            label: Text('${provider.pendingExpenses.length}'),
            isLabelVisible: provider.pendingExpenses.isNotEmpty,
            child: const Icon(Iconsax.setting_5_copy),
          ),
          label: 'Admin',
        ),
      const BottomNavigationBarItem(
        icon: Icon(Iconsax.status_up_copy),
        label: 'Reports',
      ),
    ];

    // Clamp index if tabs changed (e.g. user switched role)
    if (_currentIndex >= screens.length) {
      _currentIndex = 0;
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('ApnaFlat'),
        actions: [
          IconButton(
            icon: const Icon(Iconsax.logout_copy),
            tooltip: 'Logout',
            onPressed: () {
              provider.logout();
              setState(() => _currentIndex = 0);
            },
          ),
        ],
      ),
      body: Column(
        children: [
          if (provider.isOffline)
            Container(
              width: double.infinity,
              color: Colors.orange.shade800,
              padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Iconsax.cloud_cross_copy, color: Colors.white, size: 16),
                  const SizedBox(width: 8),
                  Text(
                    'You are offline. Data will sync once reconnected.',
                    style: GoogleFonts.outfit(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          Expanded(
            child: IndexedStack(index: _currentIndex, children: screens),
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (i) => setState(() => _currentIndex = i),
        destinations: navItems
            .map(
              (item) =>
                  NavigationDestination(icon: item.icon, label: item.label!),
            )
            .toList(),
      ),
      floatingActionButton: isAdmin 
        ? FloatingActionButton.extended(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AddExpenseScreen()),
            ),
            icon: const Icon(Iconsax.add_square_copy),
            label: const Text(
              'Add Expense',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          )
        : null,
    );
  }
}
