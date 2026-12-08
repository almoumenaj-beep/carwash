import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/money/money_format.dart';
import '../../../core/money/percent_format.dart';
import '../../../core/network/api_problem.dart';
import '../../../core/widgets/error_view.dart';
import '../../../core/widgets/problem_message.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/domain/me.dart';
import '../../settings/data/settings_repository.dart';
import '../../staff/data/staff_repository.dart';
import '../data/catalog_repository.dart';
import '../domain/catalog.dart';

/// The key of the "every size" price in the price field maps.
const _allSizes = '';

/// Adds a service ([serviceId] null) or edits one, with its general and branch prices.
class ServiceEditorScreen extends ConsumerWidget {
  const ServiceEditorScreen({super.key, this.serviceId});

  final String? serviceId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final service = serviceId == null ? const AsyncData<CatalogService?>(null) : ref.watch(serviceProvider(serviceId!));
    final sizes = ref.watch(vehicleSizesProvider);
    final categories = ref.watch(serviceCategoriesProvider);
    final branches = ref.watch(branchesProvider);

    void retry() {
      ref.invalidate(vehicleSizesProvider);
      ref.invalidate(serviceCategoriesProvider);
      ref.invalidate(branchesProvider);
      if (serviceId != null) {
        ref.invalidate(serviceProvider(serviceId!));
      }
    }

    return switch ((service, sizes, categories, branches)) {
      (
        AsyncData(value: final service),
        AsyncData(value: final sizes),
        AsyncData(value: final categories),
        AsyncData(value: final branches),
      ) =>
        _ServiceForm(
          key: ValueKey(service?.id),
          service: service,
          sizes: sizes,
          categories: categories,
          branches: branches,
        ),
      (AsyncError(:final error), _, _, _) ||
      (_, AsyncError(:final error), _, _) ||
      (_, _, AsyncError(:final error), _) ||
      (_, _, _, AsyncError(:final error)) => Scaffold(
        appBar: AppBar(),
        body: ErrorView(error: error, onRetry: retry),
      ),
      _ => Scaffold(
        appBar: AppBar(),
        body: const Center(child: CircularProgressIndicator()),
      ),
    };
  }
}

class _ServiceForm extends ConsumerStatefulWidget {
  const _ServiceForm({
    super.key,
    required this.service,
    required this.sizes,
    required this.categories,
    required this.branches,
  });

  final CatalogService? service;
  final List<VehicleSize> sizes;
  final List<ServiceCategory> categories;
  final List<BranchSummary> branches;

  @override
  ConsumerState<_ServiceForm> createState() => _ServiceFormState();
}

class _ServiceFormState extends ConsumerState<_ServiceForm> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.service?.name);
  late final _description = TextEditingController(text: widget.service?.description);
  late final _duration = TextEditingController(text: '${widget.service?.durationMinutes ?? 0}');
  late String? _categoryId = widget.service?.categoryId;
  late bool _isAddon = widget.service?.isAddon ?? false;
  late bool _isActive = widget.service?.isActive ?? true;
  late bool _samePriceForAllSizes;
  late String? _imageUrl = widget.service?.imageUrl;
  bool _imageUploading = false;

  /// A package is priced from [_packageItemIds] less its discount, so it has no price fields.
  late bool _isPackage = widget.service?.isPackage ?? false;
  late String _discountType = widget.service?.packageDiscountType ?? 'percent';
  final _discount = TextEditingController();
  late final List<String> _packageItemIds = [...?widget.service?.packageItemIds];
  bool _packageTooSmall = false;

  /// Price fields keyed by size id ([_allSizes] for every size); [_branchPrices] per branch id.
  final Map<String, TextEditingController> _generalPrices = {};
  final Map<String, Map<String, TextEditingController>> _branchPrices = {};
  bool _saving = false;
  ApiProblem? _problem;

  bool get _isNew => widget.service == null;

  @override
  void initState() {
    super.initState();

    final money = ref.read(moneyFormatProvider);
    final keys = [_allSizes, for (final size in widget.sizes) size.id];
    for (final key in keys) {
      _generalPrices[key] = TextEditingController();
    }
    for (final branch in widget.branches) {
      _branchPrices[branch.id] = {for (final key in keys) key: TextEditingController()};
    }

    for (final price in widget.service?.prices ?? const <ServicePrice>[]) {
      final key = price.vehicleSizeId ?? _allSizes;
      final field = price.branchId == null ? _generalPrices[key] : _branchPrices[price.branchId]?[key];
      field?.text = money.toInput(price.price);
    }

    final discount = widget.service?.packageDiscountValue ?? 0;
    _discount.text = _discountType == 'amount' ? money.toInput(discount) : PercentFormat.format(discount);

    final hasPerSizePrices = widget.service?.prices.any((price) => price.vehicleSizeId != null) ?? false;
    _samePriceForAllSizes = !hasPerSizePrices && (widget.service?.generalPrice(null) != null || _isAddon);
  }

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    _duration.dispose();
    _discount.dispose();
    for (final field in [..._generalPrices.values, for (final prices in _branchPrices.values) ...prices.values]) {
      field.dispose();
    }
    super.dispose();
  }

  List<String> get _priceKeys => _samePriceForAllSizes ? [_allSizes] : [for (final size in widget.sizes) size.id];

  /// Only the fields of the current mode are sent; an empty branch field falls back to the general price.
  List<Map<String, dynamic>> _collectPrices(MoneyFormat money) => [
    for (final key in _priceKeys)
      if (_generalPrices[key]!.text.trim().isNotEmpty)
        ServicePrice(
          vehicleSizeId: key == _allSizes ? null : key,
          branchId: null,
          price: money.parse(_generalPrices[key]!.text)!,
        ).toJson(),
    for (final MapEntry(key: branchId, value: fields) in _branchPrices.entries)
      for (final key in _priceKeys)
        if (fields[key]!.text.trim().isNotEmpty)
          ServicePrice(
            vehicleSizeId: key == _allSizes ? null : key,
            branchId: branchId,
            price: money.parse(fields[key]!.text)!,
          ).toJson(),
  ];

  /// The package discount as the server stores it: minor units for an amount, basis points for a percentage.
  int? _discountValue(MoneyFormat money) {
    final text = _discount.text.trim();
    if (text.isEmpty) {
      return 0;
    }
    return _discountType == 'amount' ? money.parse(text) : PercentFormat.parse(text);
  }

  Future<void> _save() async {
    setState(() => _packageTooSmall = _isPackage && _packageItemIds.length < 2);
    if (!_formKey.currentState!.validate() || _packageTooSmall) {
      return;
    }

    setState(() {
      _saving = true;
      _problem = null;
    });

    final money = ref.read(moneyFormatProvider);
    final data = {
      'name': _name.text.trim(),
      'service_category_id': _isPackage ? null : _categoryId,
      'description': _description.text.trim().isEmpty ? null : _description.text.trim(),
      if (!_isPackage) 'duration_minutes': int.tryParse(_duration.text.trim()) ?? 0,
      'is_addon': _isAddon && !_isPackage,
      'is_package': _isPackage,
      'is_active': _isActive,
      if (_isPackage) ...{
        'package_discount_type': _discountType,
        'package_discount_value': _discountValue(money),
        'package_service_ids': _packageItemIds,
      } else
        'prices': _collectPrices(money),
    };

    final repository = ref.read(catalogRepositoryProvider);
    try {
      if (_isNew) {
        await repository.createService(data);
      } else {
        await repository.updateService(widget.service!.id, data);
        ref.invalidate(serviceProvider(widget.service!.id));
      }
      ref.invalidate(servicesProvider);
      ref.invalidate(serviceCategoriesProvider);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(AppLocalizations.of(context).saved)));
        context.pop();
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

  Future<void> _pickAndUploadImage() async {
    if (_isNew) {
      return;
    }

    final image = await ImagePicker().pickImage(source: ImageSource.gallery, imageQuality: 85, maxWidth: 1600);
    if (image == null || !mounted) {
      return;
    }

    setState(() {
      _imageUploading = true;
      _problem = null;
    });

    try {
      final bytes = await image.readAsBytes();
      final multipart = MultipartFile.fromBytes(bytes, filename: image.name);
      final updated = await ref.read(catalogRepositoryProvider).uploadServiceImage(widget.service!.id, multipart);
      ref.invalidate(serviceProvider(widget.service!.id));
      ref.invalidate(servicesProvider);
      if (mounted) {
        setState(() => _imageUrl = updated.imageUrl);
      }
    } catch (error, stackTrace) {
      if (mounted) {
        setState(() => _problem = ApiProblem.from(error, stackTrace));
      }
    } finally {
      if (mounted) {
        setState(() => _imageUploading = false);
      }
    }
  }

  Future<void> _removeImage() async {
    if (_isNew || _imageUrl == null) {
      return;
    }

    setState(() {
      _imageUploading = true;
      _problem = null;
    });

    try {
      await ref.read(catalogRepositoryProvider).deleteServiceImage(widget.service!.id);
      ref.invalidate(serviceProvider(widget.service!.id));
      ref.invalidate(servicesProvider);
      if (mounted) {
        setState(() => _imageUrl = null);
      }
    } catch (error, stackTrace) {
      if (mounted) {
        setState(() => _problem = ApiProblem.from(error, stackTrace));
      }
    } finally {
      if (mounted) {
        setState(() => _imageUploading = false);
      }
    }
  }

  Future<void> _delete() async {
    final l10n = AppLocalizations.of(context);
    final service = widget.service!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        content: Text(l10n.deleteEntryConfirm(service.name)),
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
      await ref.read(catalogRepositoryProvider).deleteService(service.id);
      ref.invalidate(servicesProvider);
      ref.invalidate(serviceCategoriesProvider);
      if (mounted) {
        context.pop();
      }
    } catch (error, stackTrace) {
      final problem = ApiProblem.from(error, stackTrace);
      if (mounted) {
        final message = problem.fieldError('service') ?? problemMessage(context, problem);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
      }
    }
  }

  /// The discount, the services included, and what the package costs per size against its services separately.
  List<Widget> _packageFields(BuildContext context, MoneyFormat money, String? Function(String?) validateAmount) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final services = ref.watch(servicesProvider).value ?? const <CatalogService>[];
    final catalog = {for (final service in services) service.id: service};
    final choices = services.where(
      (service) =>
          !service.isPackage &&
          service.id != widget.service?.id &&
          (service.isActive || _packageItemIds.contains(service.id)),
    );
    final draft = CatalogService(
      id: widget.service?.id ?? '',
      categoryId: null,
      name: '',
      description: null,
      durationMinutes: 0,
      isAddon: false,
      isActive: true,
      prices: const [],
      isPackage: true,
      packageDiscountType: _discountType,
      packageDiscountValue: _discountValue(money) ?? 0,
      packageItemIds: _packageItemIds,
    );
    final error = _packageTooSmall ? l10n.packageNeedsTwoServices : _problem?.fieldError('package_service_ids');

    return [
      Text(l10n.packageServicesSection, style: theme.textTheme.titleMedium),
      const SizedBox(height: 8),
      Wrap(
        spacing: 8,
        runSpacing: 4,
        children: [
          for (final service in choices)
            FilterChip(
              label: Text(service.name),
              selected: _packageItemIds.contains(service.id),
              onSelected: (on) =>
                  setState(() => on ? _packageItemIds.add(service.id) : _packageItemIds.remove(service.id)),
            ),
        ],
      ),
      if (error != null)
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Text(error, style: TextStyle(color: theme.colorScheme.error)),
        ),
      const SizedBox(height: 16),
      Text(l10n.packageDiscountSection, style: theme.textTheme.titleMedium),
      const SizedBox(height: 8),
      SegmentedButton<String>(
        segments: [
          ButtonSegment(value: 'percent', label: Text(l10n.discountPercent), icon: const Icon(Icons.percent)),
          ButtonSegment(value: 'amount', label: Text(money.currency), icon: const Icon(Icons.payments_outlined)),
        ],
        selected: {_discountType},
        onSelectionChanged: (selection) => setState(() {
          _discountType = selection.single;
          _discount.clear();
        }),
      ),
      const SizedBox(height: 12),
      TextFormField(
        controller: _discount,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(
          labelText: l10n.packageDiscountField,
          suffixText: _discountType == 'percent' ? '%' : money.currency,
          errorText: _problem?.fieldError('package_discount_value'),
        ),
        validator: _discountType == 'percent'
            ? (value) => value == null || value.trim().isEmpty || PercentFormat.parse(value) != null
                  ? null
                  : l10n.percentInvalid
            : validateAmount,
        onChanged: (_) => setState(() {}),
      ),
      if (_packageItemIds.length >= 2) ...[
        const SizedBox(height: 12),
        Text(
          l10n.packageDuration(_packageItemIds.fold(0, (total, id) => total + (catalog[id]?.durationMinutes ?? 0))),
          style: theme.textTheme.bodyMedium,
        ),
        const SizedBox(height: 16),
        Text(l10n.packagePricesSection, style: theme.textTheme.titleSmall),
        for (final size in widget.sizes.where((size) => size.isActive))
          ListTile(
            dense: true,
            contentPadding: EdgeInsets.zero,
            title: Text(size.name),
            trailing: switch ((draft.separatePriceIn(catalog, size.id, null), draft.priceIn(catalog, size.id, null))) {
              (final int separate, final int price) => Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: money.format(separate),
                      style: const TextStyle(decoration: TextDecoration.lineThrough),
                    ),
                    const TextSpan(text: '  '),
                    TextSpan(text: money.format(price), style: theme.textTheme.titleSmall),
                  ],
                ),
              ),
              _ => Text(l10n.unpriced),
            },
          ),
      ],
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final money = ref.watch(moneyFormatProvider);
    final includesVat = ref.watch(settingsProvider).value?.pricesIncludeVat ?? true;
    final fieldErrors = {'name', 'service_category_id', 'description', 'duration_minutes'};
    final pricesError = _problem?.errors.entries.where((entry) => entry.key.startsWith('prices')).firstOrNull;
    final hasKnownError = _problem != null && (_problem!.errors.keys.any(fieldErrors.contains) || pricesError != null);
    final generalError = _problem != null && !hasKnownError ? problemMessage(context, _problem!) : null;

    String? validateAmount(String? value) => value == null || value.trim().isEmpty || money.parse(value) != null
        ? null
        : l10n.amountInvalid(money.toInput(2500));

    Widget priceField(TextEditingController controller, String label, {String? hint}) => TextFormField(
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,٠-٩٫٬]'))],
      decoration: InputDecoration(labelText: label, hintText: hint, suffixText: money.currency),
      validator: validateAmount,
    );

    String sizeLabel(String key) {
      if (key == _allSizes) {
        return l10n.priceAllSizes;
      }
      final size = widget.sizes.firstWhere((size) => size.id == key);
      return size.isActive ? size.name : '${size.name} (${l10n.inactiveLabel})';
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(_isNew ? l10n.newService : widget.service!.name),
        actions: [
          if (!_isNew) IconButton(tooltip: l10n.delete, icon: const Icon(Icons.delete_outline), onPressed: _delete),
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
            if (!_isNew) ...[
              Text(l10n.serviceImage, style: theme.textTheme.titleMedium),
              const SizedBox(height: 8),
              AspectRatio(
                aspectRatio: 16 / 9,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: _imageUrl == null
                      ? ColoredBox(
                          color: theme.colorScheme.surfaceContainerHighest,
                          child: const Center(child: Icon(Icons.image_outlined, size: 48)),
                        )
                      : Image.network(
                          _imageUrl!,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => ColoredBox(
                            color: theme.colorScheme.surfaceContainerHighest,
                            child: const Center(child: Icon(Icons.broken_image_outlined, size: 48)),
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _imageUploading ? null : _pickAndUploadImage,
                      icon: _imageUploading
                          ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                          : const Icon(Icons.upload_outlined),
                      label: Text(l10n.chooseServiceImage),
                    ),
                  ),
                  if (_imageUrl != null) ...[
                    const SizedBox(width: 8),
                    IconButton(
                      tooltip: l10n.removeServiceImage,
                      onPressed: _imageUploading ? null : _removeImage,
                      icon: const Icon(Icons.delete_outline),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 12),
            ],
            TextFormField(
              controller: _name,
              decoration: InputDecoration(labelText: l10n.serviceName, errorText: _problem?.fieldError('name')),
              validator: (value) => (value == null || value.trim().isEmpty) ? l10n.fieldRequired : null,
            ),
            const SizedBox(height: 12),
            // Packages are listed in their own section, so they take no category.
            if (!_isPackage) ...[
              DropdownButtonFormField<String?>(
                initialValue: _categoryId,
                decoration: InputDecoration(labelText: l10n.categoryField),
                items: [
                  DropdownMenuItem(value: null, child: Text(l10n.noCategory)),
                  for (final category in widget.categories)
                    DropdownMenuItem(value: category.id, child: Text(category.name)),
                ],
                onChanged: (value) => setState(() => _categoryId = value),
              ),
              const SizedBox(height: 12),
            ],
            // A package takes as long as its services, shown with them; every other service needs its own time.
            if (!_isPackage) ...[
              TextFormField(
                controller: _duration,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: InputDecoration(
                  labelText: l10n.durationField,
                  errorText: _problem?.fieldError('duration_minutes'),
                ),
                validator: (value) => (int.tryParse(value?.trim() ?? '') ?? 0) > 0 ? null : l10n.durationRequired,
              ),
              const SizedBox(height: 12),
            ],
            TextFormField(
              controller: _description,
              maxLines: 2,
              decoration: InputDecoration(labelText: l10n.descriptionField),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.isPackage),
              subtitle: Text(l10n.isPackageHint),
              value: _isPackage,
              onChanged: (value) => setState(() => _isPackage = value),
            ),
            if (!_isPackage)
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.isAddon),
                value: _isAddon,
                onChanged: (value) => setState(() => _isAddon = value),
              ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.serviceActive),
              value: _isActive,
              onChanged: (value) => setState(() => _isActive = value),
            ),
            const Divider(height: 32),
            if (_isPackage)
              ..._packageFields(context, money, validateAmount)
            else ...[
              Text(l10n.pricesSection, style: theme.textTheme.titleMedium),
              Text(
                includesVat ? l10n.pricesIncludeVatHint : l10n.pricesExcludeVatHint,
                style: theme.textTheme.bodySmall,
              ),
              if (pricesError != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(pricesError.value.first, style: TextStyle(color: theme.colorScheme.error)),
                ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.samePriceAllSizes),
                value: _samePriceForAllSizes,
                onChanged: (value) => setState(() => _samePriceForAllSizes = value),
              ),
              for (final key in _priceKeys) ...[
                priceField(_generalPrices[key]!, sizeLabel(key)),
                const SizedBox(height: 12),
              ],
              if (widget.branches.length > 1 ||
                  _branchPrices.values.any((fields) => fields.values.any((f) => f.text.isNotEmpty)))
                for (final branch in widget.branches)
                  ExpansionTile(
                    tilePadding: EdgeInsets.zero,
                    title: Text(l10n.branchPricesFor(branch.name)),
                    subtitle: Text(l10n.branchPricesHint),
                    initiallyExpanded: _branchPrices[branch.id]!.values.any((field) => field.text.isNotEmpty),
                    children: [
                      for (final key in _priceKeys) ...[
                        priceField(
                          _branchPrices[branch.id]![key]!,
                          sizeLabel(key),
                          hint: _generalPrices[key]!.text.isEmpty ? null : _generalPrices[key]!.text,
                        ),
                        const SizedBox(height: 12),
                      ],
                    ],
                  ),
            ],
            if (generalError != null) ...[
              const SizedBox(height: 12),
              Text(generalError, style: TextStyle(color: theme.colorScheme.error)),
            ],
          ],
        ),
      ),
    );
  }
}
