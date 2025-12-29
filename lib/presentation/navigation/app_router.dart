import 'package:flutter/material.dart';

class AppRouter {

  static pushNamed(
      {required BuildContext context,
        required String route,
        dynamic arguments}) {
    Navigator.pushNamed(context, route, arguments: arguments);
  }

  static Future<dynamic> pushNamedWithResult(
      {required BuildContext context,
        required String route,
        dynamic arguments}) {
    return Navigator.pushNamed(context, route, arguments: arguments);
  }

  static pushReplaceNamed(
      {required BuildContext context,
        required String route,
        dynamic arguments}) {
    Navigator.pushReplacementNamed(context, route, arguments: arguments);
  }

  static pop({required BuildContext context, dynamic result}) {
    Navigator.pop(context, result);
  }

  static popWithResult({required BuildContext context, required dynamic result}) {
    Navigator.pop(context, result);
  }

  static pushNamedRemoveUntil(
      {required BuildContext context,
        required String route,
        dynamic arguments})
  {
    Navigator.of(context).pushNamedAndRemoveUntil(
        route, (Route<dynamic> route) => false,
        arguments: arguments);
  }
  static pushNamedRemoveUntilWithBaseRoute({
    required BuildContext context,
    required String route,
    dynamic arguments,
    required String untilRoute,
  }) {
    Navigator.of(context).pushNamedAndRemoveUntil(
      route,
      ModalRoute.withName(untilRoute),
      arguments: arguments,
    );
  }


  static popUntil({required BuildContext context, required String route}) {
    Navigator.of(context).popUntil(ModalRoute.withName(route));
  }
}
