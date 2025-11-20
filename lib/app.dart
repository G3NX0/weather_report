import 'dart:math' as math;

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'data/weather_repository.dart';
import 'models/weather.dart';
import 'pages/about_page.dart';
import 'pages/stats_page.dart';
import 'pages/auth_page.dart';
import 'pages/home_info_page.dart';
import 'pages/onboarding_page.dart';
import 'pages/today_page.dart';
import 'pages/tomorrow_page.dart';
import 'widgets/common.dart';

class WeatherReportApp extends StatefulWidget {
  const WeatherReportApp({super.key});

  @override
  State<WeatherReportApp> createState() => _WeatherReportAppState();
}

class _WeatherReportAppState extends State<WeatherReportApp>
    with SingleTickerProviderStateMixin {
  ThemeMode _themeMode = ThemeMode.light;
  late final AnimationController _themeController;
  ThemeMode? _pendingThemeMode;
  bool _isAnimatingTheme = false;

  @override
  void initState() {
    super.initState();
    _themeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );

    _themeController.addStatusListener((AnimationStatus status) {
      if (status == AnimationStatus.completed &&
          _pendingThemeMode != null &&
          mounted) {
        setState(() {
          _themeMode = _pendingThemeMode!;
          _pendingThemeMode = null;
          _isAnimatingTheme = false;
        });
        _themeController.reset();
      }
    });
  }

  @override
  void dispose() {
    _themeController.dispose();
    super.dispose();
  }

  void _toggleTheme() {
    if (_isAnimatingTheme) return;

    final ThemeMode next =
        _themeMode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;

    setState(() {
      _pendingThemeMode = next;
      _isAnimatingTheme = true;
    });
    _themeController.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    final ThemeMode effectiveThemeMode = _themeMode;

    final Widget app = MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Weather Report',
      themeMode: effectiveThemeMode,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.accent,
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: AppColors.background,
        useMaterial3: true,
        fontFamily: 'Roboto',
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.accent,
          brightness: Brightness.dark,
        ),
        scaffoldBackgroundColor: const Color(0xFF020617),
        useMaterial3: true,
        fontFamily: 'Roboto',
      ),
      home: RootShell(
        isDark: effectiveThemeMode == ThemeMode.dark,
        onToggleTheme: _toggleTheme,
      ),
    );

    final Color? overlayColor = _isAnimatingTheme && _pendingThemeMode != null
        ? (_pendingThemeMode == ThemeMode.dark
            ? const Color(0xFF020617)
            : AppColors.background)
        : null;

    return AnimatedBuilder(
      animation: _themeController,
      builder: (BuildContext context, Widget? child) {
        if (!_isAnimatingTheme || overlayColor == null) {
          return child ?? const SizedBox.shrink();
        }

        final double progress =
            Curves.easeOutExpo.transform(_themeController.value);
        return Stack(
          alignment: Alignment.center,
          children: <Widget>[
            if (child != null) child,
            Positioned.fill(
              child: IgnorePointer(
                child: CustomPaint(
                  painter: _ThemeRevealPainter(
                    progress: progress,
                    color: overlayColor,
                  ),
                ),
              ),
            ),
          ],
        );
      },
      child: app,
    );
  }
}

class WeatherHome extends StatefulWidget {
  const WeatherHome({
    super.key,
    required this.isDark,
    required this.onToggleTheme,
  });

  final bool isDark;
  final VoidCallback onToggleTheme;

  @override
  State<WeatherHome> createState() => _WeatherHomeState();
}

class RootShell extends StatefulWidget {
  const RootShell({
    super.key,
    required this.isDark,
    required this.onToggleTheme,
  });

  final bool isDark;
  final VoidCallback onToggleTheme;

  @override
  State<RootShell> createState() => _RootShellState();
}

class _RootShellState extends State<RootShell> {
  bool _initialized = false;
  bool _showOnboarding = true;

  @override
  void initState() {
    super.initState();
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final bool hasSeenOnboarding =
        prefs.getBool('weather_report_seen_onboarding') ?? false;

    if (mounted) {
      setState(() {
        _initialized = true;
        _showOnboarding = !hasSeenOnboarding;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_initialized) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (_showOnboarding) {
      return OnboardingPage(
        onFinished: () {
          setState(() {
            _showOnboarding = false;
          });
          SharedPreferences.getInstance().then(
            (SharedPreferences prefs) => prefs.setBool(
              'weather_report_seen_onboarding',
              true,
            ),
          );
        },
      );
    }

    return StreamBuilder(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (BuildContext context, AsyncSnapshot<User?> snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        if (snapshot.data == null) {
          return AuthPage(
            onAuthenticated: () {
              setState(() {});
            },
          );
        }

        return WeatherHome(
          isDark: widget.isDark,
          onToggleTheme: widget.onToggleTheme,
        );
      },
    );
  }
}

class _WeatherHomeState extends State<WeatherHome> {
  late Future<WeatherData> _futureWeather;
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _futureWeather = WeatherRepository().fetchWeather();
  }

  void _onNavTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  Future<void> _showNavSheet() async {
    final List<String> labels = <String>[
      'Beranda',
      'Hari Ini',
      'Ramalan Besok',
      'Statistik Suhu',
      'Tentang',
    ];

    final int? selected = await showModalBottomSheet<int>(
      context: context,
      showDragHandle: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      builder: (BuildContext context) {
        return SafeArea(
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(vertical: 8),
            itemBuilder: (BuildContext context, int index) {
              final bool isActive = index == _selectedIndex;
              IconData icon;
              switch (index) {
                case 0:
                  icon = Icons.home_outlined;
                  break;
                case 1:
                  icon = Icons.today_outlined;
                  break;
                case 2:
                  icon = Icons.calendar_today_outlined;
                  break;
                case 3:
                  icon = Icons.bar_chart_outlined;
                  break;
                default:
                  icon = Icons.info_outline;
              }
              return ListTile(
                leading: Icon(
                  icon,
                  color: isActive
                      ? Theme.of(context).colorScheme.primary
                      : Theme.of(context).colorScheme.onSurfaceVariant,
                ),
                title: Text(
                  labels[index],
                  style: TextStyle(
                    fontWeight:
                        isActive ? FontWeight.w600 : FontWeight.w500,
                    color: isActive
                        ? Theme.of(context).colorScheme.primary
                        : Theme.of(context).colorScheme.onSurface,
                  ),
                ),
                onTap: () {
                  Navigator.of(context).pop(index);
                },
              );
            },
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemCount: labels.length,
          ),
        );
      },
    );

    if (selected != null && selected != _selectedIndex) {
      setState(() {
        _selectedIndex = selected;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final bool isWide = constraints.maxWidth >= 900;

        return FutureBuilder<WeatherData>(
          future: _futureWeather,
          builder: (BuildContext context, AsyncSnapshot<WeatherData> snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Scaffold(
                body: Center(
                  child: CircularProgressIndicator(),
                ),
              );
            }

            if (snapshot.hasError) {
              return Scaffold(
                body: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.cloud_off_outlined,
                          size: 48,
                          color:
                              Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Gagal memuat data cuaca',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: Theme.of(context).colorScheme.onBackground,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '${snapshot.error}',
                          style: TextStyle(
                            fontSize: 14,
                            color: Theme.of(context)
                                .colorScheme
                                .onSurfaceVariant,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 24),
                        FilledButton.icon(
                          onPressed: () {
                            setState(() {
                              _futureWeather =
                                  WeatherRepository().fetchWeather();
                            });
                          },
                          icon: const Icon(Icons.refresh_rounded),
                          label: const Text('Coba lagi'),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }

            final WeatherData weather = snapshot.data!;

            final List<Widget> pages = <Widget>[
              const HomeInfoPage(),
              TodayPage(weather: weather),
              TomorrowPage(weather: weather),
              StatsPage(weather: weather),
              const AboutPage(),
            ];

            return AppBackground(
              child: Scaffold(
                backgroundColor: Colors.transparent,
                appBar: _buildAppBar(isWide),
                body: SafeArea(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 220),
                    switchInCurve: Curves.easeOutCubic,
                    switchOutCurve: Curves.easeInCubic,
                    transitionBuilder:
                        (Widget child, Animation<double> animation) {
                      return FadeTransition(
                        opacity: animation,
                        child: child,
                      );
                    },
                    child: KeyedSubtree(
                      key: ValueKey<int>(_selectedIndex),
                      child: pages[_selectedIndex],
                    ),
                  ),
                ),
                bottomNavigationBar:
                    (!kIsWeb && !isWide) ? _buildBottomNavBar() : null,
              ),
            );
          },
        );
      },
    );
  }

  AppBar _buildAppBar(bool isWide) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    final List<String> labels = <String>[
      'Beranda',
      'Hari Ini',
      'Ramalan Besok',
      'Statistik Suhu',
      'Tentang',
    ];

    return AppBar(
      backgroundColor: colorScheme.surface.withOpacity(0.92),
      elevation: 0.4,
      centerTitle: false,
      toolbarHeight: isWide ? 72 : kToolbarHeight,
      titleSpacing: 0,
      leading: !isWide && kIsWeb
          ? IconButton(
              icon: const Icon(Icons.menu_rounded),
              onPressed: _showNavSheet,
            )
          : null,
      title: Padding(
        padding: EdgeInsets.symmetric(horizontal: isWide ? 32 : 16),
        child: Row(
          children: <Widget>[
            const Text(
              'Weather Report',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
            ),
            const Spacer(),
            if (isWide)
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                decoration: BoxDecoration(
                  color: colorScheme.surfaceVariant.withOpacity(0.45),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Wrap(
                  spacing: 4,
                  children: <Widget>[
                    for (int i = 0; i < labels.length; i++)
                      _TopNavItem(
                        label: labels[i],
                        selected: _selectedIndex == i,
                        onTap: () => _onNavTapped(i),
                      ),
                  ],
                ),
              ),
          ],
        ),
      ),
      actions: <Widget>[
        IconButton(
          tooltip: widget.isDark ? 'Mode terang' : 'Mode gelap',
          onPressed: widget.onToggleTheme,
          icon: Icon(
            widget.isDark ? Icons.dark_mode_rounded : Icons.light_mode_outlined,
          ),
        ),
        const SizedBox(width: 8),
      ],
    );
  }

  Widget _buildBottomNavBar() {
    return BottomNavigationBar(
      currentIndex: _selectedIndex,
      onTap: _onNavTapped,
      selectedItemColor: Theme.of(context).colorScheme.primary,
      unselectedItemColor: Theme.of(context).colorScheme.onSurfaceVariant,
      type: BottomNavigationBarType.fixed,
      backgroundColor: Theme.of(context).colorScheme.surface,
      items: const <BottomNavigationBarItem>[
        BottomNavigationBarItem(
          icon: Icon(Icons.home_outlined),
          label: 'Beranda',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.today_outlined),
          label: 'Hari Ini',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.calendar_today_outlined),
          label: 'Besok',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.bar_chart_outlined),
          label: 'Statistik',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.info_outline),
          label: 'Tentang',
        ),
      ],
    );
  }
}

class _ThemeRevealPainter extends CustomPainter {
  const _ThemeRevealPainter({
    required this.progress,
    required this.color,
  });

  final double progress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0) return;

    final Offset center = size.center(Offset.zero);
    final double maxRadius =
        math.sqrt(size.width * size.width + size.height * size.height);
    final double radius = maxRadius * progress;

    final Paint paint = Paint()..color = color;
    canvas.drawCircle(center, radius, paint);
  }

  @override
  bool shouldRepaint(covariant _ThemeRevealPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.color != color;
  }
}

class _TopNavItem extends StatefulWidget {
  const _TopNavItem({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  State<_TopNavItem> createState() => _TopNavItemState();
}

class _TopNavItemState extends State<_TopNavItem> {
  bool _hovering = false;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    final bool active = widget.selected || _hovering;

    return MouseRegion(
      onEnter: (_) => setState(() => _hovering = true),
      onExit: (_) => setState(() => _hovering = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedScale(
          duration: const Duration(milliseconds: 160),
          scale: _hovering ? 1.04 : 1.0,
          curve: Curves.easeOutCubic,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(999),
              color: active
                  ? colorScheme.primary.withOpacity(0.08)
                  : Colors.transparent,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                AnimatedDefaultTextStyle(
                  duration: const Duration(milliseconds: 180),
                  curve: Curves.easeOutCubic,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight:
                        widget.selected ? FontWeight.w600 : FontWeight.w500,
                    color: widget.selected
                        ? colorScheme.primary
                        : colorScheme.onSurfaceVariant,
                  ),
                  child: Text(widget.label),
                ),
                const SizedBox(height: 4),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeOutCubic,
                  height: 2,
                  width: widget.selected || _hovering ? 30 : 0,
                  decoration: BoxDecoration(
                    color: colorScheme.primary,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
