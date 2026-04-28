import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// A scaffold wrapper that ensures transparent status bar across all screens.
///
/// Usage:
/// ```dart
/// TransparentStatusBarScaffold(
///   child: YourContent(),
///   // or use body directly:
///   body: YourBody(),
///   appBar: YourAppBar(),
/// )
/// ```
class TransparentStatusBarScaffold extends StatelessWidget {
  final Widget? body;
  final Widget? child;
  final PreferredSizeWidget? appBar;
  final Widget? floatingActionButton;
  final Widget? bottomNavigationBar;
  final Widget? drawer;
  final Color? backgroundColor;
  final bool extendBody;
  final bool extendBodyBehindAppBar;
  final FloatingActionButtonLocation? floatingActionButtonLocation;
  final bool? resizeToAvoidBottomInset;

  const TransparentStatusBarScaffold({
    super.key,
    this.body,
    this.child,
    this.appBar,
    this.floatingActionButton,
    this.bottomNavigationBar,
    this.drawer,
    this.backgroundColor,
    this.extendBody = true,
    this.extendBodyBehindAppBar = true,
    this.floatingActionButtonLocation,
    this.resizeToAvoidBottomInset,
  }) : assert(
         body != null || child != null,
         'Either body or child must be provided',
       );

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
        statusBarBrightness: isDark ? Brightness.dark : Brightness.light,
        systemNavigationBarColor: Colors.transparent,
        systemNavigationBarIconBrightness: isDark
            ? Brightness.light
            : Brightness.dark,
      ),
      child: Scaffold(
        extendBody: extendBody,
        extendBodyBehindAppBar: extendBodyBehindAppBar,
        backgroundColor: backgroundColor,
        appBar: appBar,
        body: body ?? child,
        floatingActionButton: floatingActionButton,
        floatingActionButtonLocation: floatingActionButtonLocation,
        bottomNavigationBar: bottomNavigationBar,
        drawer: drawer,
        resizeToAvoidBottomInset: resizeToAvoidBottomInset,
      ),
    );
  }
}

extension StatusBarContext on BuildContext {
  double get statusBarHeight => MediaQuery.of(this).padding.top;
  double get bottomPadding => MediaQuery.of(this).padding.bottom;
  EdgeInsets get safeAreaPadding => MediaQuery.of(this).padding;
}
