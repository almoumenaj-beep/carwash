// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Lamma Thahabia';

  @override
  String get signInTitle => 'Sign in';

  @override
  String get signInSubtitle => 'Sign in to your car wash';

  @override
  String get loginField => 'Email or phone';

  @override
  String get passwordField => 'Password';

  @override
  String get signInButton => 'Sign in';

  @override
  String get fieldRequired => 'This field is required';

  @override
  String get switchUserWithPin => 'Switch user with PIN';

  @override
  String get signInWithPassword => 'Sign in with password instead';

  @override
  String get pinTitle => 'Who is working now?';

  @override
  String get pinField => 'PIN';

  @override
  String get pinSignInButton => 'Continue';

  @override
  String get noStaffWithPin =>
      'Nobody on this device has a PIN yet. Sign in with a password and set one from your profile.';

  @override
  String greeting(String name) {
    return 'Hello, $name';
  }

  @override
  String get ownerBadge => 'Owner';

  @override
  String get rolesSection => 'Roles';

  @override
  String get branchesSection => 'Branches';

  @override
  String get allBranches => 'All branches';

  @override
  String get noBranches => 'No branches assigned yet';

  @override
  String get permissionsSection => 'Permissions';

  @override
  String permissionsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count permissions',
      one: '1 permission',
      zero: 'No permissions',
    );
    return '$_temp0';
  }

  @override
  String get switchUser => 'Switch user';

  @override
  String get signOut => 'Sign out';

  @override
  String get changeLanguage => 'العربية';

  @override
  String get setPin => 'Set PIN';

  @override
  String get currentPasswordField => 'Current password';

  @override
  String get newPinField => 'New PIN (4–6 digits)';

  @override
  String get confirmPinField => 'Confirm PIN';

  @override
  String get pinMustBeDigits => 'Use 4 to 6 digits';

  @override
  String get pinsDoNotMatch => 'PINs do not match';

  @override
  String get pinSaved => 'PIN saved';

  @override
  String get save => 'Save';

  @override
  String get cancel => 'Cancel';

  @override
  String get retry => 'Retry';

  @override
  String get networkError => 'Cannot reach the server. Check your connection and try again.';

  @override
  String get unexpectedError => 'Something went wrong. Please try again.';

  @override
  String get saved => 'Saved';

  @override
  String get delete => 'Delete';

  @override
  String get listSeparator => ', ';

  @override
  String get rolesTitle => 'Roles and permissions';

  @override
  String get rolesSubtitle => 'Roles and their permissions';

  @override
  String get staffTitle => 'Staff accounts';

  @override
  String get staffSubtitle => 'Accounts, roles and branches';

  @override
  String get devicesTitle => 'Devices';

  @override
  String get devicesSubtitle => 'Phones and tablets signed in';

  @override
  String get newRole => 'New role';

  @override
  String get roleName => 'Role name';

  @override
  String get allPermissions => 'All permissions';

  @override
  String get ownerRoleLocked => 'The owner role always has every permission and cannot be changed.';

  @override
  String get readOnlyRole => 'You can view roles but not change them.';

  @override
  String staffCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count staff',
      one: '1 staff member',
      zero: 'No staff',
    );
    return '$_temp0';
  }

  @override
  String get deleteRole => 'Delete role';

  @override
  String deleteRoleConfirm(String name) {
    return 'Delete the role “$name”?';
  }

  @override
  String get newStaff => 'Add staff';

  @override
  String get staffName => 'Name';

  @override
  String get emailField => 'Email';

  @override
  String get phoneField => 'Phone';

  @override
  String get emailOrPhoneRequired => 'Enter an email or a phone number';

  @override
  String get passwordKeepHint => 'Leave empty to keep the current password';

  @override
  String get allBranchesSwitch => 'Works in all branches';

  @override
  String get activeSwitch => 'Account active';

  @override
  String get inactive => 'Deactivated';

  @override
  String get noDevices => 'No devices have signed in yet';

  @override
  String get revokeDevice => 'Revoke';

  @override
  String revokeDeviceConfirm(String name) {
    return 'Sign out “$name” and stop PIN switching on it?';
  }

  @override
  String lastSignIn(String date) {
    return 'Last sign-in: $date';
  }

  @override
  String get revoked => 'Revoked';

  @override
  String get settingsTitle => 'Car wash settings';

  @override
  String get settingsSubtitle => 'Car wash, operations, finance and customers';

  @override
  String get carWashName => 'Car wash name';

  @override
  String get currency => 'Currency';

  @override
  String get currencyLocked => 'Set when the account was opened; it cannot be changed';

  @override
  String currencyDecimals(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count decimal places',
      one: '1 decimal place',
      zero: 'no decimals',
    );
    return '$_temp0';
  }

  @override
  String get vatSection => 'VAT';

  @override
  String get vatRate => 'VAT rate';

  @override
  String get vatRateInvalid => 'Enter a rate between 0 and 100';

  @override
  String get pricesIncludeVat => 'Prices include VAT';

  @override
  String get vatNumber => 'VAT registration number';

  @override
  String get languageField => 'Language';

  @override
  String get timezoneField => 'Time zone';

  @override
  String get arabicLanguage => 'العربية';

  @override
  String get englishLanguage => 'English';

  @override
  String get branchesTitle => 'Branches';

  @override
  String get branchesSubtitle => 'Branches, opening hours and bays';

  @override
  String get newBranch => 'New branch';

  @override
  String get branchName => 'Branch name';

  @override
  String get branchCode => 'Branch code';

  @override
  String get branchCodeHint => 'A short code, e.g. MAIN or RIF-1';

  @override
  String get addressField => 'Address';

  @override
  String get branchActive => 'Branch is open for business';

  @override
  String get branchClosed => 'Closed';

  @override
  String get openingHours => 'Opening hours';

  @override
  String get closedDay => 'Closed';

  @override
  String get opensAt => 'Opens';

  @override
  String get closesAt => 'Closes';

  @override
  String get baysSection => 'Bays';

  @override
  String get addBay => 'Add bay';

  @override
  String get editBay => 'Edit bay';

  @override
  String get bayWork => 'What this bay takes';

  @override
  String get bayWorkHint => 'Choose none for a bay that takes every kind of work.';

  @override
  String get bayAllWork => 'All work';

  @override
  String moveToBayFor(String category) {
    return 'Move to $category bay';
  }

  @override
  String get bayName => 'Bay name';

  @override
  String get noBays => 'No bays yet. Add the wash bays or stations of this branch.';

  @override
  String get bayOutOfService => 'Out of service';

  @override
  String get deleteBranch => 'Delete branch';

  @override
  String deleteBranchConfirm(String name) {
    return 'Delete “$name” permanently? This is only possible for a branch that was never used; otherwise, close it instead.';
  }

  @override
  String get branchDeleted => 'Branch deleted';

  @override
  String get accountTitle => 'My account';

  @override
  String get noSectionsYet => 'Your role has no sections yet. Ask the owner to give you the permissions you need.';

  @override
  String get customersTitle => 'Customers';

  @override
  String get customersSubtitle => 'Customers and their cars';

  @override
  String get newCustomer => 'New customer';

  @override
  String get customerSearchHint => 'Search by name, phone or plate';

  @override
  String get noCustomers => 'No customers yet';

  @override
  String get noCustomerMatches => 'No customer matches. Register them as a new customer.';

  @override
  String get customerName => 'Customer name';

  @override
  String get notesField => 'Notes';

  @override
  String get marketingConsent => 'Agrees to receive offers and messages';

  @override
  String get marketingConsentHint => 'Ask the customer; marketing messages are sent only with their consent';

  @override
  String get vehiclesSection => 'Cars';

  @override
  String get addVehicle => 'Add car';

  @override
  String get noVehicles => 'No cars yet';

  @override
  String get plateNumber => 'Plate number';

  @override
  String get vehicleSize => 'Vehicle size';

  @override
  String get sizeUnknown => 'Size not set';

  @override
  String get vehicleMake => 'Make';

  @override
  String get vehicleModel => 'Model';

  @override
  String get vehicleColor => 'Colour';

  @override
  String get catalogTitle => 'Services & prices';

  @override
  String get catalogSubtitle => 'Services, add-ons, vehicle sizes and prices';

  @override
  String get newService => 'New service';

  @override
  String get noServices => 'No services yet. Add your services and their prices.';

  @override
  String get serviceName => 'Service name';

  @override
  String get categoryField => 'Category';

  @override
  String get noCategory => 'Uncategorised';

  @override
  String get durationField => 'Duration (minutes)';

  @override
  String get durationRequired => 'Enter a time above zero';

  @override
  String packageDuration(int count) {
    return 'Time: $count min (the total of its services)';
  }

  @override
  String get descriptionField => 'Description';

  @override
  String get serviceImage => 'Customer page image';

  @override
  String get chooseServiceImage => 'Choose image';

  @override
  String get removeServiceImage => 'Remove image';

  @override
  String get isAddon => 'Add-on (sold with a main service)';

  @override
  String get serviceActive => 'Available for sale';

  @override
  String get pricesSection => 'Prices';

  @override
  String get pricesIncludeVatHint => 'Prices charged to the customer, VAT included';

  @override
  String get pricesExcludeVatHint => 'Prices before VAT';

  @override
  String get samePriceAllSizes => 'Same price for every vehicle size';

  @override
  String get priceAllSizes => 'Price (every size)';

  @override
  String branchPricesFor(String branch) {
    return 'Prices at $branch';
  }

  @override
  String get branchPricesHint => 'Leave empty to use the general price';

  @override
  String amountInvalid(String example) {
    return 'Enter an amount like $example';
  }

  @override
  String get addonsSection => 'Add-ons';

  @override
  String fromPrice(String price) {
    return 'from $price';
  }

  @override
  String get unpriced => 'No price';

  @override
  String minutesShort(int count) {
    return '$count min';
  }

  @override
  String get inactiveLabel => 'Inactive';

  @override
  String get sizesTitle => 'Vehicle sizes';

  @override
  String get categoriesTitle => 'Service categories';

  @override
  String get addSize => 'Add size';

  @override
  String get addCategory => 'Add category';

  @override
  String get nameField => 'Name';

  @override
  String servicesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count services',
      one: '1 service',
      zero: 'No services',
    );
    return '$_temp0';
  }

  @override
  String deleteEntryConfirm(String name) {
    return 'Delete “$name”?';
  }

  @override
  String get daySat => 'Saturday';

  @override
  String get daySun => 'Sunday';

  @override
  String get dayMon => 'Monday';

  @override
  String get dayTue => 'Tuesday';

  @override
  String get dayWed => 'Wednesday';

  @override
  String get dayThu => 'Thursday';

  @override
  String get dayFri => 'Friday';

  @override
  String get queueTitle => 'Queue';

  @override
  String get queueSubtitle => 'Check cars in and follow them through the wash';

  @override
  String get queueTotalInside => 'Total cars';

  @override
  String get queueDelayed => 'Delayed';

  @override
  String get arrivedAt => 'Arrived';

  @override
  String get queueTabWaiting => 'Waiting';

  @override
  String get queueTabWashing => 'Washing';

  @override
  String get queueTodayTitle => 'Today\'s cars';

  @override
  String get queueEmpty => 'No cars here.';

  @override
  String get noBranchAssigned => 'You are not assigned to a branch yet.';

  @override
  String get statusWaiting => 'Waiting';

  @override
  String get statusInProgress => 'Washing';

  @override
  String get statusReady => 'Ready';

  @override
  String get statusDelivered => 'Delivered';

  @override
  String get statusCancelled => 'Cancelled';

  @override
  String get actionStart => 'Start washing';

  @override
  String get actionReady => 'Mark ready';

  @override
  String get actionDeliver => 'Hand over';

  @override
  String get actionBackToWaiting => 'Back to waiting';

  @override
  String get actionBackToWashing => 'Wash again';

  @override
  String get cancelOrder => 'Cancel order';

  @override
  String get cancelReasonField => 'Reason for cancelling';

  @override
  String get keepOrder => 'Keep';

  @override
  String elapsedMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count min', zero: 'just now');
    return '$_temp0';
  }

  @override
  String get walkIn => 'Walk-in';

  @override
  String get checkInTitle => 'Check in a car';

  @override
  String get checkIn => 'Check in';

  @override
  String checkedIn(String reference) {
    return '$reference checked in';
  }

  @override
  String get matchingCars => 'Registered cars';

  @override
  String get shiftTitle => 'Cashier';

  @override
  String get shiftSubtitle => 'Open the cashier, count and match the cash at close';

  @override
  String get noOpenShift => 'The cashier is not open. Count the cash in the drawer to open it.';

  @override
  String get openingFloatField => 'Cash in the drawer at opening';

  @override
  String get openingFloatHint => 'Leave empty if the drawer is empty.';

  @override
  String get openShift => 'Open cashier';

  @override
  String shiftOpenSince(String time) {
    return 'Open since $time';
  }

  @override
  String get shiftInvoices => 'Invoices';

  @override
  String get shiftCashTaken => 'Cash taken';

  @override
  String get shiftDiscounts => 'Discounts given';

  @override
  String get expectedCash => 'Expected in the drawer';

  @override
  String get closeShift => 'Close cashier';

  @override
  String get countedCashField => 'Cash counted in the drawer';

  @override
  String get drawerMatches => 'The drawer matches';

  @override
  String drawerShort(String amount) {
    return 'Short by $amount';
  }

  @override
  String drawerOver(String amount) {
    return 'Over by $amount';
  }

  @override
  String get varianceNoteField => 'Why does it not match?';

  @override
  String get varianceLabel => 'Difference';

  @override
  String get shiftClosed => 'Cashier closed';

  @override
  String get openShiftFirst => 'Open the cashier to take payment.';

  @override
  String get checkoutTitle => 'Payment';

  @override
  String get collectPayment => 'Collect payment';

  @override
  String get payOnly => 'Pay only';

  @override
  String get payAndDeliver => 'Pay and hand over';

  @override
  String get subtotalLabel => 'Services';

  @override
  String get discountLabel => 'Discount';

  @override
  String vatIncludedLabel(String rate) {
    return 'Includes VAT $rate%';
  }

  @override
  String vatAddedLabel(String rate) {
    return 'VAT $rate%';
  }

  @override
  String discountLimitHint(String limit) {
    return 'Your limit: $limit%';
  }

  @override
  String discountOverLimit(String limit) {
    return 'Above your limit of $limit%';
  }

  @override
  String get discountReasonField => 'Reason for the discount';

  @override
  String get cashReceivedField => 'Cash received';

  @override
  String get cashTooLittle => 'Less than the total';

  @override
  String changeDue(String amount) {
    return 'Change: $amount';
  }

  @override
  String get paidTitle => 'Paid';

  @override
  String get paidBadge => 'Paid';

  @override
  String get done => 'Done';

  @override
  String get darkMode => 'Night mode';

  @override
  String get inventoryTitle => 'Inventory';

  @override
  String get inventorySubtitle => 'Materials, stock, purchases and counts';

  @override
  String get stockTab => 'Stock';

  @override
  String get purchasesTab => 'Purchases';

  @override
  String get newPurchase => 'New purchase';

  @override
  String get addMaterial => 'Add material';

  @override
  String get noMaterials => 'No materials yet. Add the materials you use, such as shampoo or towels.';

  @override
  String lowStock(String min, String unit) {
    return 'Low: minimum $min $unit';
  }

  @override
  String minStockLabel(String min, String unit) {
    return 'Minimum $min $unit';
  }

  @override
  String unitCostLabel(String cost, String unit) {
    return 'Last cost $cost per $unit';
  }

  @override
  String get stockCount => 'Stock count';

  @override
  String get countedQuantity => 'Quantity counted';

  @override
  String get stockHistory => 'History';

  @override
  String get noMovements => 'No movements yet.';

  @override
  String get movementPurchase => 'Purchase';

  @override
  String get movementConsumption => 'Used by a wash';

  @override
  String get movementCount => 'Stock count';

  @override
  String get quantityInvalid => 'Enter a quantity, e.g. 2.5';

  @override
  String get unitField => 'Unit';

  @override
  String get unitHint => 'e.g. L, kg, pc';

  @override
  String get minStockField => 'Minimum stock';

  @override
  String get minStockHint => 'You are warned when stock falls to this level.';

  @override
  String get noPurchases => 'No purchases yet.';

  @override
  String get materialsSection => 'Materials';

  @override
  String get addMaterialLine => 'Add material';

  @override
  String get quantityField => 'Quantity';

  @override
  String get unitPriceField => 'Price per unit';

  @override
  String get addAtLeastOneMaterial => 'Add at least one material.';

  @override
  String get purchaseCategoryHint => 'Buying this material is recorded as an expense in this category.';

  @override
  String get serviceMaterials => 'Materials used';

  @override
  String get serviceMaterialsHint =>
      'What one sale of this service uses. It is taken from the branch\'s stock when the wash starts.';

  @override
  String get expensesTitle => 'Expenses';

  @override
  String get expensesSubtitle => 'Spending, suppliers and recurring bills';

  @override
  String get owedTab => 'Owed';

  @override
  String get suppliersTab => 'Suppliers';

  @override
  String get recurringTab => 'Recurring';

  @override
  String get newExpense => 'New expense';

  @override
  String get expenseCategories => 'Expense categories';

  @override
  String get expenseCategory => 'Category';

  @override
  String get amountField => 'Amount';

  @override
  String get paymentMethodField => 'Paid by';

  @override
  String get payFromDrawer => 'From the drawer';

  @override
  String get payCash => 'Cash';

  @override
  String get payBankTransfer => 'Bank transfer';

  @override
  String get payCard => 'Card';

  @override
  String get notPaidYet => 'Not paid yet';

  @override
  String get payFromDrawerHint => 'Taken from the cashier drawer today; the count at close expects it.';

  @override
  String get supplierField => 'Supplier';

  @override
  String get noSupplier => 'No supplier';

  @override
  String get owedToSupplierHint => 'Recorded as owed to this supplier until paid.';

  @override
  String get expenseDate => 'Date';

  @override
  String get payExpense => 'Pay with';

  @override
  String get thisMonth => 'This month';

  @override
  String get lastMonth => 'Last month';

  @override
  String get totalOwed => 'Total owed';

  @override
  String get totalSpent => 'Total';

  @override
  String get nothingOwed => 'Nothing is owed.';

  @override
  String get noExpenses => 'No expenses in this period.';

  @override
  String get recurringBadge => 'Recurring';

  @override
  String get addSupplier => 'Add supplier';

  @override
  String get noSuppliers => 'No suppliers yet.';

  @override
  String owedAmount(String amount) {
    return 'Owed $amount';
  }

  @override
  String get addRecurring => 'Add recurring expense';

  @override
  String get recurringHint => 'On its due date a recurring expense is recorded as owed, until it is paid.';

  @override
  String get noRecurring => 'No recurring expenses.';

  @override
  String nextDue(String date) {
    return 'Next: $date';
  }

  @override
  String get nextDueField => 'Next due date';

  @override
  String get recurringDescriptionHint => 'e.g. Shop rent';

  @override
  String get frequencyWeekly => 'Weekly';

  @override
  String get frequencyMonthly => 'Monthly';

  @override
  String get frequencyYearly => 'Yearly';

  @override
  String get cashPaidOut => 'Expenses paid from the drawer';

  @override
  String get expensesTotal => 'Expenses';

  @override
  String get netTotal => 'Net';

  @override
  String get dailySalesTitle => 'Daily sales';

  @override
  String get dailySalesSubtitle => 'Sales, cars and staff for any day';

  @override
  String get previousDay => 'Previous day';

  @override
  String get nextDay => 'Next day';

  @override
  String get today => 'Today';

  @override
  String get menuTooltip => 'Menu';

  @override
  String get tomorrow => 'Tomorrow';

  @override
  String get dayView => 'Day';

  @override
  String get weekView => 'Week';

  @override
  String weekRange(String date) {
    return 'Week from $date';
  }

  @override
  String get remindTomorrowTooltip => 'Remind tomorrow\'s bookings';

  @override
  String remindTomorrowTitle(int count) {
    return 'Remind $count of tomorrow\'s bookings';
  }

  @override
  String get remindTomorrowConfirm =>
      'WhatsApp will open for each customer with the reminder message, one after another.';

  @override
  String get noBookingsToRemind => 'No open bookings with a phone tomorrow';

  @override
  String get send => 'Send';

  @override
  String get noSalesThatDay => 'No sales or cars on this day.';

  @override
  String get salesTotal => 'Sales';

  @override
  String get averageTicket => 'Average invoice';

  @override
  String get vatTotal => 'VAT';

  @override
  String get carsCheckedIn => 'Cars checked in';

  @override
  String get carsInQueue => 'Still in the queue';

  @override
  String get byCashier => 'Cashiers';

  @override
  String get byHour => 'Sales by hour';

  @override
  String invoicesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count invoices', one: '1 invoice');
    return '$_temp0';
  }

  @override
  String carsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count cars', one: '1 car');
    return '$_temp0';
  }

  @override
  String get chooseWasher => 'Choose the washer who will wash the car.';

  @override
  String get noWashersInBranch => 'No staff work at this branch yet; add them under Staff.';

  @override
  String get isPackage => 'Package';

  @override
  String get isPackageHint => 'Bundles existing services at a discount';

  @override
  String get packagesSection => 'Packages';

  @override
  String get packageServicesSection => 'Services in the package';

  @override
  String get packageNeedsTwoServices => 'Choose at least two services';

  @override
  String get packageDiscountSection => 'Package discount';

  @override
  String get discountPercent => 'Percentage';

  @override
  String get packageDiscountField => 'Discount';

  @override
  String get packagePricesSection => 'Price per size';

  @override
  String discountOff(String discount) {
    return '$discount off';
  }

  @override
  String packageSaves(String amount) {
    return 'Saves $amount';
  }

  @override
  String get staffPinField => 'PIN (4–6 digits)';

  @override
  String get staffPinHint => 'Lets them switch in on a shared device from “Switch user”';

  @override
  String get staffPinKeepHint => 'Has a PIN; leave empty to keep it';

  @override
  String get maxDiscountField => 'Largest discount';

  @override
  String maxDiscountHint(String limit) {
    return 'Up to $limit% (your own limit)';
  }

  @override
  String get percentInvalid => 'Enter a percentage from 0 to 100';

  @override
  String get registerWalkInHint => 'Optional: the customer and car are saved with it';

  @override
  String get servicesSection => 'Services';

  @override
  String get chooseSizeForPrices => 'Services, packages and add-ons show with their prices for that size.';

  @override
  String get chooseMainService => 'Choose at least one main service.';

  @override
  String get bayField => 'Bay';

  @override
  String get noBayYet => 'Not yet';

  @override
  String get washersSection => 'Washers';

  @override
  String get orderTotal => 'Total';

  @override
  String aboutMinutes(int count) {
    return 'about $count min';
  }

  @override
  String checkedInBy(String name) {
    return 'Checked in by $name';
  }

  @override
  String get historyTitle => 'History';

  @override
  String get assignmentTitle => 'Bay, washers and notes';

  @override
  String cancelledBecause(String reason) {
    return 'Cancelled: $reason';
  }

  @override
  String get staffAffairsTitle => 'Staff affairs';

  @override
  String get staffAffairsSubtitle => 'Pay, commission and payroll';

  @override
  String get employeesTab => 'Pay and commission';

  @override
  String get payrollTab => 'Payroll';

  @override
  String get noCommission => 'No commission';

  @override
  String commissionPerCar(String amount) {
    return '$amount per car';
  }

  @override
  String commissionPercent(String percent) {
    return '$percent% of each car';
  }

  @override
  String salaryLabel(String amount) {
    return 'Salary $amount';
  }

  @override
  String get salaryTypeMonthly => 'Monthly';

  @override
  String get salaryTypeDaily => 'Daily';

  @override
  String get paySection => 'Pay';

  @override
  String get dailyPayHint => 'Their day wages are recorded in Staff Affairs each day when paid';

  @override
  String get dailyRateField => 'Usual day rate';

  @override
  String dailyWagesThisMonth(String amount) {
    return 'Daily wages this month: $amount';
  }

  @override
  String get dailyWageRecordTitle => 'Pay a day\'s wage';

  @override
  String get dailyWageAmountField => 'Amount';

  @override
  String get recordDailyWage => 'Record';

  @override
  String get dailyWageRecorded => 'Daily wage recorded';

  @override
  String dailyWagesSummary(String owed, String paid) {
    return 'Owed this month: $owed · paid: $paid';
  }

  @override
  String get recordDailyWageTitle => 'Record a daily wage';

  @override
  String get dailyWageOwedButton => 'Pay with the month\'s payroll';

  @override
  String get dailyWagePaidButton => 'Paid now';

  @override
  String get owedWagesThisMonthTitle => 'Daily wages owed this month';

  @override
  String get dailyWageHint => 'Record daily wages with the wage button next to the employee\'s name.';

  @override
  String get monthlySalaryField => 'Monthly salary';

  @override
  String get commissionField => 'Commission';

  @override
  String get noCommissionShort => 'None';

  @override
  String get perCarShort => 'Per car';

  @override
  String get perCarField => 'Amount per car';

  @override
  String get percentOfCarField => 'Share of the final invoice amount';

  @override
  String get commissionSplitHint => 'Split equally when several washers share a car';

  @override
  String get calculateThisMonth => 'Calculate this month';

  @override
  String get calculateLastMonth => 'Last month';

  @override
  String get noPayroll => 'No payroll yet';

  @override
  String get payrollPaid => 'Paid';

  @override
  String get payrollDraft => 'Draft, recalculated until paid';

  @override
  String commissionAmount(String amount) {
    return 'Commission $amount';
  }

  @override
  String get payPayroll => 'Pay payroll';

  @override
  String get edit => 'Edit';

  @override
  String get notSet => 'Not set';

  @override
  String get branchField => 'Branch';

  @override
  String get serialNumberField => 'Serial number';

  @override
  String get purchaseSection => 'Purchase';

  @override
  String get daysUnit => 'days';

  @override
  String get purchaseDateField => 'Purchase date';

  @override
  String get purchaseCostField => 'Purchase price';

  @override
  String get whatWasDoneField => 'What was done?';

  @override
  String get financialReportsTitle => 'Financial reports';

  @override
  String get financialReportsSubtitle => 'Profit and loss, cash flow and profitability';

  @override
  String get thisYear => 'This year';

  @override
  String get customPeriod => 'Custom';

  @override
  String get profitLossTab => 'Profit & loss';

  @override
  String get cashFlowTab => 'Cash flow';

  @override
  String get profitabilityTab => 'Profitability';

  @override
  String get noFiguresInPeriod => 'No sales or expenses in this period';

  @override
  String get profitLabel => 'Net profit';

  @override
  String get lossLabel => 'Net loss';

  @override
  String marginLabel(String percent) {
    return 'Margin $percent%';
  }

  @override
  String get revenueSection => 'Revenue';

  @override
  String get grossSales => 'Sales before discounts';

  @override
  String get netSales => 'Net sales';

  @override
  String get totalExpenses => 'Total expenses';

  @override
  String get ofWhichOwed => 'Of which still owed';

  @override
  String get profitLossNote =>
      'Net sales leave out VAT. Expenses count by their date, paid or owed: materials when bought, wages when payroll is paid.';

  @override
  String get moneyIn => 'Money in';

  @override
  String get moneyOut => 'Money out';

  @override
  String get netCashFlow => 'Net cash flow';

  @override
  String stillOwed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bills still owed',
      one: '1 bill still owed',
      zero: 'Nothing owed',
    );
    return '$_temp0';
  }

  @override
  String get byDay => 'By day';

  @override
  String get cashFlowNote =>
      'Money in is what customers paid; money out is expenses actually paid, on the day paid. Owed is what is unpaid today.';

  @override
  String get byBranch => 'By branch';

  @override
  String get materialsCost => 'Materials';

  @override
  String get serviceProfitNote => 'Net sales after discounts and VAT, less an estimate of materials at today\'s costs.';

  @override
  String get payLabel => 'Pay';

  @override
  String get washerProfitNote =>
      'Each car\'s value is split between its washers; pay is salary and commission in the period\'s payrolls.';

  @override
  String get appointmentsTitle => 'Bookings';

  @override
  String get bookedOnline => 'Booked on the website';

  @override
  String get appointmentsSubtitle => 'Booked cars, checked in when they arrive';

  @override
  String get newBooking => 'New booking';

  @override
  String get changeBooking => 'Change booking';

  @override
  String get checkInBooking => 'Check in the booked car';

  @override
  String get book => 'Book';

  @override
  String bookedAt(String time) {
    return 'Booked for $time';
  }

  @override
  String get bookingPhoneHint => 'To reach the customer; needed when the car is not registered';

  @override
  String get bookingTimeSection => 'Time';

  @override
  String get chooseServicesForTimes => 'Choose the services to see the free times.';

  @override
  String get noFreeTimes => 'No free times on this day.';

  @override
  String get appointmentBooked => 'Booked';

  @override
  String get appointmentPending => 'Awaiting confirmation';

  @override
  String get appointmentCheckedIn => 'Arrived';

  @override
  String get appointmentCancelled => 'Cancelled';

  @override
  String get appointmentNoShow => 'No-show';

  @override
  String get confirmBooking => 'Confirm booking';

  @override
  String get searchBookingsHint => 'Search by name, plate or phone';

  @override
  String get onlineFilter => 'Website';

  @override
  String get counterFilter => 'Counter';

  @override
  String hourLoad(int used, int capacity) {
    return '$used of $capacity booked';
  }

  @override
  String get noBookingsThatDay => 'No bookings on this day';

  @override
  String get cancelBooking => 'Cancel booking';

  @override
  String get markNoShow => 'Did not come';

  @override
  String get openOrder => 'Open the order';

  @override
  String get back => 'Back';

  @override
  String get chooseSizeFirst => 'Choose the vehicle size first';

  @override
  String get groupDaily => 'Every day';

  @override
  String get groupMore => 'Management';

  @override
  String get groupFinance => 'Finance';

  @override
  String get groupResources => 'Stock';

  @override
  String get groupPeople => 'Human resources';

  @override
  String get groupSetup => 'Setup';

  @override
  String get manageCategories => 'Expense categories';

  @override
  String get manageCategoriesHint => 'Add, rename or switch off categories';

  @override
  String get appointmentLate => 'Late';

  @override
  String get allFilter => 'All';

  @override
  String get graceMinutesField => 'Wait for late bookings (minutes)';

  @override
  String get minutesUnit => 'min';

  @override
  String get graceMinutesHint =>
      'Minutes after the booked time, e.g. 30 is half an hour. If the car has not come by then, the booking becomes a no-show. Leave empty to switch this off.';

  @override
  String get graceMinutesInvalid => 'Enter 5 to 720 minutes, or leave it empty';

  @override
  String checkedInWithBooking(String reference, String time) {
    return '$reference checked in and linked to its $time booking';
  }

  @override
  String get manageServiceCategoriesHint => 'Add, rename or switch off service categories';

  @override
  String get manageVehicleSizesHint => 'The sizes prices depend on, such as sedan and SUV';

  @override
  String get sharedDeviceField => 'Shared device';

  @override
  String get sharedDeviceHint => 'Turn on for a device several staff use, to switch users on it by PIN';

  @override
  String get sharedDeviceAllBranches => 'Switching users is on for staff of every branch';

  @override
  String sharedDeviceBranch(String branch) {
    return 'Switching users is on for staff of $branch';
  }

  @override
  String get sharedDeviceWhichBranch => 'Staff of which branch use this device?';

  @override
  String get dailyUsageTab => 'Daily usage';

  @override
  String get issueMaterials => 'Issue materials';

  @override
  String get movementIssue => 'Issued';

  @override
  String get issueNoteField => 'What for (optional)';

  @override
  String get issueNoteHint => 'e.g. today\'s supply';

  @override
  String get nothingInStock => 'Nothing is in stock at this branch. Record a purchase first.';

  @override
  String get noUsageThatDay => 'Nothing left the stock on this day';

  @override
  String usedByWashes(String value) {
    return 'Washes: $value';
  }

  @override
  String issuedByHand(String value) {
    return 'Issued: $value';
  }

  @override
  String get usageCostTotal => 'Cost of what was used';

  @override
  String get usageCostHint => 'An estimate at today\'s costs, already an expense when bought';

  @override
  String get issuesByHandSection => 'Issues';

  @override
  String supplierLabel(String value) {
    return 'Supplier: $value';
  }

  @override
  String get stockIssueSubtitle => 'Issue the day\'s materials to staff';

  @override
  String get receivedByField => 'Received by';

  @override
  String receivedByLabel(String name) {
    return 'Received by $name';
  }

  @override
  String availableQuantity(String value) {
    return 'In stock: $value';
  }

  @override
  String onlyInStock(String name, String quantity, String unit) {
    return 'Only $quantity $unit of $name is in stock';
  }

  @override
  String get chooseReceiver => 'Choose who receives them';

  @override
  String get materialsIssued => 'Materials issued';

  @override
  String get materialField => 'Material';

  @override
  String get chooseMaterialFirst => 'Choose the material';

  @override
  String get addOneMaterial => 'Add at least one material to the list';

  @override
  String issueListSection(int count) {
    return 'Materials to issue ($count)';
  }

  @override
  String get issueListEmpty => 'Choose a material and its quantity, then press «Add material».';

  @override
  String get movementReversal => 'Issue cancelled';

  @override
  String get cancelIssueTitle => 'Cancel issue';

  @override
  String cancelIssueConfirm(String what) {
    return 'Cancel issuing $what? The quantity goes back in stock, and the issue stays on record as cancelled.';
  }

  @override
  String issueCancelledBy(String name) {
    return 'Cancelled by $name';
  }

  @override
  String get movementCancellation => 'Purchase cancelled';

  @override
  String get cancelPurchase => 'Cancel purchase';

  @override
  String get cancelPurchaseConfirm =>
      'This purchase\'s quantities leave the stock and its expense is removed. The purchase stays listed as cancelled.';

  @override
  String get newSupplierButton => 'New supplier';

  @override
  String get sourcePurchase => 'Inventory purchase';

  @override
  String get sourcePayroll => 'Payroll';

  @override
  String get materialsExpenseTitle => 'Are these materials for the stock?';

  @override
  String get materialsExpenseHint =>
      'This category is for stock materials. Record it as a purchase so the stock goes up and the expense is recorded for you; recording it here does not raise the stock.';

  @override
  String get openInventory => 'Open inventory';

  @override
  String get cancelPayrollPayment => 'Cancel payroll payment';

  @override
  String get cancelPayrollPaymentConfirm =>
      'This month\'s expense is removed and the payroll is a draft again, to review and pay again. If the money already reached the staff, this does not get it back.';

  @override
  String get newMaterialOption => '+ New material…';

  @override
  String get addToList => 'Add material';

  @override
  String purchaseListSection(int count) {
    return 'Materials bought ($count)';
  }

  @override
  String get purchaseListEmpty => 'Choose a material, enter its quantity and price, then press «Add material».';

  @override
  String get savePurchase => 'Save purchase';

  @override
  String get payBenefit => 'BenefitPay';

  @override
  String get shiftCardTaken => 'Card payments';

  @override
  String get shiftBenefitTaken => 'BenefitPay payments';

  @override
  String get cardPaymentHint => 'Record the payment after it succeeds on the card machine.';

  @override
  String get benefitPaymentHint => 'Record the payment after confirming the money reached the car wash account.';

  @override
  String get openShiftBlocksSignOutTitle => 'Close your cashier first';

  @override
  String openShiftBlocksSignOut(String branches) {
    return 'Close your cashier at $branches before signing out; count the drawer first.';
  }

  @override
  String get goToShift => 'Go to the cashier';

  @override
  String get autoClosedShiftWarning =>
      'Your last cashier closed automatically at closing time without a count. The owner or a manager enters the real count.';

  @override
  String get noBookingActions => 'No actions are available on this booking.';

  @override
  String get editProfile => 'Edit my profile';

  @override
  String get profileSaved => 'Profile updated';

  @override
  String get changePassword => 'Change password';

  @override
  String get newPasswordField => 'New password (8+ characters)';

  @override
  String get confirmPasswordField => 'Confirm new password';

  @override
  String get passwordsDoNotMatch => 'Passwords do not match';

  @override
  String get passwordTooShort => 'At least 8 characters';

  @override
  String get passwordChanged => 'Password changed';

  @override
  String get confirmAction => 'Confirm';

  @override
  String get returnToService => 'Return to service';

  @override
  String get thisWeek => 'This week';

  @override
  String get totalHoursLabel => 'Total hours';

  @override
  String get uncountedShiftsTitle => 'Cashiers closed automatically, not counted yet';

  @override
  String get enterCount => 'Enter the count';

  @override
  String get pointsTitle => 'Points system';

  @override
  String get pointsEnabledField => 'Turn on points';

  @override
  String get pointsEnabledHint =>
      'A registered customer earns points on what they pay and spends them for money off. Turning it off keeps their points.';

  @override
  String get pointsEarnField => 'Paid to earn one point';

  @override
  String get pointsRedeemPointsField => 'Points to spend at a time';

  @override
  String get pointsRedeemValueField => 'Money off for those points';

  @override
  String get pointsExpiryField => 'Points lapse after no activity for';

  @override
  String get pointsExpiryHint => 'Leave empty so points never lapse.';

  @override
  String get pointsMonthsUnit => 'months';

  @override
  String get pointsFieldInvalid => 'Enter more than zero';

  @override
  String get pointsExpiryInvalid => 'From 1 to 120 months';

  @override
  String pointsRuleSummary(String earn, int points, String value) {
    return 'Every $earn earns a point; $points points give $value off.';
  }

  @override
  String get customerPointsTitle => 'Customer points';

  @override
  String pointsBalance(int count) {
    return 'Balance: $count points';
  }

  @override
  String pointsWillEarn(int count) {
    return 'This invoice earns $count points';
  }

  @override
  String pointsNeedMore(int points) {
    return 'Needs $points points to spend';
  }

  @override
  String pointsRedeemLine(int points, String value) {
    return 'Spend $points points = $value off';
  }

  @override
  String get pointsRedeemLess => 'Spend fewer points';

  @override
  String get pointsRedeemMore => 'Spend more points';

  @override
  String pointsEarnedNow(int earned, int balance) {
    return 'Earned $earned points; balance $balance';
  }

  @override
  String get pointsMovementEarned => 'Points earned';

  @override
  String get pointsMovementRedeemed => 'Points spent';

  @override
  String get pointsMovementExpired => 'Points lapsed';

  @override
  String get noPointsYet => 'No points movements yet';

  @override
  String get membershipsTitle => 'Memberships';

  @override
  String get membershipsEnabledField => 'Turn on memberships';

  @override
  String get membershipsEnabledHint =>
      'Sell washes paid in advance, or a subscription, with the terms you set. Turning it off keeps what customers bought.';

  @override
  String get membershipPlansTitle => 'Membership plans';

  @override
  String get addMembershipPlan => 'Add a plan';

  @override
  String get noMembershipPlans => 'No plans yet. The owner adds them in settings.';

  @override
  String get membershipNameHint => 'e.g. 10-wash membership';

  @override
  String get membershipPriceField => 'Price';

  @override
  String get membershipUnlimited => 'No limit on washes';

  @override
  String get membershipWashesField => 'Number of washes';

  @override
  String get membershipValidityField => 'Valid for how many days';

  @override
  String get membershipScopeField => 'Who it is for';

  @override
  String get membershipForCustomer => 'Any of the customer\'s cars';

  @override
  String get membershipForOneCar => 'One car';

  @override
  String get membershipServicesField => 'Services covered';

  @override
  String get membershipChooseServices => 'Choose at least one service';

  @override
  String get membershipPlanOn => 'Offered for sale';

  @override
  String get membershipPlanOff => 'not for sale';

  @override
  String membershipWashes(int count) {
    return '$count washes';
  }

  @override
  String membershipValidity(int days) {
    return '$days days';
  }

  @override
  String membershipWashesLeft(int count) {
    return '$count washes left';
  }

  @override
  String membershipUntil(String date) {
    return 'until $date';
  }

  @override
  String get membershipSell => 'Sell';

  @override
  String get membershipCarField => 'Which car';

  @override
  String get membershipStop => 'Stop membership';

  @override
  String get membershipStopExplained =>
      'No more washes can be taken from it. No money is returned here, so settle that with the customer yourself.';

  @override
  String get membershipStopped => 'stopped';

  @override
  String membershipUse(String name) {
    return 'Use $name';
  }

  @override
  String get membershipsSoldTile => 'Memberships sold';

  @override
  String get whatsAppButton => 'Message on WhatsApp';

  @override
  String get whatsAppRemind => 'Remind on WhatsApp';

  @override
  String get whatsAppNotOpened => 'WhatsApp could not be opened.';

  @override
  String get messageTemplatesTitle => 'Message templates';

  @override
  String get messageTemplatesSubtitle => 'The WhatsApp messages staff send';

  @override
  String get messageTemplatesHint =>
      'Write each message as you like. Tap a word below it to insert it where the cursor is; it becomes the customer\'s details when the message is sent.';

  @override
  String get messageTemplateReady => 'Car ready';

  @override
  String get messageTemplateReminder => 'Booking reminder';

  @override
  String get messageTemplateGreeting => 'Greeting';

  @override
  String get messageTemplatePreview => 'Preview';

  @override
  String get messageTemplateRestore => 'Restore the default text';

  @override
  String get messageSampleName => 'Hussain';

  @override
  String get whatsAppSend => 'Send a WhatsApp message';

  @override
  String get messageTemplateThanks => 'Thanks after handing over';

  @override
  String get membershipAfterSaving => 'Save the customer first; their page then lets you sell a membership.';

  @override
  String get refundTitle => 'Refund';

  @override
  String get refundsLabel => 'Refunds';

  @override
  String get refundReasonField => 'Reason for the refund';

  @override
  String refundAmountBy(String amount, String method) {
    return '$amount by $method';
  }

  @override
  String get refundNothingToPay => 'This invoice had nothing to pay.';

  @override
  String get refundCashHint =>
      'Take the cash from the drawer of the cashier who collected it if still open, otherwise from your own. The invoice stays on record as refunded, the order goes back to unpaid, and points or a membership wash go back too.';

  @override
  String get refundHint =>
      'Return the money yourself the same way it was paid; the app only records it. The invoice stays on record as refunded, the order goes back to unpaid, and points or a membership wash go back too.';

  @override
  String get pointsMovementRefund => 'Points put right after a refund';

  @override
  String get settingsGeneralSection => 'Car wash details';

  @override
  String get settingsRewardsSection => 'Memberships and points';

  @override
  String get membershipPlansHint =>
      'Washes the customer pays for in advance and uses over several visits. To group services into one visit at a lower price, add a package in services and prices instead.';

  @override
  String get homeTitle => 'Home';

  @override
  String get offersTitle => 'Offers';

  @override
  String get offersSubtitle => 'What the customer page shows, with the prices';

  @override
  String get addOffer => 'Add offer';

  @override
  String get editOffer => 'Edit offer';

  @override
  String get offersPageHint => 'Customers see the active offers on your public page (add your site address before it):';

  @override
  String get noOffersYet => 'No offers yet. Add one to show it to your customers.';

  @override
  String get offerTitleField => 'Title';

  @override
  String get offerTitleMissing => 'Enter the offer\'s title';

  @override
  String get offerDescriptionField => 'Description (optional)';

  @override
  String get offerPriceField => 'Price (optional)';

  @override
  String get offerNoExpiry => 'No end date';

  @override
  String get offerPickExpiry => 'End date';

  @override
  String get offerExpires => 'Until';

  @override
  String get offerActiveField => 'Shown on the customer page';

  @override
  String get deleteOfferTitle => 'Delete the offer?';

  @override
  String get deleteOfferConfirm => 'It disappears from the customer page right away.';

  @override
  String get queueDelayField => 'Longest wait before the wash and before pickup (minutes)';

  @override
  String get queueDelayHint =>
      'A car waiting for its wash, or ready and not collected, for longer than this shows as delayed. The wash itself is timed by its services, so a car is not late before they are done.';

  @override
  String get socialLinksSection => 'Social accounts';

  @override
  String get socialLinksHint =>
      'Shown on the customer page. Write a link or just the username; for WhatsApp, the number. Leave a field empty to hide it.';

  @override
  String get mapsLinkField => 'Location on the map';

  @override
  String get mapsLinkHint =>
      'Open the branch in Google Maps, tap Share, and paste the link here. It appears on the customer page.';

  @override
  String get queueDelayInvalid => 'Enter 5 to 240 minutes';

  @override
  String get dashboardSubtitle => 'Here is your car wash today';

  @override
  String get dashboardOperationsTitle => 'Right now';

  @override
  String get dashboardCarsInWash => 'cars in the wash';

  @override
  String get dashboardWashEmpty => 'No cars in the wash right now';

  @override
  String dashboardDelayed(int count) {
    return 'Delayed: $count';
  }

  @override
  String get dashboardDelayedHint => 'Past their time in the stage · tap to open the queue';

  @override
  String get dashboardNoneDelayed => 'No car is delayed';

  @override
  String get dashboardSalesToday => 'Sales today';

  @override
  String dashboardVsLastWeek(String change, String weekday) {
    return '$change% on last $weekday';
  }

  @override
  String get dashboardCarsToday => 'Cars today';

  @override
  String dashboardDelivered(int count) {
    return '$count handed over';
  }

  @override
  String get dashboardBookingsToday => 'Bookings today';

  @override
  String dashboardNextBooking(String time) {
    return 'Next at $time';
  }

  @override
  String get dashboardNoMoreBookings => 'None still to come';

  @override
  String get dashboardAverageWait => 'Average wait';

  @override
  String get dashboardAverageWaitHint => 'From joining the queue to the wash starting';

  @override
  String get dashboardAttentionTitle => 'Needs your attention';

  @override
  String dashboardPendingBookings(int count) {
    return 'Bookings to confirm: $count';
  }

  @override
  String get dashboardPendingBookingsHint => 'Made on the customer page';

  @override
  String dashboardLowStock(int count) {
    return 'Materials at their minimum: $count';
  }

  @override
  String dashboardUncountedShifts(int count) {
    return 'Drawers not counted: $count';
  }

  @override
  String get dashboardUncountedShiftsHint => 'Shifts closed on their own; count them on the daily sales report';

  @override
  String get dashboardSalesWeek => 'Sales · last 7 days';

  @override
  String get dashboardToday => 'Today';

  @override
  String get dashboardQuickActions => 'Quick actions';

  @override
  String get messageTemplateComeback => 'We miss you';

  @override
  String get reportsTitle => 'Reports';

  @override
  String get reportsSubtitle => 'Sales, profit, drawers, operations and customers';

  @override
  String get cashControlTitle => 'Drawers and discounts';

  @override
  String get cashControlHint => 'Cash short or over, discounts and refunds, and who gave them';

  @override
  String get operationsReportTitle => 'Operations';

  @override
  String get operationsReportHint => 'Time in each stage and the share of cars delayed';

  @override
  String get customersReportTitle => 'Customers report';

  @override
  String get customersReportHint => 'New, returning, most frequent, and those who stopped coming';

  @override
  String get materialsUsageHint => 'Stock and the materials used each day';

  @override
  String get cashShort => 'Cash short';

  @override
  String get cashOver => 'Cash over';

  @override
  String get discountsSection => 'Discounts';

  @override
  String get drawersSection => 'Drawers';

  @override
  String drawersSummary(int closed, int counted) {
    return '$closed shifts closed, $counted of them counted';
  }

  @override
  String get drawersAllMatched => 'Every drawer matched';

  @override
  String get notCounted => 'Not counted';

  @override
  String timesCount(int count) {
    return '$count times';
  }

  @override
  String get largestSection => 'Largest';

  @override
  String get noReason => 'No reason given';

  @override
  String get noCarsInPeriod => 'No cars were checked in during this period';

  @override
  String get opsCheckedIn => 'Cars checked in';

  @override
  String get opsDelivered => 'Handed over';

  @override
  String get opsCancelled => 'Cancelled';

  @override
  String get opsDelayedShare => 'Delayed';

  @override
  String get stageTimesSection => 'Average time in each stage';

  @override
  String get stageWaiting => 'Waiting for the wash';

  @override
  String get stageWashing => 'Washing';

  @override
  String get stagePickup => 'Ready until picked up';

  @override
  String get stageTotal => 'Check-in to hand-over';

  @override
  String get slowestStageNote => 'The longest stage, in red, is where the wash is held up.';

  @override
  String delayedNote(int minutes) {
    return 'A car counts as delayed after more than $minutes minutes waiting for the wash or for pickup, or when its wash runs past the time its services take.';
  }

  @override
  String get custVisited => 'Customers who came';

  @override
  String get custNew => 'New';

  @override
  String get custReturning => 'Returning';

  @override
  String get custWithout => 'Cars without a customer';

  @override
  String get topCustomersSection => 'Most frequent';

  @override
  String visitsCount(int count) {
    return '$count visits';
  }

  @override
  String lapsedSection(int days) {
    return 'Not back for $days days';
  }

  @override
  String get lapsedNote =>
      'Send them the \"We miss you\" message from the WhatsApp button; its wording is in the message templates.';

  @override
  String lastVisit(String date) {
    return 'Last visit $date';
  }

  @override
  String get noLapsed => 'Every customer has been back lately';

  @override
  String get settingsCarWashPage => 'Car wash and contact';

  @override
  String get settingsCarWashPageHint => 'Name, language, contact and opening hours';

  @override
  String get settingsOperationsPage => 'Operations';

  @override
  String get settingsOperationsPageHint => 'Bays, queue and bookings';

  @override
  String get settingsFinancePage => 'Finance';

  @override
  String get settingsFinancePageHint => 'VAT, prices and expense categories';

  @override
  String get settingsCustomersPage => 'Customers';

  @override
  String get settingsCustomersPageHint => 'Points, memberships and customer messages';

  @override
  String get contactAndHoursTitle => 'Contact and opening hours';

  @override
  String get contactAndHoursHint => 'Phone, address, map and opening hours';

  @override
  String get branchesManagedHint => 'Each branch has its own contact, hours and bays on the Branches page';

  @override
  String get addBranchHint => 'Add another branch when you expand';

  @override
  String get addWhatTitle => 'What are you recording?';

  @override
  String get addOrdinaryExpense => 'Ordinary expense';

  @override
  String get addOrdinaryExpenseHint => 'Rent, electricity, maintenance, wages… does not change the stock';

  @override
  String get addMaterialsPurchase => 'Materials for the stock';

  @override
  String get addMaterialsPurchaseHint => 'Adds to the stock and is recorded as an expense automatically';

  @override
  String get recordAsPurchase => 'Record it as a purchase';

  @override
  String get chooseBranchTitle => 'For which branch?';

  @override
  String get openPurchaseInInventory => 'View the purchase in the inventory';

  @override
  String get payThisExpense => 'Pay this expense';
}
