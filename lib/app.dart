import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/network/dio_client.dart';
import 'core/storage/cache_service.dart';
import 'core/storage/secure_storage_service.dart';
import 'core/utils/connectivity_service.dart';

import 'features/auth/data/datasources/auth_remote_data_source.dart';
import 'features/auth/data/repositories/auth_repository_impl.dart';
import 'features/auth/presentation/providers/auth_provider.dart';

import 'features/transactions/data/datasources/transaction_remote_data_source.dart';
import 'features/transactions/data/repositories/transaction_repository_impl.dart';
import 'features/transactions/presentation/providers/transaction_provider.dart';

import 'features/analytics/presentation/providers/analytics_provider.dart';

import 'features/currency/data/datasources/currency_remote_data_source.dart';
import 'features/currency/data/repositories/currency_repository_impl.dart';
import 'features/currency/presentation/providers/currency_provider.dart';

import 'shared/screens/home_screen.dart';
import 'features/auth/presentation/screens/login_screen.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final secureStorage = SecureStorageService();
    final cacheService = CacheService();
    final connectivityService = ConnectivityService();
    final dioClient = DioClient(secureStorage: secureStorage);

    final authRepository = AuthRepositoryImpl(
      remoteDataSource: AuthRemoteDataSource(dioClient.dio),
      secureStorage: secureStorage,
    );

    final transactionRepository = TransactionRepositoryImpl(
      remoteDataSource: TransactionRemoteDataSource(dioClient.dio),
      cacheService: cacheService,
      connectivityService: connectivityService,
    );

    final currencyRepository = CurrencyRepositoryImpl(
      remoteDataSource: CurrencyRemoteDataSource(dioClient.dio),
      cacheService: cacheService,
    );

    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => AuthProvider(authRepository)..checkAuthStatus(),
        ),
        ChangeNotifierProvider(
          create: (_) => TransactionProvider(transactionRepository),
        ),
        ChangeNotifierProxyProvider<TransactionProvider, AnalyticsProvider>(
          create: (_) => AnalyticsProvider(),
          update: (_, transactionProvider, analyticsProvider) =>
              analyticsProvider!..setTransactions(transactionProvider.transactions),
        ),
        ChangeNotifierProvider(
          create: (_) => CurrencyProvider(currencyRepository),
        ),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Finance Tracker',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.green),
          useMaterial3: true,
        ),
        home: Consumer<AuthProvider>(
          builder: (context, authProvider, _) {
            if (authProvider.isLoading) {
              return const Scaffold(
                body: Center(child: CircularProgressIndicator()),
              );
            }
            return authProvider.isAuthenticated
                ? const HomeScreen()
                : const LoginScreen();
          },
        ),
      ),
    );
  }
}