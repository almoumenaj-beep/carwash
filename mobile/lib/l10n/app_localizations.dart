import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('ar'), Locale('en')];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Lamma Thahabia'**
  String get appTitle;

  /// No description provided for @signInTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signInTitle;

  /// No description provided for @signInSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to your car wash'**
  String get signInSubtitle;

  /// No description provided for @loginField.
  ///
  /// In en, this message translates to:
  /// **'Email or phone'**
  String get loginField;

  /// No description provided for @passwordField.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get passwordField;

  /// No description provided for @signInButton.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signInButton;

  /// No description provided for @fieldRequired.
  ///
  /// In en, this message translates to:
  /// **'This field is required'**
  String get fieldRequired;

  /// No description provided for @switchUserWithPin.
  ///
  /// In en, this message translates to:
  /// **'Switch user with PIN'**
  String get switchUserWithPin;

  /// No description provided for @signInWithPassword.
  ///
  /// In en, this message translates to:
  /// **'Sign in with password instead'**
  String get signInWithPassword;

  /// No description provided for @pinTitle.
  ///
  /// In en, this message translates to:
  /// **'Who is working now?'**
  String get pinTitle;

  /// No description provided for @pinField.
  ///
  /// In en, this message translates to:
  /// **'PIN'**
  String get pinField;

  /// No description provided for @pinSignInButton.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get pinSignInButton;

  /// No description provided for @noStaffWithPin.
  ///
  /// In en, this message translates to:
  /// **'Nobody on this device has a PIN yet. Sign in with a password and set one from your profile.'**
  String get noStaffWithPin;

  /// No description provided for @greeting.
  ///
  /// In en, this message translates to:
  /// **'Hello, {name}'**
  String greeting(String name);

  /// No description provided for @ownerBadge.
  ///
  /// In en, this message translates to:
  /// **'Owner'**
  String get ownerBadge;

  /// No description provided for @rolesSection.
  ///
  /// In en, this message translates to:
  /// **'Roles'**
  String get rolesSection;

  /// No description provided for @branchesSection.
  ///
  /// In en, this message translates to:
  /// **'Branches'**
  String get branchesSection;

  /// No description provided for @allBranches.
  ///
  /// In en, this message translates to:
  /// **'All branches'**
  String get allBranches;

  /// No description provided for @noBranches.
  ///
  /// In en, this message translates to:
  /// **'No branches assigned yet'**
  String get noBranches;

  /// No description provided for @permissionsSection.
  ///
  /// In en, this message translates to:
  /// **'Permissions'**
  String get permissionsSection;

  /// No description provided for @permissionsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No permissions} =1{1 permission} other{{count} permissions}}'**
  String permissionsCount(int count);

  /// No description provided for @switchUser.
  ///
  /// In en, this message translates to:
  /// **'Switch user'**
  String get switchUser;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @changeLanguage.
  ///
  /// In en, this message translates to:
  /// **'العربية'**
  String get changeLanguage;

  /// No description provided for @setPin.
  ///
  /// In en, this message translates to:
  /// **'Set PIN'**
  String get setPin;

  /// No description provided for @currentPasswordField.
  ///
  /// In en, this message translates to:
  /// **'Current password'**
  String get currentPasswordField;

  /// No description provided for @newPinField.
  ///
  /// In en, this message translates to:
  /// **'New PIN (4–6 digits)'**
  String get newPinField;

  /// No description provided for @confirmPinField.
  ///
  /// In en, this message translates to:
  /// **'Confirm PIN'**
  String get confirmPinField;

  /// No description provided for @pinMustBeDigits.
  ///
  /// In en, this message translates to:
  /// **'Use 4 to 6 digits'**
  String get pinMustBeDigits;

  /// No description provided for @pinsDoNotMatch.
  ///
  /// In en, this message translates to:
  /// **'PINs do not match'**
  String get pinsDoNotMatch;

  /// No description provided for @pinSaved.
  ///
  /// In en, this message translates to:
  /// **'PIN saved'**
  String get pinSaved;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @networkError.
  ///
  /// In en, this message translates to:
  /// **'Cannot reach the server. Check your connection and try again.'**
  String get networkError;

  /// No description provided for @unexpectedError.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get unexpectedError;

  /// No description provided for @saved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get saved;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @listSeparator.
  ///
  /// In en, this message translates to:
  /// **', '**
  String get listSeparator;

  /// No description provided for @rolesTitle.
  ///
  /// In en, this message translates to:
  /// **'Roles and permissions'**
  String get rolesTitle;

  /// No description provided for @rolesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Roles and their permissions'**
  String get rolesSubtitle;

  /// No description provided for @staffTitle.
  ///
  /// In en, this message translates to:
  /// **'Staff accounts'**
  String get staffTitle;

  /// No description provided for @staffSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Accounts, roles and branches'**
  String get staffSubtitle;

  /// No description provided for @devicesTitle.
  ///
  /// In en, this message translates to:
  /// **'Devices'**
  String get devicesTitle;

  /// No description provided for @devicesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Phones and tablets signed in'**
  String get devicesSubtitle;

  /// No description provided for @newRole.
  ///
  /// In en, this message translates to:
  /// **'New role'**
  String get newRole;

  /// No description provided for @roleName.
  ///
  /// In en, this message translates to:
  /// **'Role name'**
  String get roleName;

  /// No description provided for @allPermissions.
  ///
  /// In en, this message translates to:
  /// **'All permissions'**
  String get allPermissions;

  /// No description provided for @ownerRoleLocked.
  ///
  /// In en, this message translates to:
  /// **'The owner role always has every permission and cannot be changed.'**
  String get ownerRoleLocked;

  /// No description provided for @readOnlyRole.
  ///
  /// In en, this message translates to:
  /// **'You can view roles but not change them.'**
  String get readOnlyRole;

  /// No description provided for @staffCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No staff} =1{1 staff member} other{{count} staff}}'**
  String staffCount(int count);

  /// No description provided for @deleteRole.
  ///
  /// In en, this message translates to:
  /// **'Delete role'**
  String get deleteRole;

  /// No description provided for @deleteRoleConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete the role “{name}”?'**
  String deleteRoleConfirm(String name);

  /// No description provided for @newStaff.
  ///
  /// In en, this message translates to:
  /// **'Add staff'**
  String get newStaff;

  /// No description provided for @staffName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get staffName;

  /// No description provided for @emailField.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get emailField;

  /// No description provided for @phoneField.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get phoneField;

  /// No description provided for @emailOrPhoneRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter an email or a phone number'**
  String get emailOrPhoneRequired;

  /// No description provided for @passwordKeepHint.
  ///
  /// In en, this message translates to:
  /// **'Leave empty to keep the current password'**
  String get passwordKeepHint;

  /// No description provided for @allBranchesSwitch.
  ///
  /// In en, this message translates to:
  /// **'Works in all branches'**
  String get allBranchesSwitch;

  /// No description provided for @activeSwitch.
  ///
  /// In en, this message translates to:
  /// **'Account active'**
  String get activeSwitch;

  /// No description provided for @inactive.
  ///
  /// In en, this message translates to:
  /// **'Deactivated'**
  String get inactive;

  /// No description provided for @noDevices.
  ///
  /// In en, this message translates to:
  /// **'No devices have signed in yet'**
  String get noDevices;

  /// No description provided for @revokeDevice.
  ///
  /// In en, this message translates to:
  /// **'Revoke'**
  String get revokeDevice;

  /// No description provided for @revokeDeviceConfirm.
  ///
  /// In en, this message translates to:
  /// **'Sign out “{name}” and stop PIN switching on it?'**
  String revokeDeviceConfirm(String name);

  /// No description provided for @lastSignIn.
  ///
  /// In en, this message translates to:
  /// **'Last sign-in: {date}'**
  String lastSignIn(String date);

  /// No description provided for @revoked.
  ///
  /// In en, this message translates to:
  /// **'Revoked'**
  String get revoked;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Car wash settings'**
  String get settingsTitle;

  /// No description provided for @settingsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Car wash, operations, finance and customers'**
  String get settingsSubtitle;

  /// No description provided for @carWashName.
  ///
  /// In en, this message translates to:
  /// **'Car wash name'**
  String get carWashName;

  /// No description provided for @currency.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get currency;

  /// No description provided for @currencyLocked.
  ///
  /// In en, this message translates to:
  /// **'Set when the account was opened; it cannot be changed'**
  String get currencyLocked;

  /// No description provided for @currencyDecimals.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{no decimals} =1{1 decimal place} other{{count} decimal places}}'**
  String currencyDecimals(int count);

  /// No description provided for @vatSection.
  ///
  /// In en, this message translates to:
  /// **'VAT'**
  String get vatSection;

  /// No description provided for @vatRate.
  ///
  /// In en, this message translates to:
  /// **'VAT rate'**
  String get vatRate;

  /// No description provided for @vatRateInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a rate between 0 and 100'**
  String get vatRateInvalid;

  /// No description provided for @pricesIncludeVat.
  ///
  /// In en, this message translates to:
  /// **'Prices include VAT'**
  String get pricesIncludeVat;

  /// No description provided for @vatNumber.
  ///
  /// In en, this message translates to:
  /// **'VAT registration number'**
  String get vatNumber;

  /// No description provided for @languageField.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageField;

  /// No description provided for @timezoneField.
  ///
  /// In en, this message translates to:
  /// **'Time zone'**
  String get timezoneField;

  /// No description provided for @arabicLanguage.
  ///
  /// In en, this message translates to:
  /// **'العربية'**
  String get arabicLanguage;

  /// No description provided for @englishLanguage.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get englishLanguage;

  /// No description provided for @branchesTitle.
  ///
  /// In en, this message translates to:
  /// **'Branches'**
  String get branchesTitle;

  /// No description provided for @branchesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Branches, opening hours and bays'**
  String get branchesSubtitle;

  /// No description provided for @newBranch.
  ///
  /// In en, this message translates to:
  /// **'New branch'**
  String get newBranch;

  /// No description provided for @branchName.
  ///
  /// In en, this message translates to:
  /// **'Branch name'**
  String get branchName;

  /// No description provided for @branchCode.
  ///
  /// In en, this message translates to:
  /// **'Branch code'**
  String get branchCode;

  /// No description provided for @branchCodeHint.
  ///
  /// In en, this message translates to:
  /// **'A short code, e.g. MAIN or RIF-1'**
  String get branchCodeHint;

  /// No description provided for @addressField.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get addressField;

  /// No description provided for @branchActive.
  ///
  /// In en, this message translates to:
  /// **'Branch is open for business'**
  String get branchActive;

  /// No description provided for @branchClosed.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get branchClosed;

  /// No description provided for @openingHours.
  ///
  /// In en, this message translates to:
  /// **'Opening hours'**
  String get openingHours;

  /// No description provided for @closedDay.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get closedDay;

  /// No description provided for @opensAt.
  ///
  /// In en, this message translates to:
  /// **'Opens'**
  String get opensAt;

  /// No description provided for @closesAt.
  ///
  /// In en, this message translates to:
  /// **'Closes'**
  String get closesAt;

  /// No description provided for @baysSection.
  ///
  /// In en, this message translates to:
  /// **'Bays'**
  String get baysSection;

  /// No description provided for @addBay.
  ///
  /// In en, this message translates to:
  /// **'Add bay'**
  String get addBay;

  /// No description provided for @editBay.
  ///
  /// In en, this message translates to:
  /// **'Edit bay'**
  String get editBay;

  /// No description provided for @bayWork.
  ///
  /// In en, this message translates to:
  /// **'What this bay takes'**
  String get bayWork;

  /// No description provided for @bayWorkHint.
  ///
  /// In en, this message translates to:
  /// **'Choose none for a bay that takes every kind of work.'**
  String get bayWorkHint;

  /// No description provided for @bayAllWork.
  ///
  /// In en, this message translates to:
  /// **'All work'**
  String get bayAllWork;

  /// No description provided for @moveToBayFor.
  ///
  /// In en, this message translates to:
  /// **'Move to {category} bay'**
  String moveToBayFor(String category);

  /// No description provided for @bayName.
  ///
  /// In en, this message translates to:
  /// **'Bay name'**
  String get bayName;

  /// No description provided for @noBays.
  ///
  /// In en, this message translates to:
  /// **'No bays yet. Add the wash bays or stations of this branch.'**
  String get noBays;

  /// No description provided for @bayOutOfService.
  ///
  /// In en, this message translates to:
  /// **'Out of service'**
  String get bayOutOfService;

  /// No description provided for @deleteBranch.
  ///
  /// In en, this message translates to:
  /// **'Delete branch'**
  String get deleteBranch;

  /// No description provided for @deleteBranchConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete “{name}” permanently? This is only possible for a branch that was never used; otherwise, close it instead.'**
  String deleteBranchConfirm(String name);

  /// No description provided for @branchDeleted.
  ///
  /// In en, this message translates to:
  /// **'Branch deleted'**
  String get branchDeleted;

  /// No description provided for @accountTitle.
  ///
  /// In en, this message translates to:
  /// **'My account'**
  String get accountTitle;

  /// No description provided for @noSectionsYet.
  ///
  /// In en, this message translates to:
  /// **'Your role has no sections yet. Ask the owner to give you the permissions you need.'**
  String get noSectionsYet;

  /// No description provided for @customersTitle.
  ///
  /// In en, this message translates to:
  /// **'Customers'**
  String get customersTitle;

  /// No description provided for @customersSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Customers and their cars'**
  String get customersSubtitle;

  /// No description provided for @newCustomer.
  ///
  /// In en, this message translates to:
  /// **'New customer'**
  String get newCustomer;

  /// No description provided for @customerSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search by name, phone or plate'**
  String get customerSearchHint;

  /// No description provided for @noCustomers.
  ///
  /// In en, this message translates to:
  /// **'No customers yet'**
  String get noCustomers;

  /// No description provided for @noCustomerMatches.
  ///
  /// In en, this message translates to:
  /// **'No customer matches. Register them as a new customer.'**
  String get noCustomerMatches;

  /// No description provided for @customerName.
  ///
  /// In en, this message translates to:
  /// **'Customer name'**
  String get customerName;

  /// No description provided for @notesField.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get notesField;

  /// No description provided for @marketingConsent.
  ///
  /// In en, this message translates to:
  /// **'Agrees to receive offers and messages'**
  String get marketingConsent;

  /// No description provided for @marketingConsentHint.
  ///
  /// In en, this message translates to:
  /// **'Ask the customer; marketing messages are sent only with their consent'**
  String get marketingConsentHint;

  /// No description provided for @vehiclesSection.
  ///
  /// In en, this message translates to:
  /// **'Cars'**
  String get vehiclesSection;

  /// No description provided for @addVehicle.
  ///
  /// In en, this message translates to:
  /// **'Add car'**
  String get addVehicle;

  /// No description provided for @noVehicles.
  ///
  /// In en, this message translates to:
  /// **'No cars yet'**
  String get noVehicles;

  /// No description provided for @plateNumber.
  ///
  /// In en, this message translates to:
  /// **'Plate number'**
  String get plateNumber;

  /// No description provided for @vehicleSize.
  ///
  /// In en, this message translates to:
  /// **'Vehicle size'**
  String get vehicleSize;

  /// No description provided for @sizeUnknown.
  ///
  /// In en, this message translates to:
  /// **'Size not set'**
  String get sizeUnknown;

  /// No description provided for @vehicleMake.
  ///
  /// In en, this message translates to:
  /// **'Make'**
  String get vehicleMake;

  /// No description provided for @vehicleModel.
  ///
  /// In en, this message translates to:
  /// **'Model'**
  String get vehicleModel;

  /// No description provided for @vehicleColor.
  ///
  /// In en, this message translates to:
  /// **'Colour'**
  String get vehicleColor;

  /// No description provided for @catalogTitle.
  ///
  /// In en, this message translates to:
  /// **'Services & prices'**
  String get catalogTitle;

  /// No description provided for @catalogSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Services, add-ons, vehicle sizes and prices'**
  String get catalogSubtitle;

  /// No description provided for @newService.
  ///
  /// In en, this message translates to:
  /// **'New service'**
  String get newService;

  /// No description provided for @noServices.
  ///
  /// In en, this message translates to:
  /// **'No services yet. Add your services and their prices.'**
  String get noServices;

  /// No description provided for @serviceName.
  ///
  /// In en, this message translates to:
  /// **'Service name'**
  String get serviceName;

  /// No description provided for @categoryField.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get categoryField;

  /// No description provided for @noCategory.
  ///
  /// In en, this message translates to:
  /// **'Uncategorised'**
  String get noCategory;

  /// No description provided for @durationField.
  ///
  /// In en, this message translates to:
  /// **'Duration (minutes)'**
  String get durationField;

  /// No description provided for @durationRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a time above zero'**
  String get durationRequired;

  /// No description provided for @packageDuration.
  ///
  /// In en, this message translates to:
  /// **'Time: {count} min (the total of its services)'**
  String packageDuration(int count);

  /// No description provided for @descriptionField.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get descriptionField;

  /// No description provided for @serviceImage.
  ///
  /// In en, this message translates to:
  /// **'Customer page image'**
  String get serviceImage;

  /// No description provided for @chooseServiceImage.
  ///
  /// In en, this message translates to:
  /// **'Choose image'**
  String get chooseServiceImage;

  /// No description provided for @removeServiceImage.
  ///
  /// In en, this message translates to:
  /// **'Remove image'**
  String get removeServiceImage;

  /// No description provided for @isAddon.
  ///
  /// In en, this message translates to:
  /// **'Add-on (sold with a main service)'**
  String get isAddon;

  /// No description provided for @serviceActive.
  ///
  /// In en, this message translates to:
  /// **'Available for sale'**
  String get serviceActive;

  /// No description provided for @pricesSection.
  ///
  /// In en, this message translates to:
  /// **'Prices'**
  String get pricesSection;

  /// No description provided for @pricesIncludeVatHint.
  ///
  /// In en, this message translates to:
  /// **'Prices charged to the customer, VAT included'**
  String get pricesIncludeVatHint;

  /// No description provided for @pricesExcludeVatHint.
  ///
  /// In en, this message translates to:
  /// **'Prices before VAT'**
  String get pricesExcludeVatHint;

  /// No description provided for @samePriceAllSizes.
  ///
  /// In en, this message translates to:
  /// **'Same price for every vehicle size'**
  String get samePriceAllSizes;

  /// No description provided for @priceAllSizes.
  ///
  /// In en, this message translates to:
  /// **'Price (every size)'**
  String get priceAllSizes;

  /// No description provided for @branchPricesFor.
  ///
  /// In en, this message translates to:
  /// **'Prices at {branch}'**
  String branchPricesFor(String branch);

  /// No description provided for @branchPricesHint.
  ///
  /// In en, this message translates to:
  /// **'Leave empty to use the general price'**
  String get branchPricesHint;

  /// No description provided for @amountInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter an amount like {example}'**
  String amountInvalid(String example);

  /// No description provided for @addonsSection.
  ///
  /// In en, this message translates to:
  /// **'Add-ons'**
  String get addonsSection;

  /// No description provided for @fromPrice.
  ///
  /// In en, this message translates to:
  /// **'from {price}'**
  String fromPrice(String price);

  /// No description provided for @unpriced.
  ///
  /// In en, this message translates to:
  /// **'No price'**
  String get unpriced;

  /// No description provided for @minutesShort.
  ///
  /// In en, this message translates to:
  /// **'{count} min'**
  String minutesShort(int count);

  /// No description provided for @inactiveLabel.
  ///
  /// In en, this message translates to:
  /// **'Inactive'**
  String get inactiveLabel;

  /// No description provided for @sizesTitle.
  ///
  /// In en, this message translates to:
  /// **'Vehicle sizes'**
  String get sizesTitle;

  /// No description provided for @categoriesTitle.
  ///
  /// In en, this message translates to:
  /// **'Service categories'**
  String get categoriesTitle;

  /// No description provided for @addSize.
  ///
  /// In en, this message translates to:
  /// **'Add size'**
  String get addSize;

  /// No description provided for @addCategory.
  ///
  /// In en, this message translates to:
  /// **'Add category'**
  String get addCategory;

  /// No description provided for @nameField.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get nameField;

  /// No description provided for @servicesCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No services} =1{1 service} other{{count} services}}'**
  String servicesCount(int count);

  /// No description provided for @deleteEntryConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete “{name}”?'**
  String deleteEntryConfirm(String name);

  /// No description provided for @daySat.
  ///
  /// In en, this message translates to:
  /// **'Saturday'**
  String get daySat;

  /// No description provided for @daySun.
  ///
  /// In en, this message translates to:
  /// **'Sunday'**
  String get daySun;

  /// No description provided for @dayMon.
  ///
  /// In en, this message translates to:
  /// **'Monday'**
  String get dayMon;

  /// No description provided for @dayTue.
  ///
  /// In en, this message translates to:
  /// **'Tuesday'**
  String get dayTue;

  /// No description provided for @dayWed.
  ///
  /// In en, this message translates to:
  /// **'Wednesday'**
  String get dayWed;

  /// No description provided for @dayThu.
  ///
  /// In en, this message translates to:
  /// **'Thursday'**
  String get dayThu;

  /// No description provided for @dayFri.
  ///
  /// In en, this message translates to:
  /// **'Friday'**
  String get dayFri;

  /// No description provided for @queueTitle.
  ///
  /// In en, this message translates to:
  /// **'Queue'**
  String get queueTitle;

  /// No description provided for @queueSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Check cars in and follow them through the wash'**
  String get queueSubtitle;

  /// No description provided for @queueTotalInside.
  ///
  /// In en, this message translates to:
  /// **'Total cars'**
  String get queueTotalInside;

  /// No description provided for @queueDelayed.
  ///
  /// In en, this message translates to:
  /// **'Delayed'**
  String get queueDelayed;

  /// No description provided for @arrivedAt.
  ///
  /// In en, this message translates to:
  /// **'Arrived'**
  String get arrivedAt;

  /// No description provided for @queueTabWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting'**
  String get queueTabWaiting;

  /// No description provided for @queueTabWashing.
  ///
  /// In en, this message translates to:
  /// **'Washing'**
  String get queueTabWashing;

  /// No description provided for @queueTodayTitle.
  ///
  /// In en, this message translates to:
  /// **'Today\'s cars'**
  String get queueTodayTitle;

  /// No description provided for @queueEmpty.
  ///
  /// In en, this message translates to:
  /// **'No cars here.'**
  String get queueEmpty;

  /// No description provided for @noBranchAssigned.
  ///
  /// In en, this message translates to:
  /// **'You are not assigned to a branch yet.'**
  String get noBranchAssigned;

  /// No description provided for @statusWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting'**
  String get statusWaiting;

  /// No description provided for @statusInProgress.
  ///
  /// In en, this message translates to:
  /// **'Washing'**
  String get statusInProgress;

  /// No description provided for @statusReady.
  ///
  /// In en, this message translates to:
  /// **'Ready'**
  String get statusReady;

  /// No description provided for @statusDelivered.
  ///
  /// In en, this message translates to:
  /// **'Delivered'**
  String get statusDelivered;

  /// No description provided for @statusCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get statusCancelled;

  /// No description provided for @actionStart.
  ///
  /// In en, this message translates to:
  /// **'Start washing'**
  String get actionStart;

  /// No description provided for @actionReady.
  ///
  /// In en, this message translates to:
  /// **'Mark ready'**
  String get actionReady;

  /// No description provided for @actionDeliver.
  ///
  /// In en, this message translates to:
  /// **'Hand over'**
  String get actionDeliver;

  /// No description provided for @actionBackToWaiting.
  ///
  /// In en, this message translates to:
  /// **'Back to waiting'**
  String get actionBackToWaiting;

  /// No description provided for @actionBackToWashing.
  ///
  /// In en, this message translates to:
  /// **'Wash again'**
  String get actionBackToWashing;

  /// No description provided for @cancelOrder.
  ///
  /// In en, this message translates to:
  /// **'Cancel order'**
  String get cancelOrder;

  /// No description provided for @cancelReasonField.
  ///
  /// In en, this message translates to:
  /// **'Reason for cancelling'**
  String get cancelReasonField;

  /// No description provided for @keepOrder.
  ///
  /// In en, this message translates to:
  /// **'Keep'**
  String get keepOrder;

  /// No description provided for @elapsedMinutes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{just now} other{{count} min}}'**
  String elapsedMinutes(int count);

  /// No description provided for @walkIn.
  ///
  /// In en, this message translates to:
  /// **'Walk-in'**
  String get walkIn;

  /// No description provided for @checkInTitle.
  ///
  /// In en, this message translates to:
  /// **'Check in a car'**
  String get checkInTitle;

  /// No description provided for @checkIn.
  ///
  /// In en, this message translates to:
  /// **'Check in'**
  String get checkIn;

  /// No description provided for @checkedIn.
  ///
  /// In en, this message translates to:
  /// **'{reference} checked in'**
  String checkedIn(String reference);

  /// No description provided for @matchingCars.
  ///
  /// In en, this message translates to:
  /// **'Registered cars'**
  String get matchingCars;

  /// No description provided for @shiftTitle.
  ///
  /// In en, this message translates to:
  /// **'Cashier'**
  String get shiftTitle;

  /// No description provided for @shiftSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Open the cashier, count and match the cash at close'**
  String get shiftSubtitle;

  /// No description provided for @noOpenShift.
  ///
  /// In en, this message translates to:
  /// **'The cashier is not open. Count the cash in the drawer to open it.'**
  String get noOpenShift;

  /// No description provided for @openingFloatField.
  ///
  /// In en, this message translates to:
  /// **'Cash in the drawer at opening'**
  String get openingFloatField;

  /// No description provided for @openingFloatHint.
  ///
  /// In en, this message translates to:
  /// **'Leave empty if the drawer is empty.'**
  String get openingFloatHint;

  /// No description provided for @openShift.
  ///
  /// In en, this message translates to:
  /// **'Open cashier'**
  String get openShift;

  /// No description provided for @shiftOpenSince.
  ///
  /// In en, this message translates to:
  /// **'Open since {time}'**
  String shiftOpenSince(String time);

  /// No description provided for @shiftInvoices.
  ///
  /// In en, this message translates to:
  /// **'Invoices'**
  String get shiftInvoices;

  /// No description provided for @shiftCashTaken.
  ///
  /// In en, this message translates to:
  /// **'Cash taken'**
  String get shiftCashTaken;

  /// No description provided for @shiftDiscounts.
  ///
  /// In en, this message translates to:
  /// **'Discounts given'**
  String get shiftDiscounts;

  /// No description provided for @expectedCash.
  ///
  /// In en, this message translates to:
  /// **'Expected in the drawer'**
  String get expectedCash;

  /// No description provided for @closeShift.
  ///
  /// In en, this message translates to:
  /// **'Close cashier'**
  String get closeShift;

  /// No description provided for @countedCashField.
  ///
  /// In en, this message translates to:
  /// **'Cash counted in the drawer'**
  String get countedCashField;

  /// No description provided for @drawerMatches.
  ///
  /// In en, this message translates to:
  /// **'The drawer matches'**
  String get drawerMatches;

  /// No description provided for @drawerShort.
  ///
  /// In en, this message translates to:
  /// **'Short by {amount}'**
  String drawerShort(String amount);

  /// No description provided for @drawerOver.
  ///
  /// In en, this message translates to:
  /// **'Over by {amount}'**
  String drawerOver(String amount);

  /// No description provided for @varianceNoteField.
  ///
  /// In en, this message translates to:
  /// **'Why does it not match?'**
  String get varianceNoteField;

  /// No description provided for @varianceLabel.
  ///
  /// In en, this message translates to:
  /// **'Difference'**
  String get varianceLabel;

  /// No description provided for @shiftClosed.
  ///
  /// In en, this message translates to:
  /// **'Cashier closed'**
  String get shiftClosed;

  /// No description provided for @openShiftFirst.
  ///
  /// In en, this message translates to:
  /// **'Open the cashier to take payment.'**
  String get openShiftFirst;

  /// No description provided for @checkoutTitle.
  ///
  /// In en, this message translates to:
  /// **'Payment'**
  String get checkoutTitle;

  /// No description provided for @collectPayment.
  ///
  /// In en, this message translates to:
  /// **'Collect payment'**
  String get collectPayment;

  /// No description provided for @payOnly.
  ///
  /// In en, this message translates to:
  /// **'Pay only'**
  String get payOnly;

  /// No description provided for @payAndDeliver.
  ///
  /// In en, this message translates to:
  /// **'Pay and hand over'**
  String get payAndDeliver;

  /// No description provided for @subtotalLabel.
  ///
  /// In en, this message translates to:
  /// **'Services'**
  String get subtotalLabel;

  /// No description provided for @discountLabel.
  ///
  /// In en, this message translates to:
  /// **'Discount'**
  String get discountLabel;

  /// No description provided for @vatIncludedLabel.
  ///
  /// In en, this message translates to:
  /// **'Includes VAT {rate}%'**
  String vatIncludedLabel(String rate);

  /// No description provided for @vatAddedLabel.
  ///
  /// In en, this message translates to:
  /// **'VAT {rate}%'**
  String vatAddedLabel(String rate);

  /// No description provided for @discountLimitHint.
  ///
  /// In en, this message translates to:
  /// **'Your limit: {limit}%'**
  String discountLimitHint(String limit);

  /// No description provided for @discountOverLimit.
  ///
  /// In en, this message translates to:
  /// **'Above your limit of {limit}%'**
  String discountOverLimit(String limit);

  /// No description provided for @discountReasonField.
  ///
  /// In en, this message translates to:
  /// **'Reason for the discount'**
  String get discountReasonField;

  /// No description provided for @cashReceivedField.
  ///
  /// In en, this message translates to:
  /// **'Cash received'**
  String get cashReceivedField;

  /// No description provided for @cashTooLittle.
  ///
  /// In en, this message translates to:
  /// **'Less than the total'**
  String get cashTooLittle;

  /// No description provided for @changeDue.
  ///
  /// In en, this message translates to:
  /// **'Change: {amount}'**
  String changeDue(String amount);

  /// No description provided for @paidTitle.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get paidTitle;

  /// No description provided for @paidBadge.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get paidBadge;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @darkMode.
  ///
  /// In en, this message translates to:
  /// **'Night mode'**
  String get darkMode;

  /// No description provided for @inventoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Inventory'**
  String get inventoryTitle;

  /// No description provided for @inventorySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Materials, stock, purchases and counts'**
  String get inventorySubtitle;

  /// No description provided for @stockTab.
  ///
  /// In en, this message translates to:
  /// **'Stock'**
  String get stockTab;

  /// No description provided for @purchasesTab.
  ///
  /// In en, this message translates to:
  /// **'Purchases'**
  String get purchasesTab;

  /// No description provided for @newPurchase.
  ///
  /// In en, this message translates to:
  /// **'New purchase'**
  String get newPurchase;

  /// No description provided for @addMaterial.
  ///
  /// In en, this message translates to:
  /// **'Add material'**
  String get addMaterial;

  /// No description provided for @noMaterials.
  ///
  /// In en, this message translates to:
  /// **'No materials yet. Add the materials you use, such as shampoo or towels.'**
  String get noMaterials;

  /// No description provided for @lowStock.
  ///
  /// In en, this message translates to:
  /// **'Low: minimum {min} {unit}'**
  String lowStock(String min, String unit);

  /// No description provided for @minStockLabel.
  ///
  /// In en, this message translates to:
  /// **'Minimum {min} {unit}'**
  String minStockLabel(String min, String unit);

  /// No description provided for @unitCostLabel.
  ///
  /// In en, this message translates to:
  /// **'Last cost {cost} per {unit}'**
  String unitCostLabel(String cost, String unit);

  /// No description provided for @stockCount.
  ///
  /// In en, this message translates to:
  /// **'Stock count'**
  String get stockCount;

  /// No description provided for @countedQuantity.
  ///
  /// In en, this message translates to:
  /// **'Quantity counted'**
  String get countedQuantity;

  /// No description provided for @stockHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get stockHistory;

  /// No description provided for @noMovements.
  ///
  /// In en, this message translates to:
  /// **'No movements yet.'**
  String get noMovements;

  /// No description provided for @movementPurchase.
  ///
  /// In en, this message translates to:
  /// **'Purchase'**
  String get movementPurchase;

  /// No description provided for @movementConsumption.
  ///
  /// In en, this message translates to:
  /// **'Used by a wash'**
  String get movementConsumption;

  /// No description provided for @movementCount.
  ///
  /// In en, this message translates to:
  /// **'Stock count'**
  String get movementCount;

  /// No description provided for @quantityInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a quantity, e.g. 2.5'**
  String get quantityInvalid;

  /// No description provided for @unitField.
  ///
  /// In en, this message translates to:
  /// **'Unit'**
  String get unitField;

  /// No description provided for @unitHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. L, kg, pc'**
  String get unitHint;

  /// No description provided for @minStockField.
  ///
  /// In en, this message translates to:
  /// **'Minimum stock'**
  String get minStockField;

  /// No description provided for @minStockHint.
  ///
  /// In en, this message translates to:
  /// **'You are warned when stock falls to this level.'**
  String get minStockHint;

  /// No description provided for @noPurchases.
  ///
  /// In en, this message translates to:
  /// **'No purchases yet.'**
  String get noPurchases;

  /// No description provided for @materialsSection.
  ///
  /// In en, this message translates to:
  /// **'Materials'**
  String get materialsSection;

  /// No description provided for @addMaterialLine.
  ///
  /// In en, this message translates to:
  /// **'Add material'**
  String get addMaterialLine;

  /// No description provided for @quantityField.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get quantityField;

  /// No description provided for @unitPriceField.
  ///
  /// In en, this message translates to:
  /// **'Price per unit'**
  String get unitPriceField;

  /// No description provided for @addAtLeastOneMaterial.
  ///
  /// In en, this message translates to:
  /// **'Add at least one material.'**
  String get addAtLeastOneMaterial;

  /// No description provided for @purchaseCategoryHint.
  ///
  /// In en, this message translates to:
  /// **'Buying this material is recorded as an expense in this category.'**
  String get purchaseCategoryHint;

  /// No description provided for @serviceMaterials.
  ///
  /// In en, this message translates to:
  /// **'Materials used'**
  String get serviceMaterials;

  /// No description provided for @serviceMaterialsHint.
  ///
  /// In en, this message translates to:
  /// **'What one sale of this service uses. It is taken from the branch\'s stock when the wash starts.'**
  String get serviceMaterialsHint;

  /// No description provided for @expensesTitle.
  ///
  /// In en, this message translates to:
  /// **'Expenses'**
  String get expensesTitle;

  /// No description provided for @expensesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Spending, suppliers and recurring bills'**
  String get expensesSubtitle;

  /// No description provided for @owedTab.
  ///
  /// In en, this message translates to:
  /// **'Owed'**
  String get owedTab;

  /// No description provided for @suppliersTab.
  ///
  /// In en, this message translates to:
  /// **'Suppliers'**
  String get suppliersTab;

  /// No description provided for @recurringTab.
  ///
  /// In en, this message translates to:
  /// **'Recurring'**
  String get recurringTab;

  /// No description provided for @newExpense.
  ///
  /// In en, this message translates to:
  /// **'New expense'**
  String get newExpense;

  /// No description provided for @expenseCategories.
  ///
  /// In en, this message translates to:
  /// **'Expense categories'**
  String get expenseCategories;

  /// No description provided for @expenseCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get expenseCategory;

  /// No description provided for @amountField.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get amountField;

  /// No description provided for @paymentMethodField.
  ///
  /// In en, this message translates to:
  /// **'Paid by'**
  String get paymentMethodField;

  /// No description provided for @payFromDrawer.
  ///
  /// In en, this message translates to:
  /// **'From the drawer'**
  String get payFromDrawer;

  /// No description provided for @payCash.
  ///
  /// In en, this message translates to:
  /// **'Cash'**
  String get payCash;

  /// No description provided for @payBankTransfer.
  ///
  /// In en, this message translates to:
  /// **'Bank transfer'**
  String get payBankTransfer;

  /// No description provided for @payCard.
  ///
  /// In en, this message translates to:
  /// **'Card'**
  String get payCard;

  /// No description provided for @notPaidYet.
  ///
  /// In en, this message translates to:
  /// **'Not paid yet'**
  String get notPaidYet;

  /// No description provided for @payFromDrawerHint.
  ///
  /// In en, this message translates to:
  /// **'Taken from the cashier drawer today; the count at close expects it.'**
  String get payFromDrawerHint;

  /// No description provided for @supplierField.
  ///
  /// In en, this message translates to:
  /// **'Supplier'**
  String get supplierField;

  /// No description provided for @noSupplier.
  ///
  /// In en, this message translates to:
  /// **'No supplier'**
  String get noSupplier;

  /// No description provided for @owedToSupplierHint.
  ///
  /// In en, this message translates to:
  /// **'Recorded as owed to this supplier until paid.'**
  String get owedToSupplierHint;

  /// No description provided for @expenseDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get expenseDate;

  /// No description provided for @payExpense.
  ///
  /// In en, this message translates to:
  /// **'Pay with'**
  String get payExpense;

  /// No description provided for @thisMonth.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get thisMonth;

  /// No description provided for @lastMonth.
  ///
  /// In en, this message translates to:
  /// **'Last month'**
  String get lastMonth;

  /// No description provided for @totalOwed.
  ///
  /// In en, this message translates to:
  /// **'Total owed'**
  String get totalOwed;

  /// No description provided for @totalSpent.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get totalSpent;

  /// No description provided for @nothingOwed.
  ///
  /// In en, this message translates to:
  /// **'Nothing is owed.'**
  String get nothingOwed;

  /// No description provided for @noExpenses.
  ///
  /// In en, this message translates to:
  /// **'No expenses in this period.'**
  String get noExpenses;

  /// No description provided for @recurringBadge.
  ///
  /// In en, this message translates to:
  /// **'Recurring'**
  String get recurringBadge;

  /// No description provided for @addSupplier.
  ///
  /// In en, this message translates to:
  /// **'Add supplier'**
  String get addSupplier;

  /// No description provided for @noSuppliers.
  ///
  /// In en, this message translates to:
  /// **'No suppliers yet.'**
  String get noSuppliers;

  /// No description provided for @owedAmount.
  ///
  /// In en, this message translates to:
  /// **'Owed {amount}'**
  String owedAmount(String amount);

  /// No description provided for @addRecurring.
  ///
  /// In en, this message translates to:
  /// **'Add recurring expense'**
  String get addRecurring;

  /// No description provided for @recurringHint.
  ///
  /// In en, this message translates to:
  /// **'On its due date a recurring expense is recorded as owed, until it is paid.'**
  String get recurringHint;

  /// No description provided for @noRecurring.
  ///
  /// In en, this message translates to:
  /// **'No recurring expenses.'**
  String get noRecurring;

  /// No description provided for @nextDue.
  ///
  /// In en, this message translates to:
  /// **'Next: {date}'**
  String nextDue(String date);

  /// No description provided for @nextDueField.
  ///
  /// In en, this message translates to:
  /// **'Next due date'**
  String get nextDueField;

  /// No description provided for @recurringDescriptionHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Shop rent'**
  String get recurringDescriptionHint;

  /// No description provided for @frequencyWeekly.
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get frequencyWeekly;

  /// No description provided for @frequencyMonthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get frequencyMonthly;

  /// No description provided for @frequencyYearly.
  ///
  /// In en, this message translates to:
  /// **'Yearly'**
  String get frequencyYearly;

  /// No description provided for @cashPaidOut.
  ///
  /// In en, this message translates to:
  /// **'Expenses paid from the drawer'**
  String get cashPaidOut;

  /// No description provided for @expensesTotal.
  ///
  /// In en, this message translates to:
  /// **'Expenses'**
  String get expensesTotal;

  /// No description provided for @netTotal.
  ///
  /// In en, this message translates to:
  /// **'Net'**
  String get netTotal;

  /// No description provided for @dailySalesTitle.
  ///
  /// In en, this message translates to:
  /// **'Daily sales'**
  String get dailySalesTitle;

  /// No description provided for @dailySalesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sales, cars and staff for any day'**
  String get dailySalesSubtitle;

  /// No description provided for @previousDay.
  ///
  /// In en, this message translates to:
  /// **'Previous day'**
  String get previousDay;

  /// No description provided for @nextDay.
  ///
  /// In en, this message translates to:
  /// **'Next day'**
  String get nextDay;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @menuTooltip.
  ///
  /// In en, this message translates to:
  /// **'Menu'**
  String get menuTooltip;

  /// No description provided for @tomorrow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get tomorrow;

  /// No description provided for @dayView.
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get dayView;

  /// No description provided for @weekView.
  ///
  /// In en, this message translates to:
  /// **'Week'**
  String get weekView;

  /// No description provided for @weekRange.
  ///
  /// In en, this message translates to:
  /// **'Week from {date}'**
  String weekRange(String date);

  /// No description provided for @remindTomorrowTooltip.
  ///
  /// In en, this message translates to:
  /// **'Remind tomorrow\'s bookings'**
  String get remindTomorrowTooltip;

  /// No description provided for @remindTomorrowTitle.
  ///
  /// In en, this message translates to:
  /// **'Remind {count} of tomorrow\'s bookings'**
  String remindTomorrowTitle(int count);

  /// No description provided for @remindTomorrowConfirm.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp will open for each customer with the reminder message, one after another.'**
  String get remindTomorrowConfirm;

  /// No description provided for @noBookingsToRemind.
  ///
  /// In en, this message translates to:
  /// **'No open bookings with a phone tomorrow'**
  String get noBookingsToRemind;

  /// No description provided for @send.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get send;

  /// No description provided for @noSalesThatDay.
  ///
  /// In en, this message translates to:
  /// **'No sales or cars on this day.'**
  String get noSalesThatDay;

  /// No description provided for @salesTotal.
  ///
  /// In en, this message translates to:
  /// **'Sales'**
  String get salesTotal;

  /// No description provided for @averageTicket.
  ///
  /// In en, this message translates to:
  /// **'Average invoice'**
  String get averageTicket;

  /// No description provided for @vatTotal.
  ///
  /// In en, this message translates to:
  /// **'VAT'**
  String get vatTotal;

  /// No description provided for @carsCheckedIn.
  ///
  /// In en, this message translates to:
  /// **'Cars checked in'**
  String get carsCheckedIn;

  /// No description provided for @carsInQueue.
  ///
  /// In en, this message translates to:
  /// **'Still in the queue'**
  String get carsInQueue;

  /// No description provided for @byCashier.
  ///
  /// In en, this message translates to:
  /// **'Cashiers'**
  String get byCashier;

  /// No description provided for @byHour.
  ///
  /// In en, this message translates to:
  /// **'Sales by hour'**
  String get byHour;

  /// No description provided for @invoicesCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 invoice} other{{count} invoices}}'**
  String invoicesCount(int count);

  /// No description provided for @carsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 car} other{{count} cars}}'**
  String carsCount(int count);

  /// No description provided for @chooseWasher.
  ///
  /// In en, this message translates to:
  /// **'Choose the washer who will wash the car.'**
  String get chooseWasher;

  /// No description provided for @noWashersInBranch.
  ///
  /// In en, this message translates to:
  /// **'No staff work at this branch yet; add them under Staff.'**
  String get noWashersInBranch;

  /// No description provided for @isPackage.
  ///
  /// In en, this message translates to:
  /// **'Package'**
  String get isPackage;

  /// No description provided for @isPackageHint.
  ///
  /// In en, this message translates to:
  /// **'Bundles existing services at a discount'**
  String get isPackageHint;

  /// No description provided for @packagesSection.
  ///
  /// In en, this message translates to:
  /// **'Packages'**
  String get packagesSection;

  /// No description provided for @packageServicesSection.
  ///
  /// In en, this message translates to:
  /// **'Services in the package'**
  String get packageServicesSection;

  /// No description provided for @packageNeedsTwoServices.
  ///
  /// In en, this message translates to:
  /// **'Choose at least two services'**
  String get packageNeedsTwoServices;

  /// No description provided for @packageDiscountSection.
  ///
  /// In en, this message translates to:
  /// **'Package discount'**
  String get packageDiscountSection;

  /// No description provided for @discountPercent.
  ///
  /// In en, this message translates to:
  /// **'Percentage'**
  String get discountPercent;

  /// No description provided for @packageDiscountField.
  ///
  /// In en, this message translates to:
  /// **'Discount'**
  String get packageDiscountField;

  /// No description provided for @packagePricesSection.
  ///
  /// In en, this message translates to:
  /// **'Price per size'**
  String get packagePricesSection;

  /// No description provided for @discountOff.
  ///
  /// In en, this message translates to:
  /// **'{discount} off'**
  String discountOff(String discount);

  /// No description provided for @packageSaves.
  ///
  /// In en, this message translates to:
  /// **'Saves {amount}'**
  String packageSaves(String amount);

  /// No description provided for @staffPinField.
  ///
  /// In en, this message translates to:
  /// **'PIN (4–6 digits)'**
  String get staffPinField;

  /// No description provided for @staffPinHint.
  ///
  /// In en, this message translates to:
  /// **'Lets them switch in on a shared device from “Switch user”'**
  String get staffPinHint;

  /// No description provided for @staffPinKeepHint.
  ///
  /// In en, this message translates to:
  /// **'Has a PIN; leave empty to keep it'**
  String get staffPinKeepHint;

  /// No description provided for @maxDiscountField.
  ///
  /// In en, this message translates to:
  /// **'Largest discount'**
  String get maxDiscountField;

  /// No description provided for @maxDiscountHint.
  ///
  /// In en, this message translates to:
  /// **'Up to {limit}% (your own limit)'**
  String maxDiscountHint(String limit);

  /// No description provided for @percentInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a percentage from 0 to 100'**
  String get percentInvalid;

  /// No description provided for @registerWalkInHint.
  ///
  /// In en, this message translates to:
  /// **'Optional: the customer and car are saved with it'**
  String get registerWalkInHint;

  /// No description provided for @servicesSection.
  ///
  /// In en, this message translates to:
  /// **'Services'**
  String get servicesSection;

  /// No description provided for @chooseSizeForPrices.
  ///
  /// In en, this message translates to:
  /// **'Services, packages and add-ons show with their prices for that size.'**
  String get chooseSizeForPrices;

  /// No description provided for @chooseMainService.
  ///
  /// In en, this message translates to:
  /// **'Choose at least one main service.'**
  String get chooseMainService;

  /// No description provided for @bayField.
  ///
  /// In en, this message translates to:
  /// **'Bay'**
  String get bayField;

  /// No description provided for @noBayYet.
  ///
  /// In en, this message translates to:
  /// **'Not yet'**
  String get noBayYet;

  /// No description provided for @washersSection.
  ///
  /// In en, this message translates to:
  /// **'Washers'**
  String get washersSection;

  /// No description provided for @orderTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get orderTotal;

  /// No description provided for @aboutMinutes.
  ///
  /// In en, this message translates to:
  /// **'about {count} min'**
  String aboutMinutes(int count);

  /// No description provided for @checkedInBy.
  ///
  /// In en, this message translates to:
  /// **'Checked in by {name}'**
  String checkedInBy(String name);

  /// No description provided for @historyTitle.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get historyTitle;

  /// No description provided for @assignmentTitle.
  ///
  /// In en, this message translates to:
  /// **'Bay, washers and notes'**
  String get assignmentTitle;

  /// No description provided for @cancelledBecause.
  ///
  /// In en, this message translates to:
  /// **'Cancelled: {reason}'**
  String cancelledBecause(String reason);

  /// No description provided for @staffAffairsTitle.
  ///
  /// In en, this message translates to:
  /// **'Staff affairs'**
  String get staffAffairsTitle;

  /// No description provided for @staffAffairsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Pay, commission and payroll'**
  String get staffAffairsSubtitle;

  /// No description provided for @employeesTab.
  ///
  /// In en, this message translates to:
  /// **'Pay and commission'**
  String get employeesTab;

  /// No description provided for @payrollTab.
  ///
  /// In en, this message translates to:
  /// **'Payroll'**
  String get payrollTab;

  /// No description provided for @noCommission.
  ///
  /// In en, this message translates to:
  /// **'No commission'**
  String get noCommission;

  /// No description provided for @commissionPerCar.
  ///
  /// In en, this message translates to:
  /// **'{amount} per car'**
  String commissionPerCar(String amount);

  /// No description provided for @commissionPercent.
  ///
  /// In en, this message translates to:
  /// **'{percent}% of each car'**
  String commissionPercent(String percent);

  /// No description provided for @salaryLabel.
  ///
  /// In en, this message translates to:
  /// **'Salary {amount}'**
  String salaryLabel(String amount);

  /// No description provided for @salaryTypeMonthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get salaryTypeMonthly;

  /// No description provided for @salaryTypeDaily.
  ///
  /// In en, this message translates to:
  /// **'Daily'**
  String get salaryTypeDaily;

  /// No description provided for @paySection.
  ///
  /// In en, this message translates to:
  /// **'Pay'**
  String get paySection;

  /// No description provided for @dailyPayHint.
  ///
  /// In en, this message translates to:
  /// **'Their day wages are recorded in Staff Affairs each day when paid'**
  String get dailyPayHint;

  /// No description provided for @dailyRateField.
  ///
  /// In en, this message translates to:
  /// **'Usual day rate'**
  String get dailyRateField;

  /// No description provided for @dailyWagesThisMonth.
  ///
  /// In en, this message translates to:
  /// **'Daily wages this month: {amount}'**
  String dailyWagesThisMonth(String amount);

  /// No description provided for @dailyWageRecordTitle.
  ///
  /// In en, this message translates to:
  /// **'Pay a day\'s wage'**
  String get dailyWageRecordTitle;

  /// No description provided for @dailyWageAmountField.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get dailyWageAmountField;

  /// No description provided for @recordDailyWage.
  ///
  /// In en, this message translates to:
  /// **'Record'**
  String get recordDailyWage;

  /// No description provided for @dailyWageRecorded.
  ///
  /// In en, this message translates to:
  /// **'Daily wage recorded'**
  String get dailyWageRecorded;

  /// No description provided for @dailyWagesSummary.
  ///
  /// In en, this message translates to:
  /// **'Owed this month: {owed} · paid: {paid}'**
  String dailyWagesSummary(String owed, String paid);

  /// No description provided for @recordDailyWageTitle.
  ///
  /// In en, this message translates to:
  /// **'Record a daily wage'**
  String get recordDailyWageTitle;

  /// No description provided for @dailyWageOwedButton.
  ///
  /// In en, this message translates to:
  /// **'Pay with the month\'s payroll'**
  String get dailyWageOwedButton;

  /// No description provided for @dailyWagePaidButton.
  ///
  /// In en, this message translates to:
  /// **'Paid now'**
  String get dailyWagePaidButton;

  /// No description provided for @owedWagesThisMonthTitle.
  ///
  /// In en, this message translates to:
  /// **'Daily wages owed this month'**
  String get owedWagesThisMonthTitle;

  /// No description provided for @dailyWageHint.
  ///
  /// In en, this message translates to:
  /// **'Record daily wages with the wage button next to the employee\'s name.'**
  String get dailyWageHint;

  /// No description provided for @monthlySalaryField.
  ///
  /// In en, this message translates to:
  /// **'Monthly salary'**
  String get monthlySalaryField;

  /// No description provided for @commissionField.
  ///
  /// In en, this message translates to:
  /// **'Commission'**
  String get commissionField;

  /// No description provided for @noCommissionShort.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get noCommissionShort;

  /// No description provided for @perCarShort.
  ///
  /// In en, this message translates to:
  /// **'Per car'**
  String get perCarShort;

  /// No description provided for @perCarField.
  ///
  /// In en, this message translates to:
  /// **'Amount per car'**
  String get perCarField;

  /// No description provided for @percentOfCarField.
  ///
  /// In en, this message translates to:
  /// **'Share of the final invoice amount'**
  String get percentOfCarField;

  /// No description provided for @commissionSplitHint.
  ///
  /// In en, this message translates to:
  /// **'Split equally when several washers share a car'**
  String get commissionSplitHint;

  /// No description provided for @calculateThisMonth.
  ///
  /// In en, this message translates to:
  /// **'Calculate this month'**
  String get calculateThisMonth;

  /// No description provided for @calculateLastMonth.
  ///
  /// In en, this message translates to:
  /// **'Last month'**
  String get calculateLastMonth;

  /// No description provided for @noPayroll.
  ///
  /// In en, this message translates to:
  /// **'No payroll yet'**
  String get noPayroll;

  /// No description provided for @payrollPaid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get payrollPaid;

  /// No description provided for @payrollDraft.
  ///
  /// In en, this message translates to:
  /// **'Draft, recalculated until paid'**
  String get payrollDraft;

  /// No description provided for @commissionAmount.
  ///
  /// In en, this message translates to:
  /// **'Commission {amount}'**
  String commissionAmount(String amount);

  /// No description provided for @payPayroll.
  ///
  /// In en, this message translates to:
  /// **'Pay payroll'**
  String get payPayroll;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @notSet.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get notSet;

  /// No description provided for @branchField.
  ///
  /// In en, this message translates to:
  /// **'Branch'**
  String get branchField;

  /// No description provided for @serialNumberField.
  ///
  /// In en, this message translates to:
  /// **'Serial number'**
  String get serialNumberField;

  /// No description provided for @purchaseSection.
  ///
  /// In en, this message translates to:
  /// **'Purchase'**
  String get purchaseSection;

  /// No description provided for @daysUnit.
  ///
  /// In en, this message translates to:
  /// **'days'**
  String get daysUnit;

  /// No description provided for @purchaseDateField.
  ///
  /// In en, this message translates to:
  /// **'Purchase date'**
  String get purchaseDateField;

  /// No description provided for @purchaseCostField.
  ///
  /// In en, this message translates to:
  /// **'Purchase price'**
  String get purchaseCostField;

  /// No description provided for @whatWasDoneField.
  ///
  /// In en, this message translates to:
  /// **'What was done?'**
  String get whatWasDoneField;

  /// No description provided for @financialReportsTitle.
  ///
  /// In en, this message translates to:
  /// **'Financial reports'**
  String get financialReportsTitle;

  /// No description provided for @financialReportsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Profit and loss, cash flow and profitability'**
  String get financialReportsSubtitle;

  /// No description provided for @thisYear.
  ///
  /// In en, this message translates to:
  /// **'This year'**
  String get thisYear;

  /// No description provided for @customPeriod.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get customPeriod;

  /// No description provided for @profitLossTab.
  ///
  /// In en, this message translates to:
  /// **'Profit & loss'**
  String get profitLossTab;

  /// No description provided for @cashFlowTab.
  ///
  /// In en, this message translates to:
  /// **'Cash flow'**
  String get cashFlowTab;

  /// No description provided for @profitabilityTab.
  ///
  /// In en, this message translates to:
  /// **'Profitability'**
  String get profitabilityTab;

  /// No description provided for @noFiguresInPeriod.
  ///
  /// In en, this message translates to:
  /// **'No sales or expenses in this period'**
  String get noFiguresInPeriod;

  /// No description provided for @profitLabel.
  ///
  /// In en, this message translates to:
  /// **'Net profit'**
  String get profitLabel;

  /// No description provided for @lossLabel.
  ///
  /// In en, this message translates to:
  /// **'Net loss'**
  String get lossLabel;

  /// No description provided for @marginLabel.
  ///
  /// In en, this message translates to:
  /// **'Margin {percent}%'**
  String marginLabel(String percent);

  /// No description provided for @revenueSection.
  ///
  /// In en, this message translates to:
  /// **'Revenue'**
  String get revenueSection;

  /// No description provided for @grossSales.
  ///
  /// In en, this message translates to:
  /// **'Sales before discounts'**
  String get grossSales;

  /// No description provided for @netSales.
  ///
  /// In en, this message translates to:
  /// **'Net sales'**
  String get netSales;

  /// No description provided for @totalExpenses.
  ///
  /// In en, this message translates to:
  /// **'Total expenses'**
  String get totalExpenses;

  /// No description provided for @ofWhichOwed.
  ///
  /// In en, this message translates to:
  /// **'Of which still owed'**
  String get ofWhichOwed;

  /// No description provided for @profitLossNote.
  ///
  /// In en, this message translates to:
  /// **'Net sales leave out VAT. Expenses count by their date, paid or owed: materials when bought, wages when payroll is paid.'**
  String get profitLossNote;

  /// No description provided for @moneyIn.
  ///
  /// In en, this message translates to:
  /// **'Money in'**
  String get moneyIn;

  /// No description provided for @moneyOut.
  ///
  /// In en, this message translates to:
  /// **'Money out'**
  String get moneyOut;

  /// No description provided for @netCashFlow.
  ///
  /// In en, this message translates to:
  /// **'Net cash flow'**
  String get netCashFlow;

  /// No description provided for @stillOwed.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Nothing owed} =1{1 bill still owed} other{{count} bills still owed}}'**
  String stillOwed(int count);

  /// No description provided for @byDay.
  ///
  /// In en, this message translates to:
  /// **'By day'**
  String get byDay;

  /// No description provided for @cashFlowNote.
  ///
  /// In en, this message translates to:
  /// **'Money in is what customers paid; money out is expenses actually paid, on the day paid. Owed is what is unpaid today.'**
  String get cashFlowNote;

  /// No description provided for @byBranch.
  ///
  /// In en, this message translates to:
  /// **'By branch'**
  String get byBranch;

  /// No description provided for @materialsCost.
  ///
  /// In en, this message translates to:
  /// **'Materials'**
  String get materialsCost;

  /// No description provided for @serviceProfitNote.
  ///
  /// In en, this message translates to:
  /// **'Net sales after discounts and VAT, less an estimate of materials at today\'s costs.'**
  String get serviceProfitNote;

  /// No description provided for @payLabel.
  ///
  /// In en, this message translates to:
  /// **'Pay'**
  String get payLabel;

  /// No description provided for @washerProfitNote.
  ///
  /// In en, this message translates to:
  /// **'Each car\'s value is split between its washers; pay is salary and commission in the period\'s payrolls.'**
  String get washerProfitNote;

  /// No description provided for @appointmentsTitle.
  ///
  /// In en, this message translates to:
  /// **'Bookings'**
  String get appointmentsTitle;

  /// No description provided for @bookedOnline.
  ///
  /// In en, this message translates to:
  /// **'Booked on the website'**
  String get bookedOnline;

  /// No description provided for @appointmentsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Booked cars, checked in when they arrive'**
  String get appointmentsSubtitle;

  /// No description provided for @newBooking.
  ///
  /// In en, this message translates to:
  /// **'New booking'**
  String get newBooking;

  /// No description provided for @changeBooking.
  ///
  /// In en, this message translates to:
  /// **'Change booking'**
  String get changeBooking;

  /// No description provided for @checkInBooking.
  ///
  /// In en, this message translates to:
  /// **'Check in the booked car'**
  String get checkInBooking;

  /// No description provided for @book.
  ///
  /// In en, this message translates to:
  /// **'Book'**
  String get book;

  /// No description provided for @bookedAt.
  ///
  /// In en, this message translates to:
  /// **'Booked for {time}'**
  String bookedAt(String time);

  /// No description provided for @bookingPhoneHint.
  ///
  /// In en, this message translates to:
  /// **'To reach the customer; needed when the car is not registered'**
  String get bookingPhoneHint;

  /// No description provided for @bookingTimeSection.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get bookingTimeSection;

  /// No description provided for @chooseServicesForTimes.
  ///
  /// In en, this message translates to:
  /// **'Choose the services to see the free times.'**
  String get chooseServicesForTimes;

  /// No description provided for @noFreeTimes.
  ///
  /// In en, this message translates to:
  /// **'No free times on this day.'**
  String get noFreeTimes;

  /// No description provided for @appointmentBooked.
  ///
  /// In en, this message translates to:
  /// **'Booked'**
  String get appointmentBooked;

  /// No description provided for @appointmentPending.
  ///
  /// In en, this message translates to:
  /// **'Awaiting confirmation'**
  String get appointmentPending;

  /// No description provided for @appointmentCheckedIn.
  ///
  /// In en, this message translates to:
  /// **'Arrived'**
  String get appointmentCheckedIn;

  /// No description provided for @appointmentCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get appointmentCancelled;

  /// No description provided for @appointmentNoShow.
  ///
  /// In en, this message translates to:
  /// **'No-show'**
  String get appointmentNoShow;

  /// No description provided for @confirmBooking.
  ///
  /// In en, this message translates to:
  /// **'Confirm booking'**
  String get confirmBooking;

  /// No description provided for @searchBookingsHint.
  ///
  /// In en, this message translates to:
  /// **'Search by name, plate or phone'**
  String get searchBookingsHint;

  /// No description provided for @onlineFilter.
  ///
  /// In en, this message translates to:
  /// **'Website'**
  String get onlineFilter;

  /// No description provided for @counterFilter.
  ///
  /// In en, this message translates to:
  /// **'Counter'**
  String get counterFilter;

  /// No description provided for @hourLoad.
  ///
  /// In en, this message translates to:
  /// **'{used} of {capacity} booked'**
  String hourLoad(int used, int capacity);

  /// No description provided for @noBookingsThatDay.
  ///
  /// In en, this message translates to:
  /// **'No bookings on this day'**
  String get noBookingsThatDay;

  /// No description provided for @cancelBooking.
  ///
  /// In en, this message translates to:
  /// **'Cancel booking'**
  String get cancelBooking;

  /// No description provided for @markNoShow.
  ///
  /// In en, this message translates to:
  /// **'Did not come'**
  String get markNoShow;

  /// No description provided for @openOrder.
  ///
  /// In en, this message translates to:
  /// **'Open the order'**
  String get openOrder;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @chooseSizeFirst.
  ///
  /// In en, this message translates to:
  /// **'Choose the vehicle size first'**
  String get chooseSizeFirst;

  /// No description provided for @groupDaily.
  ///
  /// In en, this message translates to:
  /// **'Every day'**
  String get groupDaily;

  /// No description provided for @groupMore.
  ///
  /// In en, this message translates to:
  /// **'Management'**
  String get groupMore;

  /// No description provided for @groupFinance.
  ///
  /// In en, this message translates to:
  /// **'Finance'**
  String get groupFinance;

  /// No description provided for @groupResources.
  ///
  /// In en, this message translates to:
  /// **'Stock'**
  String get groupResources;

  /// No description provided for @groupPeople.
  ///
  /// In en, this message translates to:
  /// **'Human resources'**
  String get groupPeople;

  /// No description provided for @groupSetup.
  ///
  /// In en, this message translates to:
  /// **'Setup'**
  String get groupSetup;

  /// No description provided for @manageCategories.
  ///
  /// In en, this message translates to:
  /// **'Expense categories'**
  String get manageCategories;

  /// No description provided for @manageCategoriesHint.
  ///
  /// In en, this message translates to:
  /// **'Add, rename or switch off categories'**
  String get manageCategoriesHint;

  /// No description provided for @appointmentLate.
  ///
  /// In en, this message translates to:
  /// **'Late'**
  String get appointmentLate;

  /// No description provided for @allFilter.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get allFilter;

  /// No description provided for @graceMinutesField.
  ///
  /// In en, this message translates to:
  /// **'Wait for late bookings (minutes)'**
  String get graceMinutesField;

  /// No description provided for @minutesUnit.
  ///
  /// In en, this message translates to:
  /// **'min'**
  String get minutesUnit;

  /// No description provided for @graceMinutesHint.
  ///
  /// In en, this message translates to:
  /// **'Minutes after the booked time, e.g. 30 is half an hour. If the car has not come by then, the booking becomes a no-show. Leave empty to switch this off.'**
  String get graceMinutesHint;

  /// No description provided for @graceMinutesInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter 5 to 720 minutes, or leave it empty'**
  String get graceMinutesInvalid;

  /// No description provided for @checkedInWithBooking.
  ///
  /// In en, this message translates to:
  /// **'{reference} checked in and linked to its {time} booking'**
  String checkedInWithBooking(String reference, String time);

  /// No description provided for @manageServiceCategoriesHint.
  ///
  /// In en, this message translates to:
  /// **'Add, rename or switch off service categories'**
  String get manageServiceCategoriesHint;

  /// No description provided for @manageVehicleSizesHint.
  ///
  /// In en, this message translates to:
  /// **'The sizes prices depend on, such as sedan and SUV'**
  String get manageVehicleSizesHint;

  /// No description provided for @sharedDeviceField.
  ///
  /// In en, this message translates to:
  /// **'Shared device'**
  String get sharedDeviceField;

  /// No description provided for @sharedDeviceHint.
  ///
  /// In en, this message translates to:
  /// **'Turn on for a device several staff use, to switch users on it by PIN'**
  String get sharedDeviceHint;

  /// No description provided for @sharedDeviceAllBranches.
  ///
  /// In en, this message translates to:
  /// **'Switching users is on for staff of every branch'**
  String get sharedDeviceAllBranches;

  /// No description provided for @sharedDeviceBranch.
  ///
  /// In en, this message translates to:
  /// **'Switching users is on for staff of {branch}'**
  String sharedDeviceBranch(String branch);

  /// No description provided for @sharedDeviceWhichBranch.
  ///
  /// In en, this message translates to:
  /// **'Staff of which branch use this device?'**
  String get sharedDeviceWhichBranch;

  /// No description provided for @dailyUsageTab.
  ///
  /// In en, this message translates to:
  /// **'Daily usage'**
  String get dailyUsageTab;

  /// No description provided for @issueMaterials.
  ///
  /// In en, this message translates to:
  /// **'Issue materials'**
  String get issueMaterials;

  /// No description provided for @movementIssue.
  ///
  /// In en, this message translates to:
  /// **'Issued'**
  String get movementIssue;

  /// No description provided for @issueNoteField.
  ///
  /// In en, this message translates to:
  /// **'What for (optional)'**
  String get issueNoteField;

  /// No description provided for @issueNoteHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. today\'s supply'**
  String get issueNoteHint;

  /// No description provided for @nothingInStock.
  ///
  /// In en, this message translates to:
  /// **'Nothing is in stock at this branch. Record a purchase first.'**
  String get nothingInStock;

  /// No description provided for @noUsageThatDay.
  ///
  /// In en, this message translates to:
  /// **'Nothing left the stock on this day'**
  String get noUsageThatDay;

  /// No description provided for @usedByWashes.
  ///
  /// In en, this message translates to:
  /// **'Washes: {value}'**
  String usedByWashes(String value);

  /// No description provided for @issuedByHand.
  ///
  /// In en, this message translates to:
  /// **'Issued: {value}'**
  String issuedByHand(String value);

  /// No description provided for @usageCostTotal.
  ///
  /// In en, this message translates to:
  /// **'Cost of what was used'**
  String get usageCostTotal;

  /// No description provided for @usageCostHint.
  ///
  /// In en, this message translates to:
  /// **'An estimate at today\'s costs, already an expense when bought'**
  String get usageCostHint;

  /// No description provided for @issuesByHandSection.
  ///
  /// In en, this message translates to:
  /// **'Issues'**
  String get issuesByHandSection;

  /// No description provided for @supplierLabel.
  ///
  /// In en, this message translates to:
  /// **'Supplier: {value}'**
  String supplierLabel(String value);

  /// No description provided for @stockIssueSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Issue the day\'s materials to staff'**
  String get stockIssueSubtitle;

  /// No description provided for @receivedByField.
  ///
  /// In en, this message translates to:
  /// **'Received by'**
  String get receivedByField;

  /// No description provided for @receivedByLabel.
  ///
  /// In en, this message translates to:
  /// **'Received by {name}'**
  String receivedByLabel(String name);

  /// No description provided for @availableQuantity.
  ///
  /// In en, this message translates to:
  /// **'In stock: {value}'**
  String availableQuantity(String value);

  /// No description provided for @onlyInStock.
  ///
  /// In en, this message translates to:
  /// **'Only {quantity} {unit} of {name} is in stock'**
  String onlyInStock(String name, String quantity, String unit);

  /// No description provided for @chooseReceiver.
  ///
  /// In en, this message translates to:
  /// **'Choose who receives them'**
  String get chooseReceiver;

  /// No description provided for @materialsIssued.
  ///
  /// In en, this message translates to:
  /// **'Materials issued'**
  String get materialsIssued;

  /// No description provided for @materialField.
  ///
  /// In en, this message translates to:
  /// **'Material'**
  String get materialField;

  /// No description provided for @chooseMaterialFirst.
  ///
  /// In en, this message translates to:
  /// **'Choose the material'**
  String get chooseMaterialFirst;

  /// No description provided for @addOneMaterial.
  ///
  /// In en, this message translates to:
  /// **'Add at least one material to the list'**
  String get addOneMaterial;

  /// No description provided for @issueListSection.
  ///
  /// In en, this message translates to:
  /// **'Materials to issue ({count})'**
  String issueListSection(int count);

  /// No description provided for @issueListEmpty.
  ///
  /// In en, this message translates to:
  /// **'Choose a material and its quantity, then press «Add material».'**
  String get issueListEmpty;

  /// No description provided for @movementReversal.
  ///
  /// In en, this message translates to:
  /// **'Issue cancelled'**
  String get movementReversal;

  /// No description provided for @cancelIssueTitle.
  ///
  /// In en, this message translates to:
  /// **'Cancel issue'**
  String get cancelIssueTitle;

  /// No description provided for @cancelIssueConfirm.
  ///
  /// In en, this message translates to:
  /// **'Cancel issuing {what}? The quantity goes back in stock, and the issue stays on record as cancelled.'**
  String cancelIssueConfirm(String what);

  /// No description provided for @issueCancelledBy.
  ///
  /// In en, this message translates to:
  /// **'Cancelled by {name}'**
  String issueCancelledBy(String name);

  /// No description provided for @movementCancellation.
  ///
  /// In en, this message translates to:
  /// **'Purchase cancelled'**
  String get movementCancellation;

  /// No description provided for @cancelPurchase.
  ///
  /// In en, this message translates to:
  /// **'Cancel purchase'**
  String get cancelPurchase;

  /// No description provided for @cancelPurchaseConfirm.
  ///
  /// In en, this message translates to:
  /// **'This purchase\'s quantities leave the stock and its expense is removed. The purchase stays listed as cancelled.'**
  String get cancelPurchaseConfirm;

  /// No description provided for @newSupplierButton.
  ///
  /// In en, this message translates to:
  /// **'New supplier'**
  String get newSupplierButton;

  /// No description provided for @sourcePurchase.
  ///
  /// In en, this message translates to:
  /// **'Inventory purchase'**
  String get sourcePurchase;

  /// No description provided for @sourcePayroll.
  ///
  /// In en, this message translates to:
  /// **'Payroll'**
  String get sourcePayroll;

  /// No description provided for @materialsExpenseTitle.
  ///
  /// In en, this message translates to:
  /// **'Are these materials for the stock?'**
  String get materialsExpenseTitle;

  /// No description provided for @materialsExpenseHint.
  ///
  /// In en, this message translates to:
  /// **'This category is for stock materials. Record it as a purchase so the stock goes up and the expense is recorded for you; recording it here does not raise the stock.'**
  String get materialsExpenseHint;

  /// No description provided for @openInventory.
  ///
  /// In en, this message translates to:
  /// **'Open inventory'**
  String get openInventory;

  /// No description provided for @cancelPayrollPayment.
  ///
  /// In en, this message translates to:
  /// **'Cancel payroll payment'**
  String get cancelPayrollPayment;

  /// No description provided for @cancelPayrollPaymentConfirm.
  ///
  /// In en, this message translates to:
  /// **'This month\'s expense is removed and the payroll is a draft again, to review and pay again. If the money already reached the staff, this does not get it back.'**
  String get cancelPayrollPaymentConfirm;

  /// No description provided for @newMaterialOption.
  ///
  /// In en, this message translates to:
  /// **'+ New material…'**
  String get newMaterialOption;

  /// No description provided for @addToList.
  ///
  /// In en, this message translates to:
  /// **'Add material'**
  String get addToList;

  /// No description provided for @purchaseListSection.
  ///
  /// In en, this message translates to:
  /// **'Materials bought ({count})'**
  String purchaseListSection(int count);

  /// No description provided for @purchaseListEmpty.
  ///
  /// In en, this message translates to:
  /// **'Choose a material, enter its quantity and price, then press «Add material».'**
  String get purchaseListEmpty;

  /// No description provided for @savePurchase.
  ///
  /// In en, this message translates to:
  /// **'Save purchase'**
  String get savePurchase;

  /// No description provided for @payBenefit.
  ///
  /// In en, this message translates to:
  /// **'BenefitPay'**
  String get payBenefit;

  /// No description provided for @shiftCardTaken.
  ///
  /// In en, this message translates to:
  /// **'Card payments'**
  String get shiftCardTaken;

  /// No description provided for @shiftBenefitTaken.
  ///
  /// In en, this message translates to:
  /// **'BenefitPay payments'**
  String get shiftBenefitTaken;

  /// No description provided for @cardPaymentHint.
  ///
  /// In en, this message translates to:
  /// **'Record the payment after it succeeds on the card machine.'**
  String get cardPaymentHint;

  /// No description provided for @benefitPaymentHint.
  ///
  /// In en, this message translates to:
  /// **'Record the payment after confirming the money reached the car wash account.'**
  String get benefitPaymentHint;

  /// No description provided for @openShiftBlocksSignOutTitle.
  ///
  /// In en, this message translates to:
  /// **'Close your cashier first'**
  String get openShiftBlocksSignOutTitle;

  /// No description provided for @openShiftBlocksSignOut.
  ///
  /// In en, this message translates to:
  /// **'Close your cashier at {branches} before signing out; count the drawer first.'**
  String openShiftBlocksSignOut(String branches);

  /// No description provided for @goToShift.
  ///
  /// In en, this message translates to:
  /// **'Go to the cashier'**
  String get goToShift;

  /// No description provided for @autoClosedShiftWarning.
  ///
  /// In en, this message translates to:
  /// **'Your last cashier closed automatically at closing time without a count. The owner or a manager enters the real count.'**
  String get autoClosedShiftWarning;

  /// No description provided for @noBookingActions.
  ///
  /// In en, this message translates to:
  /// **'No actions are available on this booking.'**
  String get noBookingActions;

  /// No description provided for @editProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit my profile'**
  String get editProfile;

  /// No description provided for @profileSaved.
  ///
  /// In en, this message translates to:
  /// **'Profile updated'**
  String get profileSaved;

  /// No description provided for @changePassword.
  ///
  /// In en, this message translates to:
  /// **'Change password'**
  String get changePassword;

  /// No description provided for @newPasswordField.
  ///
  /// In en, this message translates to:
  /// **'New password (8+ characters)'**
  String get newPasswordField;

  /// No description provided for @confirmPasswordField.
  ///
  /// In en, this message translates to:
  /// **'Confirm new password'**
  String get confirmPasswordField;

  /// No description provided for @passwordsDoNotMatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get passwordsDoNotMatch;

  /// No description provided for @passwordTooShort.
  ///
  /// In en, this message translates to:
  /// **'At least 8 characters'**
  String get passwordTooShort;

  /// No description provided for @passwordChanged.
  ///
  /// In en, this message translates to:
  /// **'Password changed'**
  String get passwordChanged;

  /// No description provided for @confirmAction.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirmAction;

  /// No description provided for @returnToService.
  ///
  /// In en, this message translates to:
  /// **'Return to service'**
  String get returnToService;

  /// No description provided for @thisWeek.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get thisWeek;

  /// No description provided for @totalHoursLabel.
  ///
  /// In en, this message translates to:
  /// **'Total hours'**
  String get totalHoursLabel;

  /// No description provided for @uncountedShiftsTitle.
  ///
  /// In en, this message translates to:
  /// **'Cashiers closed automatically, not counted yet'**
  String get uncountedShiftsTitle;

  /// No description provided for @enterCount.
  ///
  /// In en, this message translates to:
  /// **'Enter the count'**
  String get enterCount;

  /// No description provided for @pointsTitle.
  ///
  /// In en, this message translates to:
  /// **'Points system'**
  String get pointsTitle;

  /// No description provided for @pointsEnabledField.
  ///
  /// In en, this message translates to:
  /// **'Turn on points'**
  String get pointsEnabledField;

  /// No description provided for @pointsEnabledHint.
  ///
  /// In en, this message translates to:
  /// **'A registered customer earns points on what they pay and spends them for money off. Turning it off keeps their points.'**
  String get pointsEnabledHint;

  /// No description provided for @pointsEarnField.
  ///
  /// In en, this message translates to:
  /// **'Paid to earn one point'**
  String get pointsEarnField;

  /// No description provided for @pointsRedeemPointsField.
  ///
  /// In en, this message translates to:
  /// **'Points to spend at a time'**
  String get pointsRedeemPointsField;

  /// No description provided for @pointsRedeemValueField.
  ///
  /// In en, this message translates to:
  /// **'Money off for those points'**
  String get pointsRedeemValueField;

  /// No description provided for @pointsExpiryField.
  ///
  /// In en, this message translates to:
  /// **'Points lapse after no activity for'**
  String get pointsExpiryField;

  /// No description provided for @pointsExpiryHint.
  ///
  /// In en, this message translates to:
  /// **'Leave empty so points never lapse.'**
  String get pointsExpiryHint;

  /// No description provided for @pointsMonthsUnit.
  ///
  /// In en, this message translates to:
  /// **'months'**
  String get pointsMonthsUnit;

  /// No description provided for @pointsFieldInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter more than zero'**
  String get pointsFieldInvalid;

  /// No description provided for @pointsExpiryInvalid.
  ///
  /// In en, this message translates to:
  /// **'From 1 to 120 months'**
  String get pointsExpiryInvalid;

  /// No description provided for @pointsRuleSummary.
  ///
  /// In en, this message translates to:
  /// **'Every {earn} earns a point; {points} points give {value} off.'**
  String pointsRuleSummary(String earn, int points, String value);

  /// No description provided for @customerPointsTitle.
  ///
  /// In en, this message translates to:
  /// **'Customer points'**
  String get customerPointsTitle;

  /// No description provided for @pointsBalance.
  ///
  /// In en, this message translates to:
  /// **'Balance: {count} points'**
  String pointsBalance(int count);

  /// No description provided for @pointsWillEarn.
  ///
  /// In en, this message translates to:
  /// **'This invoice earns {count} points'**
  String pointsWillEarn(int count);

  /// No description provided for @pointsNeedMore.
  ///
  /// In en, this message translates to:
  /// **'Needs {points} points to spend'**
  String pointsNeedMore(int points);

  /// No description provided for @pointsRedeemLine.
  ///
  /// In en, this message translates to:
  /// **'Spend {points} points = {value} off'**
  String pointsRedeemLine(int points, String value);

  /// No description provided for @pointsRedeemLess.
  ///
  /// In en, this message translates to:
  /// **'Spend fewer points'**
  String get pointsRedeemLess;

  /// No description provided for @pointsRedeemMore.
  ///
  /// In en, this message translates to:
  /// **'Spend more points'**
  String get pointsRedeemMore;

  /// No description provided for @pointsEarnedNow.
  ///
  /// In en, this message translates to:
  /// **'Earned {earned} points; balance {balance}'**
  String pointsEarnedNow(int earned, int balance);

  /// No description provided for @pointsMovementEarned.
  ///
  /// In en, this message translates to:
  /// **'Points earned'**
  String get pointsMovementEarned;

  /// No description provided for @pointsMovementRedeemed.
  ///
  /// In en, this message translates to:
  /// **'Points spent'**
  String get pointsMovementRedeemed;

  /// No description provided for @pointsMovementExpired.
  ///
  /// In en, this message translates to:
  /// **'Points lapsed'**
  String get pointsMovementExpired;

  /// No description provided for @noPointsYet.
  ///
  /// In en, this message translates to:
  /// **'No points movements yet'**
  String get noPointsYet;

  /// No description provided for @membershipsTitle.
  ///
  /// In en, this message translates to:
  /// **'Memberships'**
  String get membershipsTitle;

  /// No description provided for @membershipsEnabledField.
  ///
  /// In en, this message translates to:
  /// **'Turn on memberships'**
  String get membershipsEnabledField;

  /// No description provided for @membershipsEnabledHint.
  ///
  /// In en, this message translates to:
  /// **'Sell washes paid in advance, or a subscription, with the terms you set. Turning it off keeps what customers bought.'**
  String get membershipsEnabledHint;

  /// No description provided for @membershipPlansTitle.
  ///
  /// In en, this message translates to:
  /// **'Membership plans'**
  String get membershipPlansTitle;

  /// No description provided for @addMembershipPlan.
  ///
  /// In en, this message translates to:
  /// **'Add a plan'**
  String get addMembershipPlan;

  /// No description provided for @noMembershipPlans.
  ///
  /// In en, this message translates to:
  /// **'No plans yet. The owner adds them in settings.'**
  String get noMembershipPlans;

  /// No description provided for @membershipNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. 10-wash membership'**
  String get membershipNameHint;

  /// No description provided for @membershipPriceField.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get membershipPriceField;

  /// No description provided for @membershipUnlimited.
  ///
  /// In en, this message translates to:
  /// **'No limit on washes'**
  String get membershipUnlimited;

  /// No description provided for @membershipWashesField.
  ///
  /// In en, this message translates to:
  /// **'Number of washes'**
  String get membershipWashesField;

  /// No description provided for @membershipValidityField.
  ///
  /// In en, this message translates to:
  /// **'Valid for how many days'**
  String get membershipValidityField;

  /// No description provided for @membershipScopeField.
  ///
  /// In en, this message translates to:
  /// **'Who it is for'**
  String get membershipScopeField;

  /// No description provided for @membershipForCustomer.
  ///
  /// In en, this message translates to:
  /// **'Any of the customer\'s cars'**
  String get membershipForCustomer;

  /// No description provided for @membershipForOneCar.
  ///
  /// In en, this message translates to:
  /// **'One car'**
  String get membershipForOneCar;

  /// No description provided for @membershipServicesField.
  ///
  /// In en, this message translates to:
  /// **'Services covered'**
  String get membershipServicesField;

  /// No description provided for @membershipChooseServices.
  ///
  /// In en, this message translates to:
  /// **'Choose at least one service'**
  String get membershipChooseServices;

  /// No description provided for @membershipPlanOn.
  ///
  /// In en, this message translates to:
  /// **'Offered for sale'**
  String get membershipPlanOn;

  /// No description provided for @membershipPlanOff.
  ///
  /// In en, this message translates to:
  /// **'not for sale'**
  String get membershipPlanOff;

  /// No description provided for @membershipWashes.
  ///
  /// In en, this message translates to:
  /// **'{count} washes'**
  String membershipWashes(int count);

  /// No description provided for @membershipValidity.
  ///
  /// In en, this message translates to:
  /// **'{days} days'**
  String membershipValidity(int days);

  /// No description provided for @membershipWashesLeft.
  ///
  /// In en, this message translates to:
  /// **'{count} washes left'**
  String membershipWashesLeft(int count);

  /// No description provided for @membershipUntil.
  ///
  /// In en, this message translates to:
  /// **'until {date}'**
  String membershipUntil(String date);

  /// No description provided for @membershipSell.
  ///
  /// In en, this message translates to:
  /// **'Sell'**
  String get membershipSell;

  /// No description provided for @membershipCarField.
  ///
  /// In en, this message translates to:
  /// **'Which car'**
  String get membershipCarField;

  /// No description provided for @membershipStop.
  ///
  /// In en, this message translates to:
  /// **'Stop membership'**
  String get membershipStop;

  /// No description provided for @membershipStopExplained.
  ///
  /// In en, this message translates to:
  /// **'No more washes can be taken from it. No money is returned here, so settle that with the customer yourself.'**
  String get membershipStopExplained;

  /// No description provided for @membershipStopped.
  ///
  /// In en, this message translates to:
  /// **'stopped'**
  String get membershipStopped;

  /// No description provided for @membershipUse.
  ///
  /// In en, this message translates to:
  /// **'Use {name}'**
  String membershipUse(String name);

  /// No description provided for @membershipsSoldTile.
  ///
  /// In en, this message translates to:
  /// **'Memberships sold'**
  String get membershipsSoldTile;

  /// No description provided for @whatsAppButton.
  ///
  /// In en, this message translates to:
  /// **'Message on WhatsApp'**
  String get whatsAppButton;

  /// No description provided for @whatsAppRemind.
  ///
  /// In en, this message translates to:
  /// **'Remind on WhatsApp'**
  String get whatsAppRemind;

  /// No description provided for @whatsAppNotOpened.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp could not be opened.'**
  String get whatsAppNotOpened;

  /// No description provided for @messageTemplatesTitle.
  ///
  /// In en, this message translates to:
  /// **'Message templates'**
  String get messageTemplatesTitle;

  /// No description provided for @messageTemplatesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'The WhatsApp messages staff send'**
  String get messageTemplatesSubtitle;

  /// No description provided for @messageTemplatesHint.
  ///
  /// In en, this message translates to:
  /// **'Write each message as you like. Tap a word below it to insert it where the cursor is; it becomes the customer\'s details when the message is sent.'**
  String get messageTemplatesHint;

  /// No description provided for @messageTemplateReady.
  ///
  /// In en, this message translates to:
  /// **'Car ready'**
  String get messageTemplateReady;

  /// No description provided for @messageTemplateReminder.
  ///
  /// In en, this message translates to:
  /// **'Booking reminder'**
  String get messageTemplateReminder;

  /// No description provided for @messageTemplateGreeting.
  ///
  /// In en, this message translates to:
  /// **'Greeting'**
  String get messageTemplateGreeting;

  /// No description provided for @messageTemplatePreview.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get messageTemplatePreview;

  /// No description provided for @messageTemplateRestore.
  ///
  /// In en, this message translates to:
  /// **'Restore the default text'**
  String get messageTemplateRestore;

  /// No description provided for @messageSampleName.
  ///
  /// In en, this message translates to:
  /// **'Hussain'**
  String get messageSampleName;

  /// No description provided for @whatsAppSend.
  ///
  /// In en, this message translates to:
  /// **'Send a WhatsApp message'**
  String get whatsAppSend;

  /// No description provided for @messageTemplateThanks.
  ///
  /// In en, this message translates to:
  /// **'Thanks after handing over'**
  String get messageTemplateThanks;

  /// No description provided for @membershipAfterSaving.
  ///
  /// In en, this message translates to:
  /// **'Save the customer first; their page then lets you sell a membership.'**
  String get membershipAfterSaving;

  /// No description provided for @refundTitle.
  ///
  /// In en, this message translates to:
  /// **'Refund'**
  String get refundTitle;

  /// No description provided for @refundsLabel.
  ///
  /// In en, this message translates to:
  /// **'Refunds'**
  String get refundsLabel;

  /// No description provided for @refundReasonField.
  ///
  /// In en, this message translates to:
  /// **'Reason for the refund'**
  String get refundReasonField;

  /// No description provided for @refundAmountBy.
  ///
  /// In en, this message translates to:
  /// **'{amount} by {method}'**
  String refundAmountBy(String amount, String method);

  /// No description provided for @refundNothingToPay.
  ///
  /// In en, this message translates to:
  /// **'This invoice had nothing to pay.'**
  String get refundNothingToPay;

  /// No description provided for @refundCashHint.
  ///
  /// In en, this message translates to:
  /// **'Take the cash from the drawer of the cashier who collected it if still open, otherwise from your own. The invoice stays on record as refunded, the order goes back to unpaid, and points or a membership wash go back too.'**
  String get refundCashHint;

  /// No description provided for @refundHint.
  ///
  /// In en, this message translates to:
  /// **'Return the money yourself the same way it was paid; the app only records it. The invoice stays on record as refunded, the order goes back to unpaid, and points or a membership wash go back too.'**
  String get refundHint;

  /// No description provided for @pointsMovementRefund.
  ///
  /// In en, this message translates to:
  /// **'Points put right after a refund'**
  String get pointsMovementRefund;

  /// No description provided for @settingsGeneralSection.
  ///
  /// In en, this message translates to:
  /// **'Car wash details'**
  String get settingsGeneralSection;

  /// No description provided for @settingsRewardsSection.
  ///
  /// In en, this message translates to:
  /// **'Memberships and points'**
  String get settingsRewardsSection;

  /// No description provided for @membershipPlansHint.
  ///
  /// In en, this message translates to:
  /// **'Washes the customer pays for in advance and uses over several visits. To group services into one visit at a lower price, add a package in services and prices instead.'**
  String get membershipPlansHint;

  /// No description provided for @homeTitle.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get homeTitle;

  /// No description provided for @offersTitle.
  ///
  /// In en, this message translates to:
  /// **'Offers'**
  String get offersTitle;

  /// No description provided for @offersSubtitle.
  ///
  /// In en, this message translates to:
  /// **'What the customer page shows, with the prices'**
  String get offersSubtitle;

  /// No description provided for @addOffer.
  ///
  /// In en, this message translates to:
  /// **'Add offer'**
  String get addOffer;

  /// No description provided for @editOffer.
  ///
  /// In en, this message translates to:
  /// **'Edit offer'**
  String get editOffer;

  /// No description provided for @offersPageHint.
  ///
  /// In en, this message translates to:
  /// **'Customers see the active offers on your public page (add your site address before it):'**
  String get offersPageHint;

  /// No description provided for @noOffersYet.
  ///
  /// In en, this message translates to:
  /// **'No offers yet. Add one to show it to your customers.'**
  String get noOffersYet;

  /// No description provided for @offerTitleField.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get offerTitleField;

  /// No description provided for @offerTitleMissing.
  ///
  /// In en, this message translates to:
  /// **'Enter the offer\'s title'**
  String get offerTitleMissing;

  /// No description provided for @offerDescriptionField.
  ///
  /// In en, this message translates to:
  /// **'Description (optional)'**
  String get offerDescriptionField;

  /// No description provided for @offerPriceField.
  ///
  /// In en, this message translates to:
  /// **'Price (optional)'**
  String get offerPriceField;

  /// No description provided for @offerNoExpiry.
  ///
  /// In en, this message translates to:
  /// **'No end date'**
  String get offerNoExpiry;

  /// No description provided for @offerPickExpiry.
  ///
  /// In en, this message translates to:
  /// **'End date'**
  String get offerPickExpiry;

  /// No description provided for @offerExpires.
  ///
  /// In en, this message translates to:
  /// **'Until'**
  String get offerExpires;

  /// No description provided for @offerActiveField.
  ///
  /// In en, this message translates to:
  /// **'Shown on the customer page'**
  String get offerActiveField;

  /// No description provided for @deleteOfferTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete the offer?'**
  String get deleteOfferTitle;

  /// No description provided for @deleteOfferConfirm.
  ///
  /// In en, this message translates to:
  /// **'It disappears from the customer page right away.'**
  String get deleteOfferConfirm;

  /// No description provided for @queueDelayField.
  ///
  /// In en, this message translates to:
  /// **'Longest wait before the wash and before pickup (minutes)'**
  String get queueDelayField;

  /// No description provided for @queueDelayHint.
  ///
  /// In en, this message translates to:
  /// **'A car waiting for its wash, or ready and not collected, for longer than this shows as delayed. The wash itself is timed by its services, so a car is not late before they are done.'**
  String get queueDelayHint;

  /// No description provided for @socialLinksSection.
  ///
  /// In en, this message translates to:
  /// **'Social accounts'**
  String get socialLinksSection;

  /// No description provided for @socialLinksHint.
  ///
  /// In en, this message translates to:
  /// **'Shown on the customer page. Write a link or just the username; for WhatsApp, the number. Leave a field empty to hide it.'**
  String get socialLinksHint;

  /// No description provided for @mapsLinkField.
  ///
  /// In en, this message translates to:
  /// **'Location on the map'**
  String get mapsLinkField;

  /// No description provided for @mapsLinkHint.
  ///
  /// In en, this message translates to:
  /// **'Open the branch in Google Maps, tap Share, and paste the link here. It appears on the customer page.'**
  String get mapsLinkHint;

  /// No description provided for @queueDelayInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter 5 to 240 minutes'**
  String get queueDelayInvalid;

  /// No description provided for @dashboardSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Here is your car wash today'**
  String get dashboardSubtitle;

  /// No description provided for @dashboardOperationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Right now'**
  String get dashboardOperationsTitle;

  /// No description provided for @dashboardCarsInWash.
  ///
  /// In en, this message translates to:
  /// **'cars in the wash'**
  String get dashboardCarsInWash;

  /// No description provided for @dashboardWashEmpty.
  ///
  /// In en, this message translates to:
  /// **'No cars in the wash right now'**
  String get dashboardWashEmpty;

  /// No description provided for @dashboardDelayed.
  ///
  /// In en, this message translates to:
  /// **'Delayed: {count}'**
  String dashboardDelayed(int count);

  /// No description provided for @dashboardDelayedHint.
  ///
  /// In en, this message translates to:
  /// **'Past their time in the stage · tap to open the queue'**
  String get dashboardDelayedHint;

  /// No description provided for @dashboardNoneDelayed.
  ///
  /// In en, this message translates to:
  /// **'No car is delayed'**
  String get dashboardNoneDelayed;

  /// No description provided for @dashboardSalesToday.
  ///
  /// In en, this message translates to:
  /// **'Sales today'**
  String get dashboardSalesToday;

  /// No description provided for @dashboardVsLastWeek.
  ///
  /// In en, this message translates to:
  /// **'{change}% on last {weekday}'**
  String dashboardVsLastWeek(String change, String weekday);

  /// No description provided for @dashboardCarsToday.
  ///
  /// In en, this message translates to:
  /// **'Cars today'**
  String get dashboardCarsToday;

  /// No description provided for @dashboardDelivered.
  ///
  /// In en, this message translates to:
  /// **'{count} handed over'**
  String dashboardDelivered(int count);

  /// No description provided for @dashboardBookingsToday.
  ///
  /// In en, this message translates to:
  /// **'Bookings today'**
  String get dashboardBookingsToday;

  /// No description provided for @dashboardNextBooking.
  ///
  /// In en, this message translates to:
  /// **'Next at {time}'**
  String dashboardNextBooking(String time);

  /// No description provided for @dashboardNoMoreBookings.
  ///
  /// In en, this message translates to:
  /// **'None still to come'**
  String get dashboardNoMoreBookings;

  /// No description provided for @dashboardAverageWait.
  ///
  /// In en, this message translates to:
  /// **'Average wait'**
  String get dashboardAverageWait;

  /// No description provided for @dashboardAverageWaitHint.
  ///
  /// In en, this message translates to:
  /// **'From joining the queue to the wash starting'**
  String get dashboardAverageWaitHint;

  /// No description provided for @dashboardAttentionTitle.
  ///
  /// In en, this message translates to:
  /// **'Needs your attention'**
  String get dashboardAttentionTitle;

  /// No description provided for @dashboardPendingBookings.
  ///
  /// In en, this message translates to:
  /// **'Bookings to confirm: {count}'**
  String dashboardPendingBookings(int count);

  /// No description provided for @dashboardPendingBookingsHint.
  ///
  /// In en, this message translates to:
  /// **'Made on the customer page'**
  String get dashboardPendingBookingsHint;

  /// No description provided for @dashboardLowStock.
  ///
  /// In en, this message translates to:
  /// **'Materials at their minimum: {count}'**
  String dashboardLowStock(int count);

  /// No description provided for @dashboardUncountedShifts.
  ///
  /// In en, this message translates to:
  /// **'Drawers not counted: {count}'**
  String dashboardUncountedShifts(int count);

  /// No description provided for @dashboardUncountedShiftsHint.
  ///
  /// In en, this message translates to:
  /// **'Shifts closed on their own; count them on the daily sales report'**
  String get dashboardUncountedShiftsHint;

  /// No description provided for @dashboardSalesWeek.
  ///
  /// In en, this message translates to:
  /// **'Sales · last 7 days'**
  String get dashboardSalesWeek;

  /// No description provided for @dashboardToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get dashboardToday;

  /// No description provided for @dashboardQuickActions.
  ///
  /// In en, this message translates to:
  /// **'Quick actions'**
  String get dashboardQuickActions;

  /// No description provided for @messageTemplateComeback.
  ///
  /// In en, this message translates to:
  /// **'We miss you'**
  String get messageTemplateComeback;

  /// No description provided for @reportsTitle.
  ///
  /// In en, this message translates to:
  /// **'Reports'**
  String get reportsTitle;

  /// No description provided for @reportsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sales, profit, drawers, operations and customers'**
  String get reportsSubtitle;

  /// No description provided for @cashControlTitle.
  ///
  /// In en, this message translates to:
  /// **'Drawers and discounts'**
  String get cashControlTitle;

  /// No description provided for @cashControlHint.
  ///
  /// In en, this message translates to:
  /// **'Cash short or over, discounts and refunds, and who gave them'**
  String get cashControlHint;

  /// No description provided for @operationsReportTitle.
  ///
  /// In en, this message translates to:
  /// **'Operations'**
  String get operationsReportTitle;

  /// No description provided for @operationsReportHint.
  ///
  /// In en, this message translates to:
  /// **'Time in each stage and the share of cars delayed'**
  String get operationsReportHint;

  /// No description provided for @customersReportTitle.
  ///
  /// In en, this message translates to:
  /// **'Customers report'**
  String get customersReportTitle;

  /// No description provided for @customersReportHint.
  ///
  /// In en, this message translates to:
  /// **'New, returning, most frequent, and those who stopped coming'**
  String get customersReportHint;

  /// No description provided for @materialsUsageHint.
  ///
  /// In en, this message translates to:
  /// **'Stock and the materials used each day'**
  String get materialsUsageHint;

  /// No description provided for @cashShort.
  ///
  /// In en, this message translates to:
  /// **'Cash short'**
  String get cashShort;

  /// No description provided for @cashOver.
  ///
  /// In en, this message translates to:
  /// **'Cash over'**
  String get cashOver;

  /// No description provided for @discountsSection.
  ///
  /// In en, this message translates to:
  /// **'Discounts'**
  String get discountsSection;

  /// No description provided for @drawersSection.
  ///
  /// In en, this message translates to:
  /// **'Drawers'**
  String get drawersSection;

  /// No description provided for @drawersSummary.
  ///
  /// In en, this message translates to:
  /// **'{closed} shifts closed, {counted} of them counted'**
  String drawersSummary(int closed, int counted);

  /// No description provided for @drawersAllMatched.
  ///
  /// In en, this message translates to:
  /// **'Every drawer matched'**
  String get drawersAllMatched;

  /// No description provided for @notCounted.
  ///
  /// In en, this message translates to:
  /// **'Not counted'**
  String get notCounted;

  /// No description provided for @timesCount.
  ///
  /// In en, this message translates to:
  /// **'{count} times'**
  String timesCount(int count);

  /// No description provided for @largestSection.
  ///
  /// In en, this message translates to:
  /// **'Largest'**
  String get largestSection;

  /// No description provided for @noReason.
  ///
  /// In en, this message translates to:
  /// **'No reason given'**
  String get noReason;

  /// No description provided for @noCarsInPeriod.
  ///
  /// In en, this message translates to:
  /// **'No cars were checked in during this period'**
  String get noCarsInPeriod;

  /// No description provided for @opsCheckedIn.
  ///
  /// In en, this message translates to:
  /// **'Cars checked in'**
  String get opsCheckedIn;

  /// No description provided for @opsDelivered.
  ///
  /// In en, this message translates to:
  /// **'Handed over'**
  String get opsDelivered;

  /// No description provided for @opsCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get opsCancelled;

  /// No description provided for @opsDelayedShare.
  ///
  /// In en, this message translates to:
  /// **'Delayed'**
  String get opsDelayedShare;

  /// No description provided for @stageTimesSection.
  ///
  /// In en, this message translates to:
  /// **'Average time in each stage'**
  String get stageTimesSection;

  /// No description provided for @stageWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting for the wash'**
  String get stageWaiting;

  /// No description provided for @stageWashing.
  ///
  /// In en, this message translates to:
  /// **'Washing'**
  String get stageWashing;

  /// No description provided for @stagePickup.
  ///
  /// In en, this message translates to:
  /// **'Ready until picked up'**
  String get stagePickup;

  /// No description provided for @stageTotal.
  ///
  /// In en, this message translates to:
  /// **'Check-in to hand-over'**
  String get stageTotal;

  /// No description provided for @slowestStageNote.
  ///
  /// In en, this message translates to:
  /// **'The longest stage, in red, is where the wash is held up.'**
  String get slowestStageNote;

  /// No description provided for @delayedNote.
  ///
  /// In en, this message translates to:
  /// **'A car counts as delayed after more than {minutes} minutes waiting for the wash or for pickup, or when its wash runs past the time its services take.'**
  String delayedNote(int minutes);

  /// No description provided for @custVisited.
  ///
  /// In en, this message translates to:
  /// **'Customers who came'**
  String get custVisited;

  /// No description provided for @custNew.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get custNew;

  /// No description provided for @custReturning.
  ///
  /// In en, this message translates to:
  /// **'Returning'**
  String get custReturning;

  /// No description provided for @custWithout.
  ///
  /// In en, this message translates to:
  /// **'Cars without a customer'**
  String get custWithout;

  /// No description provided for @topCustomersSection.
  ///
  /// In en, this message translates to:
  /// **'Most frequent'**
  String get topCustomersSection;

  /// No description provided for @visitsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} visits'**
  String visitsCount(int count);

  /// No description provided for @lapsedSection.
  ///
  /// In en, this message translates to:
  /// **'Not back for {days} days'**
  String lapsedSection(int days);

  /// No description provided for @lapsedNote.
  ///
  /// In en, this message translates to:
  /// **'Send them the \"We miss you\" message from the WhatsApp button; its wording is in the message templates.'**
  String get lapsedNote;

  /// No description provided for @lastVisit.
  ///
  /// In en, this message translates to:
  /// **'Last visit {date}'**
  String lastVisit(String date);

  /// No description provided for @noLapsed.
  ///
  /// In en, this message translates to:
  /// **'Every customer has been back lately'**
  String get noLapsed;

  /// No description provided for @settingsCarWashPage.
  ///
  /// In en, this message translates to:
  /// **'Car wash and contact'**
  String get settingsCarWashPage;

  /// No description provided for @settingsCarWashPageHint.
  ///
  /// In en, this message translates to:
  /// **'Name, language, contact and opening hours'**
  String get settingsCarWashPageHint;

  /// No description provided for @settingsOperationsPage.
  ///
  /// In en, this message translates to:
  /// **'Operations'**
  String get settingsOperationsPage;

  /// No description provided for @settingsOperationsPageHint.
  ///
  /// In en, this message translates to:
  /// **'Bays, queue and bookings'**
  String get settingsOperationsPageHint;

  /// No description provided for @settingsFinancePage.
  ///
  /// In en, this message translates to:
  /// **'Finance'**
  String get settingsFinancePage;

  /// No description provided for @settingsFinancePageHint.
  ///
  /// In en, this message translates to:
  /// **'VAT, prices and expense categories'**
  String get settingsFinancePageHint;

  /// No description provided for @settingsCustomersPage.
  ///
  /// In en, this message translates to:
  /// **'Customers'**
  String get settingsCustomersPage;

  /// No description provided for @settingsCustomersPageHint.
  ///
  /// In en, this message translates to:
  /// **'Points, memberships and customer messages'**
  String get settingsCustomersPageHint;

  /// No description provided for @contactAndHoursTitle.
  ///
  /// In en, this message translates to:
  /// **'Contact and opening hours'**
  String get contactAndHoursTitle;

  /// No description provided for @contactAndHoursHint.
  ///
  /// In en, this message translates to:
  /// **'Phone, address, map and opening hours'**
  String get contactAndHoursHint;

  /// No description provided for @branchesManagedHint.
  ///
  /// In en, this message translates to:
  /// **'Each branch has its own contact, hours and bays on the Branches page'**
  String get branchesManagedHint;

  /// No description provided for @addBranchHint.
  ///
  /// In en, this message translates to:
  /// **'Add another branch when you expand'**
  String get addBranchHint;

  /// No description provided for @addWhatTitle.
  ///
  /// In en, this message translates to:
  /// **'What are you recording?'**
  String get addWhatTitle;

  /// No description provided for @addOrdinaryExpense.
  ///
  /// In en, this message translates to:
  /// **'Ordinary expense'**
  String get addOrdinaryExpense;

  /// No description provided for @addOrdinaryExpenseHint.
  ///
  /// In en, this message translates to:
  /// **'Rent, electricity, maintenance, wages… does not change the stock'**
  String get addOrdinaryExpenseHint;

  /// No description provided for @addMaterialsPurchase.
  ///
  /// In en, this message translates to:
  /// **'Materials for the stock'**
  String get addMaterialsPurchase;

  /// No description provided for @addMaterialsPurchaseHint.
  ///
  /// In en, this message translates to:
  /// **'Adds to the stock and is recorded as an expense automatically'**
  String get addMaterialsPurchaseHint;

  /// No description provided for @recordAsPurchase.
  ///
  /// In en, this message translates to:
  /// **'Record it as a purchase'**
  String get recordAsPurchase;

  /// No description provided for @chooseBranchTitle.
  ///
  /// In en, this message translates to:
  /// **'For which branch?'**
  String get chooseBranchTitle;

  /// No description provided for @openPurchaseInInventory.
  ///
  /// In en, this message translates to:
  /// **'View the purchase in the inventory'**
  String get openPurchaseInInventory;

  /// No description provided for @payThisExpense.
  ///
  /// In en, this message translates to:
  /// **'Pay this expense'**
  String get payThisExpense;
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
