import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'screens/drills_screen.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';
import 'screens/practice_screen.dart';
import 'screens/progress_screen.dart';
import 'screens/register_screen.dart';
import 'screens/splash_screen.dart';
import 'screens/studio_screen.dart';
import 'state/speakora_state.dart';
import 'theme/speakora_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final state = SpeakoraState();
  await state.load();
  runApp(
    SpeakoraApp(
      state: state,
      showSplash: true,
      requireLogin: !state.isLoggedIn,
    ),
  );
}

class SpeakoraApp extends StatefulWidget {
  const SpeakoraApp({
    super.key,
    required this.state,
    this.showSplash = false,
    this.requireLogin = false,
    this.showRegister = false,
  });

  final SpeakoraState state;
  final bool showSplash;
  final bool requireLogin;
  final bool showRegister;

  @override
  State<SpeakoraApp> createState() => _SpeakoraAppState();
}

class _SpeakoraAppState extends State<SpeakoraApp> {
  int _tabIndex = 0;
  int _drillsTabIndex = 0;
  String _libraryFilter = 'all';
  late bool _showingSplash = widget.showSplash;
  late bool _showingLogin = widget.requireLogin || widget.showRegister;
  late bool _showingRegister = widget.showRegister;

  void _openLibrary() => setState(() => _tabIndex = 1);

  void _openStudio() => setState(() => _tabIndex = 2);

  void _openDrills() => setState(() => _tabIndex = 3);

  void _openDrillsTab(int subTab) {
    setState(() {
      _drillsTabIndex = subTab;
      _tabIndex = 3;
    });
  }

  void _openProgress() => setState(() => _tabIndex = 4);

  void _signOut() {
    widget.state.signOut();
    setState(() {
      _tabIndex = 0;
      _drillsTabIndex = 0;
      _showingRegister = false;
      _showingLogin = true;
    });
  }

  void _openCategory(String categoryId) {
    setState(() {
      _libraryFilter = categoryId;
      _tabIndex = 1;
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.state,
      builder: (context, _) {
        return MaterialApp(
          title: 'Speakora',
          debugShowCheckedModeBanner: false,
          theme: SpeakoraTheme.buildLightTheme(),
          home: AnimatedSwitcher(
            duration: const Duration(milliseconds: 420),
            switchInCurve: Curves.easeOut,
            switchOutCurve: Curves.easeIn,
            child: _showingSplash
                ? SplashScreen(
                    key: const ValueKey('splash'),
                    onFinished: () {
                      if (mounted) setState(() => _showingSplash = false);
                    },
                  )
                : _showingLogin
                    ? _showingRegister
                        ? RegisterScreen(
                            key: const ValueKey('register'),
                            onRegisterSuccess: (name, email) {
                              widget.state.register(name: name, email: email);
                              setState(() {
                                _showingRegister = false;
                                _showingLogin = false;
                              });
                            },
                            onBackToLogin: () {
                              setState(() => _showingRegister = false);
                            },
                          )
                        : LoginScreen(
                            key: const ValueKey('login'),
                            initialEmail: widget.state.userEmail,
                            onLoginSuccess: (email) {
                              widget.state.signIn(email: email);
                              setState(() {
                                _showingRegister = false;
                                _showingLogin = false;
                              });
                            },
                            onCreateAccount: () {
                              setState(() => _showingRegister = true);
                            },
                          )
                    : Scaffold(
                    key: const ValueKey('app-shell'),
                    body: IndexedStack(
              index: _tabIndex,
              children: [
                HomeScreen(
                  state: widget.state,
                  onOpenLibrary: _openLibrary,
                  onOpenStudio: _openStudio,
                  onOpenCategory: _openCategory,
                  onOpenDrills: _openDrills,
                  onOpenDrillsTab: _openDrillsTab,
                  onOpenProgress: _openProgress,
                  onSignOut: _signOut,
                ),
                PracticeScreen(
                  state: widget.state,
                  selectedFilter: _libraryFilter,
                  onFilterChanged: (filter) =>
                      setState(() => _libraryFilter = filter),
                  onSelectWord: _openStudio,
                ),
                StudioScreen(state: widget.state),
                DrillsScreen(
                  state: widget.state,
                  selectedTab: _drillsTabIndex,
                  onTabChanged: (tab) =>
                      setState(() => _drillsTabIndex = tab),
                ),
                ProgressScreen(
                  state: widget.state,
                  onOpenWord: _openStudio,
                  onSignOut: _signOut,
                ),
              ],
            ),
            bottomNavigationBar: DecoratedBox(
              decoration: const BoxDecoration(
                color: SpeakoraTheme.surface,
                border: Border(
                  top: BorderSide(color: SpeakoraTheme.border),
                ),
              ),
              child: NavigationBar(
                selectedIndex: _tabIndex,
                onDestinationSelected: (index) {
                  if (index != _tabIndex) {
                    HapticFeedback.selectionClick();
                    setState(() => _tabIndex = index);
                  }
                },
                destinations: const [
                  NavigationDestination(
                    icon: Icon(Icons.home_outlined),
                    selectedIcon: Icon(Icons.home_rounded),
                    label: 'Home',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.menu_book_outlined),
                    selectedIcon: Icon(Icons.menu_book_rounded),
                    label: 'Library',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.mic_none_rounded),
                    selectedIcon: Icon(Icons.mic_rounded),
                    label: 'Studio',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.hearing_outlined),
                    selectedIcon: Icon(Icons.hearing_rounded),
                    label: 'Drills',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.bar_chart_outlined),
                    selectedIcon: Icon(Icons.bar_chart_rounded),
                    label: 'Progress',
                  ),
                ],
              ),
            ),
          ),
          ),
        );
      },
    );
  }
}
