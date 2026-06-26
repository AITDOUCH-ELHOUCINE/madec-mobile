import 'package:flutter/material.dart';

/// Global scaffold key for the main shell — opens the app sidebar drawer.
class AppScaffold {
  AppScaffold._();

  static final GlobalKey<ScaffoldState> shellKey = GlobalKey<ScaffoldState>();

  static void openDrawer() => shellKey.currentState?.openDrawer();
}
