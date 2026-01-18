import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'presentation/theme/app_theme.dart';

import 'data/models/medicine.dart';
import 'data/models/sale.dart';
import 'data/models/missing_medicine.dart';
import 'data/repositories/medicine_repository.dart';
import 'data/repositories/sale_repository.dart';
import 'data/repositories/missing_medicine_repository.dart';
import 'business_logic/cubits/medicine_cubit.dart';
import 'business_logic/cubits/sale_cubit.dart';
import 'business_logic/cubits/missing_medicine_cubit.dart';
import 'business_logic/cubits/theme_cubit.dart';
import 'data/models/debt.dart';
import 'data/repositories/debt_repository.dart';
import 'business_logic/cubits/debt_cubit.dart';
import 'presentation/views/main_layout.dart';

import 'presentation/views/splash_view.dart';
import 'presentation/views/home_view.dart';
import 'presentation/views/sales_view.dart';
import 'presentation/views/inventory_view.dart';
import 'presentation/views/missing_medicines_view.dart';
import 'presentation/views/settings_view.dart';

void main() {
  // Ensure we fail gracefully if binding fails
  try {
    WidgetsFlutterBinding.ensureInitialized();
  } catch (e) {
    debugPrint('Error initializing binding: $e');
  }
  
  runApp(const PharmacistAppStarter());
}

class PharmacistAppStarter extends StatefulWidget {
  const PharmacistAppStarter({super.key});

  @override
  State<PharmacistAppStarter> createState() => _PharmacistAppStarterState();
}

class _PharmacistAppStarterState extends State<PharmacistAppStarter> {
  // Use a Future to track initialization status
  late Future<void> _initializationFuture;

  @override
  void initState() {
    super.initState();
    _initializationFuture = _initApp();
  }

  Future<void> _initApp() async {
    // Add a minimum delay to show the nice splash animation
    final minDelayString = Future.delayed(const Duration(seconds: 2));
    
    try {
      // FORCE TIMEOUT: If Hive doesn't respond in 3 seconds, ignore it and open the app.
      await Hive.initFlutter().timeout(const Duration(seconds: 3), onTimeout: () {
        debugPrint("⚠️ Hive initialization timed out - Proceeding anyway.");
      });

      // 2. Register Adapters (Safe check)
      try {
        if (!Hive.isAdapterRegistered(0)) Hive.registerAdapter(MedicineAdapter());
        if (!Hive.isAdapterRegistered(1)) Hive.registerAdapter(SaleAdapter());
        if (!Hive.isAdapterRegistered(2)) Hive.registerAdapter(MissingMedicineAdapter());
      } catch (e) {
        debugPrint("Adapter registration error: $e");
      }

      // 3. Initialize Locale Data
      await initializeDateFormatting('ar', null);
      
    } catch (e) {
      debugPrint("Initialization Error: $e");
    }

    // Register Debt Adapter
    try {
      if (!Hive.isAdapterRegistered(3)) Hive.registerAdapter(DebtAdapter());
    } catch (e) {
       debugPrint("Debt Adapter Error: $e");
    }
    
    await minDelayString;
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: _initializationFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            home: const SplashView(),
            theme: AppTheme.lightTheme,
          );
        }
        return const MainAppStructure();
      },
    );
  }
}

class MainAppStructure extends StatelessWidget {
  const MainAppStructure({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider(create: (context) => MedicineRepository()),
        RepositoryProvider(create: (context) => SaleRepository()),
        RepositoryProvider(create: (context) => MissingMedicineRepository()),
        RepositoryProvider(create: (context) => DebtRepository()), // Add DebtRepo
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(create: (context) => ThemeCubit()),
          BlocProvider(
            create: (context) => MedicineCubit(
              context.read<MedicineRepository>(),
            ),
          ),
          BlocProvider(
            create: (context) => SaleCubit(
              context.read<SaleRepository>(),
            ),
          ),
          BlocProvider(
            create: (context) => MissingMedicineCubit(
              context.read<MissingMedicineRepository>(),
            ),
          ),
          BlocProvider(
            create: (context) => DebtCubit(
              context.read<DebtRepository>(),
            ),
          ), // Add DebtCubit
        ],
        child: BlocBuilder<ThemeCubit, ThemeMode>(
// ...
          builder: (context, themeMode) {
            return MaterialApp(
              title: 'نظام إدارة الصيدلية',
              debugShowCheckedModeBanner: false,
              theme: AppTheme.lightTheme,
              darkTheme: AppTheme.darkTheme, // Add dark theme
              themeMode: themeMode, // Use current state
              locale: const Locale('ar'),
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: const [
            Locale('ar'),
            Locale('en'),
          ],
          initialRoute: '/home', // Start directly at home since Splash is handled by wrapper
          routes: {
            '/splash': (context) => const SplashView(),
            '/home': (context) => const MainLayout(),
            '/sales': (context) => const SalesView(),
            '/inventory': (context) => const InventoryView(),
            '/missing': (context) => const MissingMedicinesView(),
            '/settings': (context) => const SettingsView(),
          },
            );
          },
        ),
      ),
    );
  }
}
