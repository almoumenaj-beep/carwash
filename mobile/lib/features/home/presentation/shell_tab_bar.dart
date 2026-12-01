import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../../../l10n/app_localizations.dart';
import '../../appointments/application/booking_alerts.dart';
import 'home_sections.dart';

/// The main screens along the bottom, within thumb reach: home and the daily sections. The screen open now is
/// in gold, the rest in navy, and the bookings awaiting confirmation show on the bookings tab. Shown only on
/// those screens; a screen opened from one of them (an order, the checkout, a form) takes the whole height.
class ShellTabBar extends ConsumerWidget {
  const ShellTabBar({super.key, required this.tabs, required this.location});

  final List<HomeSection> tabs;
  final String location;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final pendingBookings = ref.watch(pendingBookingsCountProvider);

    return Semantics(
      container: true,
      label: l10n.dashboardQuickActions,
      child: Material(
        color: isDark ? theme.colorScheme.surfaceContainerLow : Colors.white,
        elevation: 8,
        shadowColor: Colors.black26,
        shape: Border(
          top: BorderSide(color: AppTheme.gold.withValues(alpha: isDark ? 0.35 : 0.45)),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(8, 8, 8, 8),
            child: Row(
              children: [
                for (final (index, tab) in tabs.indexed) ...[
                  if (index > 0) const SizedBox(width: 6),
                  Expanded(
                    child: _Tab(
                      section: tab,
                      isCurrent: tab.path == location,
                      badge: tab.path == '/appointments' && pendingBookings > 0 ? pendingBookings : null,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Tab extends StatelessWidget {
  const _Tab({required this.section, required this.isCurrent, this.badge});

  final HomeSection section;
  final bool isCurrent;
  final int? badge;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final navy = theme.brightness == Brightness.dark ? theme.colorScheme.surfaceContainerHighest : AppTheme.navy;

    return Semantics(
      selected: isCurrent,
      button: true,
      child: SizedBox(
        height: 64,
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: isCurrent
                ? const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [AppTheme.lightGold, AppTheme.gold],
                  )
                : null,
            color: isCurrent ? null : navy,
            borderRadius: BorderRadius.circular(14),
            border: isCurrent ? null : Border.all(color: AppTheme.lightGold.withValues(alpha: 0.4)),
          ),
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: isCurrent ? null : () => context.go(section.path),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Badge(
                    isLabelVisible: badge != null,
                    label: Text('${badge ?? ''}'),
                    child: Icon(section.icon, size: 24, color: isCurrent ? AppTheme.deepNavy : AppTheme.lightGold),
                  ),
                  const SizedBox(height: 4),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 2),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        section.title,
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: isCurrent ? AppTheme.deepNavy : Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
