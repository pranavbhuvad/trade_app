import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/theme/app_colors.dart';
import 'features/holdings/presentation/holdings_screen.dart';
import 'features/market_feed/presentation/screens/live_prices_screen.dart';
import 'features/order_ticket/presentation/order_ticket_bottom_sheet.dart';
import 'features/watchlist/presentation/screens/watchlist_screen.dart';
import 'features/watchlist/providers/watchlist_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize SharedPreferences prior to running app
  final prefs = await SharedPreferences.getInstance();

  runApp(
    ProviderScope(
      overrides: [
        // Inject sharedPreferences instance into Riverpod provider
        sharedPreferencesProvider.overrideWithValue(prefs),
      ],
      child: const TradeApp(),
    ),
  );
}

class TradeApp extends StatelessWidget {
  const TradeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(390, 844), // Standard viewport reference
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) {
        return MaterialApp(
          title: '021 Trade App',
          debugShowCheckedModeBanner: false,
          theme: ThemeData.dark().copyWith(
            scaffoldBackgroundColor: AppColors.background,
            primaryColor: AppColors.primaryBlue,
            appBarTheme: const AppBarTheme(
              backgroundColor: AppColors.cardBackground,
              elevation: 0,
            ),
          ),
          home: child,
        );
      },
      child: const MainNavigationScreen(),
    );
  }
}

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _currentIndex = 0;

  void _openTradeTicket(String symbol) {
    OrderTicketBottomSheet.show(context, symbol);
  }

  @override
  Widget build(BuildContext context) {
    // Lazy-indexed stack preserves list scroll states across tab navigation
    final screens = [
      WatchlistScreen(onOpenTradeTicket: _openTradeTicket),
      LivePricesScreen(onOpenTradeTicket: _openTradeTicket),
      HoldingsScreen(onOpenTradeTicket: _openTradeTicket),
    ];

    return Scaffold(
      backgroundColor: AppColors.background,
      body: IndexedStack(
        index: _currentIndex,
        children: screens,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(color: AppColors.border, width: 0.8.r),
          ),
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          backgroundColor: AppColors.cardBackground,
          selectedItemColor: AppColors.primaryBlue,
          unselectedItemColor: AppColors.textSecondary,
          selectedFontSize: 12.sp,
          unselectedFontSize: 12.sp,
          type: BottomNavigationBarType.fixed,
          onTap: (index) {
            setState(() {
              _currentIndex = index;
            });
          },
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.bookmark_outline),
              activeIcon: Icon(Icons.bookmark),
              label: 'Watchlist',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.show_chart),
              activeIcon: Icon(Icons.analytics),
              label: 'Live Market',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.account_balance_wallet_outlined),
              activeIcon: Icon(Icons.account_balance_wallet),
              label: 'Holdings',
            ),
          ],
        ),
      ),
    );
  }
}