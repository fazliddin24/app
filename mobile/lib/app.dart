import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'controller.dart';
import 'scenery.dart';
import 'screens/auth_screen.dart';
import 'screens/film_screen.dart';
import 'screens/home_screen.dart';
import 'screens/memories_screen.dart';
import 'screens/profile_screen.dart';
import 'theme.dart';
import 'widgets.dart';

class LoveStoryApp extends StatefulWidget {
  const LoveStoryApp({super.key, required this.controller});

  final LoveStoryController controller;

  @override
  State<LoveStoryApp> createState() => _LoveStoryAppState();
}

class _LoveStoryAppState extends State<LoveStoryApp> {
  int tab = 0;

  @override
  Widget build(BuildContext context) {
    return LoveScope(
      controller: widget.controller,
      child: AnimatedBuilder(
        animation: widget.controller,
        builder: (context, _) {
          final theme = widget.controller.theme;
          final palette = LovePalette.of(theme);
          return AnnotatedRegion<SystemUiOverlayStyle>(
            value: overlayFor(theme),
            child: MaterialApp(
              title: 'LoveStory',
              debugShowCheckedModeBanner: false,
              locale: const Locale('uz'),
              supportedLocales: const [Locale('uz'), Locale('en')],
              localizationsDelegates: GlobalMaterialLocalizations.delegates,
              theme: loveThemeData(theme),
              home: Scaffold(
                backgroundColor: palette.bg,
                body: Stack(
                  fit: StackFit.expand,
                  children: [
                    LoveScene(theme: theme),
                    SafeArea(
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          final width = constraints.maxWidth < 760 ? constraints.maxWidth : 760.0;
                          return Align(
                            alignment: Alignment.topCenter,
                            child: SizedBox(
                              width: width,
                              height: constraints.maxHeight,
                              child: widget.controller.booting
                                  ? Center(
                                      child: Text(
                                        'LoveStory yuklanmoqda...',
                                        style: LoveFonts.sans(color: palette.muted),
                                      ),
                                    )
                                  : _body(),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _body() {
    final controller = widget.controller;
    if (controller.user == null) {
      return const Padding(
        padding: EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: AuthScreen(),
      );
    }
    if (controller.couple == null) {
      return const Padding(
        padding: EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: CoupleSetupScreen(),
      );
    }

    final palette = LovePalette.of(controller.theme);
    final pages = const [
      HomeScreen(),
      MemoriesScreen(),
      FilmScreen(),
      ProfileScreen(),
    ];

    return Column(
      children: [
        Expanded(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: pages[tab],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: palette.nav,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: palette.line),
              boxShadow: [BoxShadow(color: palette.shadow, blurRadius: 24, offset: const Offset(0, 10))],
            ),
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Row(
                children: [
                  _nav(0, Icons.home_outlined, 'Asosiy', palette),
                  _nav(1, Icons.favorite_border, 'Xotiralar', palette),
                  _nav(2, Icons.movie_outlined, 'Film Room', palette),
                  _nav(3, Icons.person_outline, 'Profil', palette),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _nav(int index, IconData icon, String label, LovePalette palette) {
    final active = tab == index;
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => setState(() => tab = index),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: active ? palette.pink.withValues(alpha: 0.12) : Colors.transparent,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 20, color: active ? palette.pink : palette.muted),
              const SizedBox(height: 2),
              Text(
                label,
                style: LoveFonts.sans(size: 11, color: active ? palette.pink : palette.muted),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
