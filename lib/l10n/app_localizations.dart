import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_fr.dart';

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

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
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
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('fr')
  ];

  /// No description provided for @createAccount.
  ///
  /// In en, this message translates to:
  /// **'Create Account'**
  String get createAccount;

  /// No description provided for @phoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Phone Number'**
  String get phoneNumber;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @role.
  ///
  /// In en, this message translates to:
  /// **'Role'**
  String get role;

  /// No description provided for @signup.
  ///
  /// In en, this message translates to:
  /// **'Sign Up'**
  String get signup;

  /// No description provided for @signin.
  ///
  /// In en, this message translates to:
  /// **'Sign In'**
  String get signin;

  /// No description provided for @welcomeBack.
  ///
  /// In en, this message translates to:
  /// **'Welcome Back'**
  String get welcomeBack;

  /// No description provided for @signinLink.
  ///
  /// In en, this message translates to:
  /// **'You have an account? Sign In'**
  String get signinLink;

  /// No description provided for @signupLink.
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account? Sign Up'**
  String get signupLink;

  /// No description provided for @phoneRequired.
  ///
  /// In en, this message translates to:
  /// **'Phone number required'**
  String get phoneRequired;

  /// No description provided for @passwordRequired.
  ///
  /// In en, this message translates to:
  /// **'Password required'**
  String get passwordRequired;

  /// No description provided for @roleRequired.
  ///
  /// In en, this message translates to:
  /// **'Role required'**
  String get roleRequired;

  /// No description provided for @signupFailed.
  ///
  /// In en, this message translates to:
  /// **'Signup failed. Try again'**
  String get signupFailed;

  /// No description provided for @signinFailed.
  ///
  /// In en, this message translates to:
  /// **'Invalid phone number or password'**
  String get signinFailed;

  /// No description provided for @welcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome, {role} 👋'**
  String welcomeTitle(Object role);

  /// No description provided for @welcomeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose what you want to explore'**
  String get welcomeSubtitle;

  /// No description provided for @terrains.
  ///
  /// In en, this message translates to:
  /// **'Terrains'**
  String get terrains;

  /// No description provided for @myTerrains.
  ///
  /// In en, this message translates to:
  /// **'My Terrains'**
  String get myTerrains;

  /// No description provided for @reservations.
  ///
  /// In en, this message translates to:
  /// **'Reservations'**
  String get reservations;

  /// No description provided for @adminDashboard.
  ///
  /// In en, this message translates to:
  /// **'Admin Dashboard'**
  String get adminDashboard;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Search terrains...'**
  String get searchHint;

  /// No description provided for @city.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get city;

  /// No description provided for @createTerrain.
  ///
  /// In en, this message translates to:
  /// **'Create a terrain'**
  String get createTerrain;

  /// No description provided for @name.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get name;

  /// No description provided for @pricePerHour.
  ///
  /// In en, this message translates to:
  /// **'Price per hour'**
  String get pricePerHour;

  /// No description provided for @pickAddress.
  ///
  /// In en, this message translates to:
  /// **'Pick an address'**
  String get pickAddress;

  /// No description provided for @selectedAddress.
  ///
  /// In en, this message translates to:
  /// **'Selected address'**
  String get selectedAddress;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @create.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get create;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @deleted.
  ///
  /// In en, this message translates to:
  /// **'Deleted'**
  String get deleted;

  /// No description provided for @reservation.
  ///
  /// In en, this message translates to:
  /// **'Reservation'**
  String get reservation;

  /// No description provided for @confirmDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete terrain'**
  String get confirmDelete;

  /// No description provided for @confirmDeleteMessage.
  ///
  /// In en, this message translates to:
  /// **'Do you really want to delete {terrainName}?'**
  String confirmDeleteMessage(Object terrainName);

  /// No description provided for @reservationRequested.
  ///
  /// In en, this message translates to:
  /// **'Reservation requested for {terrainName}'**
  String reservationRequested(Object terrainName);

  /// No description provided for @noAddressSelected.
  ///
  /// In en, this message translates to:
  /// **'No address selected'**
  String get noAddressSelected;

  /// No description provided for @pickLocation.
  ///
  /// In en, this message translates to:
  /// **'Pick a location'**
  String get pickLocation;

  /// No description provided for @searchAddress.
  ///
  /// In en, this message translates to:
  /// **'Search address'**
  String get searchAddress;

  /// No description provided for @locationServicesDisabled.
  ///
  /// In en, this message translates to:
  /// **'Location services are disabled.'**
  String get locationServicesDisabled;

  /// No description provided for @locationPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Location permission denied.'**
  String get locationPermissionDenied;

  /// No description provided for @locationPermissionDeniedForever.
  ///
  /// In en, this message translates to:
  /// **'Location permission permanently denied.'**
  String get locationPermissionDeniedForever;

  /// No description provided for @locationError.
  ///
  /// In en, this message translates to:
  /// **'Location error:'**
  String get locationError;

  /// No description provided for @editTerrain.
  ///
  /// In en, this message translates to:
  /// **'Edit terrain'**
  String get editTerrain;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @reserveTerrain.
  ///
  /// In en, this message translates to:
  /// **'Reserve {terrainName}'**
  String reserveTerrain(Object terrainName);

  /// No description provided for @failedToLoadReservations.
  ///
  /// In en, this message translates to:
  /// **'Failed to load reservations: {error}'**
  String failedToLoadReservations(Object error);

  /// No description provided for @alreadyReserved.
  ///
  /// In en, this message translates to:
  /// **'This slot is already reserved.'**
  String get alreadyReserved;

  /// No description provided for @reservationConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Reservation confirmed!'**
  String get reservationConfirmed;

  /// No description provided for @reservationFailed.
  ///
  /// In en, this message translates to:
  /// **'Reservation failed'**
  String get reservationFailed;

  /// No description provided for @reservedHours.
  ///
  /// In en, this message translates to:
  /// **'Reserved hours'**
  String get reservedHours;

  /// No description provided for @fullyBooked.
  ///
  /// In en, this message translates to:
  /// **'Fully booked!'**
  String get fullyBooked;

  /// No description provided for @noReservations.
  ///
  /// In en, this message translates to:
  /// **'No reservations found'**
  String get noReservations;

  /// No description provided for @fullTag.
  ///
  /// In en, this message translates to:
  /// **'FULL'**
  String get fullTag;

  /// No description provided for @reserve.
  ///
  /// In en, this message translates to:
  /// **'Reserve'**
  String get reserve;

  /// No description provided for @failedLoadReservations.
  ///
  /// In en, this message translates to:
  /// **'Failed to load reservations'**
  String get failedLoadReservations;

  /// No description provided for @slotAlreadyReserved.
  ///
  /// In en, this message translates to:
  /// **'This slot is already reserved.'**
  String get slotAlreadyReserved;

  /// No description provided for @fullLabel.
  ///
  /// In en, this message translates to:
  /// **'FULL'**
  String get fullLabel;

  /// No description provided for @reservationFailedGeneric.
  ///
  /// In en, this message translates to:
  /// **'Reservation failed.'**
  String get reservationFailedGeneric;

  /// No description provided for @mustBeLoggedIn.
  ///
  /// In en, this message translates to:
  /// **'You must be logged in to reserve'**
  String get mustBeLoggedIn;

  /// No description provided for @reserved.
  ///
  /// In en, this message translates to:
  /// **'Reserved'**
  String get reserved;

  /// No description provided for @available.
  ///
  /// In en, this message translates to:
  /// **'Available'**
  String get available;

  /// No description provided for @reservationForTerrain.
  ///
  /// In en, this message translates to:
  /// **'Reservation for terrain'**
  String get reservationForTerrain;

  /// No description provided for @start.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get start;

  /// No description provided for @end.
  ///
  /// In en, this message translates to:
  /// **'End'**
  String get end;

  /// No description provided for @status.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get status;

  /// No description provided for @reservationForPlayer.
  ///
  /// In en, this message translates to:
  /// **'Reservation for your terrain'**
  String get reservationForPlayer;

  /// No description provided for @phone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get phone;

  /// No description provided for @failedUpdateStatus.
  ///
  /// In en, this message translates to:
  /// **'Failed to update status'**
  String get failedUpdateStatus;

  /// No description provided for @statusUpdated.
  ///
  /// In en, this message translates to:
  /// **'Status updated to {status}'**
  String statusUpdated(Object status);

  /// No description provided for @unknownTerrain.
  ///
  /// In en, this message translates to:
  /// **'Unknown terrain'**
  String get unknownTerrain;

  /// No description provided for @unknownUser.
  ///
  /// In en, this message translates to:
  /// **'Unknown user'**
  String get unknownUser;

  /// No description provided for @statusLabel.
  ///
  /// In en, this message translates to:
  /// **'{status, select, pending{Pending} accepted{Accepted} declined{Declined} cancelled{Cancelled} other{Unknown}}'**
  String statusLabel(String status);
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['en', 'fr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {


  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en': return AppLocalizationsEn();
    case 'fr': return AppLocalizationsFr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.'
  );
}
