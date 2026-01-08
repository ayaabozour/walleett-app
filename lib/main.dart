import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:walleett_app/helpers/consts.dart';
import 'package:walleett_app/providers/auth_provider.dart';
import 'package:walleett_app/providers/invoices_provider.dart';
import 'package:walleett_app/providers/notification_provider.dart';
import 'package:walleett_app/providers/profile_provider.dart';
import 'package:walleett_app/providers/wallet_provider.dart';
import 'package:walleett_app/screens/auth_screens/intro_screen.dart';
import 'package:walleett_app/screens/auth_screens/splash_screen.dart';
import 'package:walleett_app/screens/handling_screens/loading_screen.dart';
import 'package:walleett_app/screens/main_screens/tabs_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => InvoicesProvider()),
        ChangeNotifierProvider(create: (_) => WalletProvider()),
        ChangeNotifierProvider(create: (_) => NotificationProvider()),
        ChangeNotifierProvider(create: (_) => ProfileProvider()),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'C Cards',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: primaryColor),
        ),
        home: SplashScreen(),
      ),
    );
  }
}

class ScreenRouter extends StatefulWidget {
  const ScreenRouter({super.key});

  @override
  State<ScreenRouter> createState() => _ScreenRouterState();
}

class _ScreenRouterState extends State<ScreenRouter> {
  @override
  void initState() {
    Provider.of<AuthProvider>(context, listen: false).initAuthProvider();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, authConsumer, _) {
        return authConsumer.status == AuthStatus.authenticated
            ? TabsScreen()
            : authConsumer.status == AuthStatus.unauthenticated
            ? IntroScreen()
            : authConsumer.status == AuthStatus.authenticating
            ? LoadingScreen()
            : LoadingScreen();
      },
    );
  }
}
