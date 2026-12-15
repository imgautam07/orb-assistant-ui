import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'state/app_state.dart';
import 'theme.dart';
import 'ui/home_screen.dart';
import 'ui/widgets/touch_dots.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle.dark);
  runApp(YourGuideApp(state: AppState()));
}

class YourGuideApp extends StatelessWidget {
  const YourGuideApp({super.key, required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) => AppScope(
    state: state,
    child: MaterialApp(
      title: 'Your Guide',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      // needed by the Cupertino calendar picker
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [Locale('en')],
      builder: TouchDots.enabled ? (_, child) => TouchDots(child: child!) : null,
      home: const HomeScreen(),
    ),
  );
}
