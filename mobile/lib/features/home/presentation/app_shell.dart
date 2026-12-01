import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_logo.dart';
import '../../../l10n/app_localizations.dart';
import '../../appointments/application/booking_alerts.dart';
import '../../auth/application/session_controller.dart';
import 'home_sections.dart';
import 'shell_tab_bar.dart';

abstract final class Breakpoints {
  /// The widest a page's content grows to, so lists and forms stay readable on large screens.
  static const contentMaxWidth = 1100.0;
}

/// Frames signed-in screens while keeping navigation in an overlay drawer, outside page layout.
class AppShell extends ConsumerStatefulWidget {
  const AppShell({super.key, required this.location, required this.child});

  final String location;
  final Widget child;

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  Widget build(BuildContext context) {
    // Polls today's bookings for website bookings, wherever the user is in the app.
    ref.watch(bookingAlertsWatcherProvider);

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final menuBackground = isDark ? AppTheme.deepNavy : AppTheme.navy;
    final tabs = _tabs(AppLocalizations.of(context));

    return Scaffold(
      key: _scaffoldKey,
      bottomNavigationBar: tabs.any((tab) => tab.path == widget.location)
          ? ShellTabBar(tabs: tabs, location: widget.location)
          : null,
      drawer: Drawer(
        width: 280,
        child: _SideMenu(location: widget.location, background: menuBackground, closeOnSelect: true),
      ),
      body: ShellDrawerScope(
        onMenuPressed: () => _scaffoldKey.currentState?.openDrawer(),
        child: Material(
          color: Theme.of(context).colorScheme.surfaceContainerLowest,
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: Breakpoints.contentMaxWidth),
              child: widget.child,
            ),
          ),
        ),
      ),
    );
  }

  /// Home and the daily sections the signed-in user may open; empty while nobody is signed in.
  List<HomeSection> _tabs(AppLocalizations l10n) {
    final me = ref.watch(sessionProvider).value;
    if (me == null) {
      return const [];
    }

    return [
      (path: '/', icon: Icons.home_outlined, title: l10n.homeTitle, subtitle: ''),
      ...quickActionsFor(openable(dailySections(l10n), me)),
    ];
  }
}

/// Exposes the shell's drawer so nested screens can open it from their own AppBar.
class ShellDrawerScope extends InheritedWidget {
  const ShellDrawerScope({super.key, required this.onMenuPressed, required super.child});

  final VoidCallback onMenuPressed;

  static VoidCallback? onMenuPressedOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ShellDrawerScope>()?.onMenuPressed;

  @override
  bool updateShouldNotify(ShellDrawerScope oldWidget) => onMenuPressed != oldWidget.onMenuPressed;
}

/// The hamburger that opens the shell's menu; use in every top-level screen's app bar. A screen opened on top of
/// another (from the home screen's buttons or a link) gets a back arrow here instead, so the way back is where
/// people expect it; one opened from the side menu replaces the screen before it and keeps the hamburger.
class ShellMenuButton extends StatelessWidget {
  const ShellMenuButton({super.key});

  @override
  Widget build(BuildContext context) {
    if (Navigator.of(context).canPop()) {
      return const BackButton();
    }

    return IconButton(
      tooltip: AppLocalizations.of(context).menuTooltip,
      icon: const Icon(Icons.menu),
      onPressed: ShellDrawerScope.onMenuPressedOf(context),
    );
  }
}

class _SideMenu extends ConsumerWidget {
  const _SideMenu({required this.location, required this.background, this.closeOnSelect = false});

  final String location;
  final Color background;

  /// Whether tapping an item should also close the enclosing drawer (true on phones).
  final bool closeOnSelect;

  bool _isCurrent(String path) => path == '/' ? location == '/' : location == path || location.startsWith('$path/');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final me = ref.watch(sessionProvider).value;
    final l10n = AppLocalizations.of(context);
    final daily = me == null ? const <HomeSection>[] : openable(dailySections(l10n), me);
    final groups = [
      if (me != null)
        for (final group in sectionGroups(l10n))
          if (openable(group.sections, me) case final sections when sections.isNotEmpty)
            (title: group.title, sections: sections),
    ];

    final home = (path: '/', icon: Icons.home_outlined, title: l10n.homeTitle, subtitle: '');
    final account = (path: '/account', icon: Icons.account_circle_outlined, title: l10n.accountTitle, subtitle: '');

    return Container(
      width: 270,
      decoration: BoxDecoration(
        color: background,
        border: const BorderDirectional(end: BorderSide(color: AppTheme.gold, width: 2)),
      ),
      child: SafeArea(
        child: Column(
          children: [
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 20),
              child: AppLogo(size: 64, maxWidth: 238, onNavy: true),
            ),
            const Divider(color: Colors.white24, height: 1),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(vertical: 8),
                children: [
                  _item(context, home),
                  for (final section in daily) _item(context, section),
                  for (final group in groups) ...[
                    Padding(
                      padding: const EdgeInsetsDirectional.fromSTEB(20, 16, 20, 6),
                      child: Text(
                        group.title,
                        style: const TextStyle(color: AppTheme.gold, fontSize: 12, fontWeight: FontWeight.w600),
                      ),
                    ),
                    for (final section in group.sections) _item(context, section),
                  ],
                ],
              ),
            ),
            const Divider(color: Colors.white24, height: 1),
            Padding(padding: const EdgeInsets.symmetric(vertical: 8), child: _item(context, account)),
          ],
        ),
      ),
    );
  }

  Widget _item(BuildContext context, HomeSection section) {
    final current = _isCurrent(section.path);
    final foreground = current ? AppTheme.deepNavy : Colors.white;
    final tile = Material(
      color: current ? AppTheme.gold : Colors.transparent,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          if (closeOnSelect) {
            Scaffold.of(context).closeDrawer();
          }
          context.go(section.path);
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
          child: Row(
            children: [
              Icon(section.icon, color: foreground, size: 22),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  section.title,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: foreground, fontWeight: current ? FontWeight.w700 : FontWeight.w500),
                ),
              ),
            ],
          ),
        ),
      ),
    );

    return Padding(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2), child: tile);
  }
}
