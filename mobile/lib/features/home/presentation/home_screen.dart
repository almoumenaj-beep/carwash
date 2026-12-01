import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/widgets/app_logo.dart';
import '../../../core/widgets/branch_chips.dart';
import '../../../core/widgets/error_view.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/application/session_controller.dart';
import '../../auth/domain/me.dart';
import '../data/home_dashboard_repository.dart';
import 'app_shell.dart';
import 'home_dashboard_view.dart';
import 'home_sections.dart';

/// Landing screen after sign-in: the state of the car wash at a glance (cars in the wash, today's figures, what
/// needs attention) with the daily sections as large buttons within thumb reach at the bottom. Every other
/// section is in the side menu; account details and settings such as language live on the account screen.
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  /// How often the summary refreshes while the screen is open.
  static const refreshEvery = Duration(minutes: 1);

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  /// The branch shown; null for every branch the user works in.
  String? _branchId;
  late final Timer _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(HomeScreen.refreshEvery, (_) {
      if (mounted) {
        ref.invalidate(homeDashboardProvider(_branchId));
      }
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final me = ref.watch(sessionProvider).value;
    if (me == null) {
      return const SizedBox.shrink();
    }

    final l10n = AppLocalizations.of(context);
    final dashboard = ref.watch(homeDashboardProvider(_branchId));
    final quickActions = quickActionsFor(openable(dailySections(l10n), me));

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 12,
        // The logo carries the car wash's name, so the header shows nothing else.
        title: const Align(
          alignment: AlignmentDirectional.centerStart,
          child: AppLogo(size: 40, maxWidth: 170, onNavy: true),
        ),
        actions: [
          if (me.deviceIsShared)
            IconButton(
              tooltip: l10n.switchUser,
              icon: const Icon(Icons.switch_account_outlined),
              onPressed: () => context.push('/pin'),
            ),
          const ShellMenuButton(),
        ],
      ),
      bottomNavigationBar: quickActions.isEmpty ? null : QuickActionsBar(sections: quickActions),
      body: RefreshIndicator(
        onRefresh: () =>
            Future.wait([ref.refresh(sessionProvider.future), ref.refresh(homeDashboardProvider(_branchId).future)]),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          children: [
            _Greeting(me: me),
            if (me.branches.length >= 2)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: BranchChips(selected: _branchId, onChanged: (id) => setState(() => _branchId = id)),
              ),
            const SizedBox(height: 16),
            switch (dashboard) {
              AsyncValue(:final value?) => HomeDashboardView(dashboard: value, branchId: _branchId),
              AsyncValue(:final error?) => ErrorView(
                error: error,
                onRetry: () => ref.invalidate(homeDashboardProvider(_branchId)),
              ),
              _ => const Padding(
                padding: EdgeInsets.all(48),
                child: Center(child: CircularProgressIndicator()),
              ),
            },
          ],
        ),
      ),
    );
  }
}

/// Who is signed in and today's date; opens the account screen.
class _Greeting extends StatelessWidget {
  const _Greeting({required this.me});

  final Me me;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final gold = theme.colorScheme.tertiary;

    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () => context.push('/account'),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            CircleAvatar(
              radius: 26,
              backgroundColor: gold,
              foregroundColor: theme.colorScheme.onTertiary,
              child: Text(me.name.characters.first, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.greeting(me.name),
                    style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(l10n.dashboardSubtitle, style: theme.textTheme.bodyMedium),
                  const SizedBox(height: 2),
                  Text(
                    MaterialLocalizations.of(context).formatFullDate(DateTime.now()),
                    style: theme.textTheme.labelLarge?.copyWith(color: gold, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
