import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/network/api_problem.dart';
import '../../../core/widgets/error_view.dart';
import '../../../core/widgets/problem_message.dart';
import '../../../l10n/app_localizations.dart';
import '../../catalog/data/catalog_repository.dart';
import '../data/branches_repository.dart';
import '../domain/branch.dart';

/// Opens a branch ([branchId] null) or edits one: details, weekly hours and, once saved, its bays. With
/// [contactOnly], only how customers reach the car wash and when it is open: a car wash with one branch keeps
/// these in its settings.
class BranchEditorScreen extends ConsumerWidget {
  const BranchEditorScreen({super.key, this.branchId, this.contactOnly = false});

  final String? branchId;
  final bool contactOnly;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (branchId == null) {
      return const _BranchForm(branch: null);
    }

    return switch (ref.watch(branchProvider(branchId!))) {
      AsyncData(:final value) => _BranchForm(key: ValueKey(value.id), branch: value, contactOnly: contactOnly),
      AsyncError(:final error) => Scaffold(
        appBar: AppBar(),
        body: ErrorView(error: error, onRetry: () => ref.invalidate(branchProvider(branchId!))),
      ),
      _ => Scaffold(
        appBar: AppBar(),
        body: const Center(child: CircularProgressIndicator()),
      ),
    };
  }
}

class _BranchForm extends ConsumerStatefulWidget {
  const _BranchForm({super.key, required this.branch, this.contactOnly = false});

  final Branch? branch;
  final bool contactOnly;

  @override
  ConsumerState<_BranchForm> createState() => _BranchFormState();
}

class _BranchFormState extends ConsumerState<_BranchForm> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.branch?.name);
  late final _code = TextEditingController(text: widget.branch?.code);
  late final _phone = TextEditingController(text: widget.branch?.phone);
  late final _address = TextEditingController(text: widget.branch?.address);
  late final _mapsUrl = TextEditingController(text: widget.branch?.mapsUrl);
  late final Map<String, DayHours?> _hours = {
    for (final day in weekDays) day: widget.branch == null ? DayHours.standard : widget.branch!.openingHours[day],
  };
  late bool _isActive = widget.branch?.isActive ?? true;
  bool _saving = false;
  ApiProblem? _problem;

  bool get _isNew => widget.branch == null;

  @override
  void dispose() {
    _name.dispose();
    _code.dispose();
    _phone.dispose();
    _address.dispose();
    _mapsUrl.dispose();
    super.dispose();
  }

  String? _optional(TextEditingController controller) {
    final value = controller.text.trim();
    return value.isEmpty ? null : value;
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _saving = true;
      _problem = null;
    });

    final data = {
      'name': _name.text.trim(),
      'code': _code.text.trim(),
      'phone': _optional(_phone),
      'address': _optional(_address),
      'maps_url': _optional(_mapsUrl),
      'opening_hours': {for (final day in weekDays) day: _hours[day]?.toJson()},
      if (!_isNew) 'is_active': _isActive,
    };

    final repository = ref.read(branchesRepositoryProvider);
    try {
      if (_isNew) {
        final branch = await repository.create(data);
        ref.invalidate(branchListProvider);
        if (mounted) {
          // Continue on the saved branch so its bays can be added straight away.
          context.pushReplacement('/branches/${branch.id}');
        }
      } else {
        await repository.update(widget.branch!.id, data);
        ref.invalidate(branchListProvider);
        ref.invalidate(branchProvider(widget.branch!.id));
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(AppLocalizations.of(context).saved)));
        }
      }
    } catch (error, stackTrace) {
      final problem = ApiProblem.from(error, stackTrace);
      if (mounted) {
        setState(() => _problem = problem);
      }
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  /// Only never-used branches can be deleted; otherwise the server explains why and the branch can be closed.
  Future<void> _delete() async {
    final l10n = AppLocalizations.of(context);
    final branch = widget.branch!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.deleteBranch),
        content: Text(l10n.deleteBranchConfirm(branch.name)),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: Text(l10n.cancel)),
          FilledButton(onPressed: () => Navigator.of(context).pop(true), child: Text(l10n.delete)),
        ],
      ),
    );
    if (confirmed != true || !mounted) {
      return;
    }

    try {
      await ref.read(branchesRepositoryProvider).delete(branch.id);
      ref.invalidate(branchListProvider);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.branchDeleted)));
        context.pop();
      }
    } catch (error, stackTrace) {
      final problem = ApiProblem.from(error, stackTrace);
      if (mounted) {
        final message = problem.fieldError('branch') ?? problemMessage(context, problem);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
      }
    }
  }

  Future<void> _pickTime(String day, {required bool opening}) async {
    final current = _hours[day]!;
    final [hour, minute] = (opening ? current.opens : current.closes).split(':').map(int.parse).toList();
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: hour, minute: minute),
    );
    if (picked == null) {
      return;
    }

    final formatted = '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
    setState(() => _hours[day] = opening ? current.copyWith(opens: formatted) : current.copyWith(closes: formatted));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final hoursError = _problem?.errors.entries.where((entry) => entry.key.startsWith('opening_hours')).firstOrNull;
    final knownFields = {'name', 'code', 'phone', 'address', 'maps_url', 'is_active'};
    final hasKnownError = _problem != null && (_problem!.errors.keys.any(knownFields.contains) || hoursError != null);
    final generalError = _problem != null && !hasKnownError ? problemMessage(context, _problem!) : null;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.contactOnly ? l10n.contactAndHoursTitle : (_isNew ? l10n.newBranch : widget.branch!.name)),
        actions: [
          if (!_isNew && !widget.contactOnly)
            IconButton(tooltip: l10n.deleteBranch, icon: const Icon(Icons.delete_outline), onPressed: _delete),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _saving ? null : _save,
        icon: const Icon(Icons.check),
        label: Text(l10n.save),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
          children: [
            if (!widget.contactOnly) ...[
              TextFormField(
                controller: _name,
                decoration: InputDecoration(labelText: l10n.branchName, errorText: _problem?.fieldError('name')),
                validator: (value) => (value == null || value.trim().isEmpty) ? l10n.fieldRequired : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _code,
                textCapitalization: TextCapitalization.characters,
                decoration: InputDecoration(
                  labelText: l10n.branchCode,
                  helperText: l10n.branchCodeHint,
                  errorText: _problem?.fieldError('code'),
                ),
                validator: (value) => (value == null || value.trim().isEmpty) ? l10n.fieldRequired : null,
              ),
              const SizedBox(height: 12),
            ],
            TextFormField(
              controller: _phone,
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(labelText: l10n.phoneField, errorText: _problem?.fieldError('phone')),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _address,
              decoration: InputDecoration(labelText: l10n.addressField, errorText: _problem?.fieldError('address')),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _mapsUrl,
              keyboardType: TextInputType.url,
              textDirection: TextDirection.ltr,
              decoration: InputDecoration(
                labelText: l10n.mapsLinkField,
                helperText: l10n.mapsLinkHint,
                helperMaxLines: 3,
                errorText: _problem?.fieldError('maps_url'),
              ),
            ),
            if (!_isNew && !widget.contactOnly)
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.branchActive),
                value: _isActive,
                onChanged: (value) => setState(() => _isActive = value),
              ),
            const SizedBox(height: 24),
            Text(l10n.openingHours, style: theme.textTheme.titleMedium),
            if (hoursError != null) Text(hoursError.value.first, style: TextStyle(color: theme.colorScheme.error)),
            Card(
              child: Column(
                children: [
                  for (final day in weekDays)
                    _DayRow(
                      dayLabel: _dayLabel(l10n, day),
                      hours: _hours[day],
                      onOpenChanged: (open) => setState(() => _hours[day] = open ? DayHours.standard : null),
                      onPickOpens: () => _pickTime(day, opening: true),
                      onPickCloses: () => _pickTime(day, opening: false),
                    ),
                ],
              ),
            ),
            if (generalError != null) ...[
              const SizedBox(height: 12),
              Text(generalError, style: TextStyle(color: theme.colorScheme.error)),
            ],
            if (!_isNew && !widget.contactOnly) ...[const SizedBox(height: 24), BaysSection(branch: widget.branch!)],
          ],
        ),
      ),
    );
  }

  static String _dayLabel(AppLocalizations l10n, String day) => switch (day) {
    'sat' => l10n.daySat,
    'sun' => l10n.daySun,
    'mon' => l10n.dayMon,
    'tue' => l10n.dayTue,
    'wed' => l10n.dayWed,
    'thu' => l10n.dayThu,
    _ => l10n.dayFri,
  };
}

class _DayRow extends StatelessWidget {
  const _DayRow({
    required this.dayLabel,
    required this.hours,
    required this.onOpenChanged,
    required this.onPickOpens,
    required this.onPickCloses,
  });

  final String dayLabel;
  final DayHours? hours;
  final ValueChanged<bool> onOpenChanged;
  final VoidCallback onPickOpens;
  final VoidCallback onPickCloses;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return ListTile(
      title: Text(dayLabel),
      subtitle: hours == null
          ? Text(l10n.closedDay)
          : Wrap(
              spacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                ActionChip(label: Text('${l10n.opensAt} ${hours!.opens}'), onPressed: onPickOpens),
                ActionChip(label: Text('${l10n.closesAt} ${hours!.closes}'), onPressed: onPickCloses),
              ],
            ),
      trailing: Switch(value: hours != null, onChanged: onOpenChanged),
    );
  }
}

/// What the bay dialog pops with: the trimmed name and the service categories the bay takes.
typedef _BayDetails = ({String name, List<String> categoryIds});

/// Asks for a bay's name and the kinds of work it takes; pops with them, or null when cancelled.
class _BayDialog extends ConsumerStatefulWidget {
  const _BayDialog({this.bay});

  final Bay? bay;

  @override
  ConsumerState<_BayDialog> createState() => _BayDialogState();
}

class _BayDialogState extends ConsumerState<_BayDialog> {
  late final _controller = TextEditingController(text: widget.bay?.name);
  late final Set<String> _categoryIds = {...?widget.bay?.categoryIds};

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() => Navigator.of(context).pop((name: _controller.text.trim(), categoryIds: _categoryIds.toList()));

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final categories = ref.watch(serviceCategoriesProvider).value ?? const [];

    return AlertDialog(
      title: Text(widget.bay == null ? l10n.addBay : l10n.editBay),
      content: SizedBox(
        width: 360,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: _controller,
                autofocus: true,
                decoration: InputDecoration(labelText: l10n.bayName),
                onSubmitted: (_) => _submit(),
              ),
              if (categories.isNotEmpty) ...[
                const SizedBox(height: 16),
                Text(l10n.bayWork, style: Theme.of(context).textTheme.titleSmall),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    for (final category in categories)
                      FilterChip(
                        label: Text(category.name),
                        selected: _categoryIds.contains(category.id),
                        onSelected: (on) =>
                            setState(() => on ? _categoryIds.add(category.id) : _categoryIds.remove(category.id)),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(l10n.bayWorkHint, style: Theme.of(context).textTheme.bodySmall),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l10n.cancel)),
        FilledButton(onPressed: _submit, child: Text(l10n.save)),
      ],
    );
  }
}

/// Bays are saved one by one as they are added or changed, independently of the branch form.
class BaysSection extends ConsumerWidget {
  const BaysSection({super.key, required this.branch});

  final Branch branch;

  Future<_BayDetails?> _ask(BuildContext context, {Bay? bay}) => showDialog<_BayDetails>(
    context: context,
    builder: (_) => _BayDialog(bay: bay),
  );

  Future<void> _run(BuildContext context, WidgetRef ref, Future<void> Function() change) async {
    try {
      await change();
      ref.invalidate(branchProvider(branch.id));
    } catch (error, stackTrace) {
      final problem = ApiProblem.from(error, stackTrace);
      if (context.mounted) {
        final message = problem.fieldError('name') ?? problemMessage(context, problem);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final repository = ref.read(branchesRepositoryProvider);
    final categories = ref.watch(serviceCategoriesProvider).value ?? const [];
    String work(Bay bay) {
      final names = [
        for (final category in categories)
          if (bay.categoryIds.contains(category.id)) category.name,
      ];
      return names.isEmpty ? l10n.bayAllWork : names.join(l10n.listSeparator);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(child: Text(l10n.baysSection, style: Theme.of(context).textTheme.titleMedium)),
            TextButton.icon(
              icon: const Icon(Icons.add),
              label: Text(l10n.addBay),
              onPressed: () async {
                final details = await _ask(context);
                if (details != null && details.name.isNotEmpty && context.mounted) {
                  await _run(context, ref, () => repository.addBay(branch.id, details.name, details.categoryIds));
                }
              },
            ),
          ],
        ),
        if (branch.bays.isEmpty)
          Padding(padding: const EdgeInsets.symmetric(vertical: 8), child: Text(l10n.noBays))
        else
          Card(
            child: Column(
              children: [
                for (final bay in branch.bays)
                  ListTile(
                    leading: const Icon(Icons.local_car_wash_outlined),
                    title: Text(bay.name),
                    subtitle: Text([work(bay), if (!bay.isActive) l10n.bayOutOfService].join(' · ')),
                    onTap: () async {
                      final details = await _ask(context, bay: bay);
                      if (details != null && details.name.isNotEmpty && context.mounted) {
                        await _run(
                          context,
                          ref,
                          () => repository.updateBay(bay.id, {
                            'name': details.name,
                            'service_category_ids': details.categoryIds,
                          }),
                        );
                      }
                    },
                    trailing: Switch(
                      value: bay.isActive,
                      onChanged: (active) =>
                          _run(context, ref, () => repository.updateBay(bay.id, {'is_active': active})),
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}
