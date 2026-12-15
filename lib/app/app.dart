import 'package:material_ui/material_ui.dart';

import '../core/network/api_client.dart';
import '../core/theme/app_theme.dart';
import '../features/auth/auth_api.dart';
import '../features/auth/auth_controller.dart';
import 'auth_link.dart';
import 'library_flow.dart';

class MainApp extends StatefulWidget {
  const MainApp({super.key, this.api, this.bypassAuth = true});

  final ApiClient? api;
  final bool bypassAuth;

  @override
  State<MainApp> createState() => _MainAppState();
}

class _MainAppState extends State<MainApp> with WidgetsBindingObserver {
  final _link = ValueNotifier<AuthLink?>(null);
  late final _client = widget.api ?? ApiClient();
  late final _auth = AuthController(AuthApi(_client));

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    final initial = Uri.tryParse(
      WidgetsBinding.instance.platformDispatcher.defaultRouteName,
    );
    if (initial != null) _link.value = parseAuthLink(initial);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _link.dispose();
    _auth.dispose();
    super.dispose();
  }

  @override
  Future<bool> didPushRouteInformation(
    RouteInformation routeInformation,
  ) async {
    final uri = routeInformation.uri;
    final link = parseAuthLink(uri);
    if (link == null) return uri.scheme == 'elibrary';
    _link.value = null;
    _link.value = link;
    return true;
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'E-Library',
      debugShowCheckedModeBanner: false,
      initialRoute: '/',
      theme: appTheme(),
      builder: (context, child) => MediaQuery.disableAnimationsOf(context)
          ? Theme(data: appTheme(reduceMotion: true), child: child!)
          : child!,
      home: LibraryFlow(
        client: _client,
        auth: _auth,
        link: _link,
        bypassAuth: widget.bypassAuth,
      ),
    );
  }
}
