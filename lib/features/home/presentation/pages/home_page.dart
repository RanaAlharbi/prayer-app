import 'package:animated_bottom_navigation_bar/animated_bottom_navigation_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_event.dart';
import '../../../auth/presentation/bloc/auth_state.dart';
import '../../../duas/presentation/cubit/duas_cubit.dart';
import '../../../duas/presentation/pages/duas_page.dart';
import '../../../prayer_times/presentation/cubit/prayer_times_cubit.dart';
import '../../../prayer_times/presentation/pages/prayer_times_page.dart';
import '../../../qibla/presentation/cubit/qibla_cubit.dart';
import '../../../qibla/presentation/pages/qibla_page.dart';
import '../../../quran/presentation/cubit/quran_cubit.dart';
import '../../../quran/presentation/pages/quran_page.dart';
import '../../../settings/presentation/pages/settings_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _currentIndex = 0;

  static const _pages = [
    PrayerTimesPage(),
    QuranPage(),
    QiblaPage(),
    DuasPage(),
    SettingsPage(),
  ];

  static const _titles = [
    'Prayer Times',
    'Quran',
    'Qibla',
    'Duas & Azkar',
    'Profile',
  ];

  static const _inactiveIcons = [
    Icons.access_time_outlined,
    Icons.menu_book_outlined,
    Icons.explore_outlined,
    Icons.volunteer_activism,
    Icons.person_outline,
  ];

  static const _activeIcons = [
    Icons.access_time_filled,
    Icons.menu_book,
    Icons.explore,
    Icons.volunteer_activism,
    Icons.person,
  ];

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => sl<PrayerTimesCubit>()),
        BlocProvider(create: (_) => sl<QuranCubit>()),
        BlocProvider(create: (_) => sl<QiblaCubit>()),
        BlocProvider(create: (_) => sl<DuasCubit>()),
      ],
      child: Scaffold(
        appBar: _buildAppBar(context, c),
        body: IndexedStack(
          index: _currentIndex,
          children: _pages,
        ),
        bottomNavigationBar: _buildBottomNav(context, c),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context, AppColors c) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return AppBar(
      backgroundColor: Colors.transparent,
      flexibleSpace: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: isDark
                ? [c.surface, Color.lerp(c.surface, const Color(0xFF0D1530), 0.5)!]
                : AppColors.primaryGradient,
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          ),
        ),
      ),
      title: isDark
          ? ShaderMask(
              shaderCallback: (bounds) => const LinearGradient(
                colors: AppColors.primaryGradient,
              ).createShader(bounds),
              child: Text(
                _titles[_currentIndex],
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.5,
                ),
              ),
            )
          : Text(
              _titles[_currentIndex],
              style: const TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.5,
              ),
            ),
      actions: [
        if (_currentIndex != 4)
          BlocBuilder<AuthBloc, AuthState>(
            builder: (context, state) {
              if (state is! AuthAuthenticated) return const SizedBox.shrink();
              return IconButton(
                onPressed: () => _showSignOutDialog(context),
                icon: const Icon(Icons.logout, color: Colors.white),
                tooltip: 'Sign Out',
              );
            },
          ),
      ],
    );
  }

  Widget _buildBottomNav(BuildContext context, AppColors c) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final nav = AnimatedBottomNavigationBar.builder(
      itemCount: 5,
      tabBuilder: (int index, bool isActive) {
        if (isDark) {
          if (isActive) {
            return ShaderMask(
              shaderCallback: (bounds) => const LinearGradient(
                colors: AppColors.primaryGradient,
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ).createShader(bounds),
              child: Icon(_activeIcons[index], color: Colors.white, size: 26),
            );
          }
          return Icon(_inactiveIcons[index], color: c.textHint, size: 24);
        }
        return Icon(
          isActive ? _activeIcons[index] : _inactiveIcons[index],
          color: isActive ? Colors.white : Colors.white.withValues(alpha: 0.6),
          size: isActive ? 26 : 24,
        );
      },
      activeIndex: _currentIndex,
      gapLocation: GapLocation.none,
      notchSmoothness: NotchSmoothness.verySmoothEdge,
      leftCornerRadius: 32,
      rightCornerRadius: 32,
      onTap: (index) => setState(() => _currentIndex = index),
      backgroundColor: isDark ? c.surface : Colors.transparent,
      splashColor: isDark ? AppColors.gradientStart : Colors.white.withValues(alpha: 0.3),
      splashSpeedInMilliseconds: 300,
    );

    if (isDark) return nav;

    return ClipRRect(
      borderRadius: const BorderRadius.only(
        topLeft: Radius.circular(32),
        topRight: Radius.circular(32),
      ),
      child: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: AppColors.primaryGradient,
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          ),
        ),
        child: nav,
      ),
    );
  }

  void _showSignOutDialog(BuildContext context) {
    final c = AppColors.of(context);
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: c.card,
        title: Text('Sign Out', style: TextStyle(color: c.textPrimary)),
        content: Text(
          'Are you sure you want to sign out?',
          style: TextStyle(color: c.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel', style: TextStyle(color: c.textSecondary)),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              context.read<AuthBloc>().add(AuthSignOutRequested());
            },
            child: Text('Sign Out', style: TextStyle(color: c.error)),
          ),
        ],
      ),
    );
  }
}
