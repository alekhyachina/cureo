import 'package:cureo/features/animation/screens/loadingpage.dart';
import 'package:cureo/features/auth/screens/signin.dart';
import 'package:cureo/features/auth/screens/signup.dart';
import 'package:cureo/features/home/screens/bottomtab.dart';
import 'package:cureo/features/home/screens/hometab.dart';
import 'package:cureo/common/widget/bottom_bar.dart';
import 'package:cureo/features/home/screens/notification.dart';
import 'package:flutter/material.dart';

Route<dynamic> generateRoute(RouteSettings routeSettings) {
  switch (routeSettings.name) {
    case SignIn.routeName:
      return MaterialPageRoute(
          settings: routeSettings, builder: (_) => const SignIn());
    case SignUp.routeName:
      return MaterialPageRoute(
          settings: routeSettings, builder: (_) => const SignUp());
    case HomePage.routeName:
      return MaterialPageRoute(
          settings: routeSettings, builder: (_) => const HomePage());
    case LoadingPage.routeName:
      return MaterialPageRoute(
          settings: routeSettings, builder: (_) => const LoadingPage());
    case BottomOverlayDialog.routeName:
      return MaterialPageRoute(
          settings: routeSettings, builder: (_) => const BottomOverlayDialog());
    case NotificationPage.routeName:
      return MaterialPageRoute(
          settings: routeSettings, builder: (_) => const NotificationPage());
    case BottomBar.routeName:
      return MaterialPageRoute(
        settings: routeSettings,
        builder: (_) => const BottomBar(),
      );
    default:
      return MaterialPageRoute(
        settings: routeSettings,
        builder: (_) => const Scaffold(
          body: Center(
            child: Text('Screen does not exist!'),
          ),
        ),
      );
  }
}
