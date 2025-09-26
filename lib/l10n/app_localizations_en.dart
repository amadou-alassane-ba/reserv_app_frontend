// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get createAccount => 'Create Account';

  @override
  String get phoneNumber => 'Phone Number';

  @override
  String get password => 'Password';

  @override
  String get role => 'Role';

  @override
  String get signup => 'Sign Up';

  @override
  String get signin => 'Sign In';

  @override
  String get welcomeBack => 'Welcome Back';

  @override
  String get signinLink => 'You have an account? Sign In';

  @override
  String get signupLink => 'Don\'t have an account? Sign Up';

  @override
  String get phoneRequired => 'Phone number required';

  @override
  String get passwordRequired => 'Password required';

  @override
  String get roleRequired => 'Role required';

  @override
  String get signupFailed => 'Signup failed. Try again';

  @override
  String get signinFailed => 'Invalid phone number or password';

  @override
  String welcomeTitle(Object role) {
    return 'Welcome, $role 👋';
  }

  @override
  String get welcomeSubtitle => 'Choose what you want to explore';

  @override
  String get terrains => 'Terrains';

  @override
  String get myTerrains => 'My Terrains';

  @override
  String get reservations => 'Reservations';

  @override
  String get adminDashboard => 'Admin Dashboard';

  @override
  String get searchHint => 'Search terrains...';

  @override
  String get city => 'City';

  @override
  String get createTerrain => 'Create a terrain';

  @override
  String get name => 'Name';

  @override
  String get pricePerHour => 'Price per hour';

  @override
  String get pickAddress => 'Pick an address';

  @override
  String get selectedAddress => 'Selected address';

  @override
  String get cancel => 'Cancel';

  @override
  String get create => 'Create';

  @override
  String get delete => 'Delete';

  @override
  String get deleted => 'Deleted';

  @override
  String get reservation => 'Reservation';

  @override
  String get confirmDelete => 'Delete terrain';

  @override
  String confirmDeleteMessage(Object terrainName) {
    return 'Do you really want to delete $terrainName?';
  }

  @override
  String reservationRequested(Object terrainName) {
    return 'Reservation requested for $terrainName';
  }

  @override
  String get noAddressSelected => 'No address selected';

  @override
  String get pickLocation => 'Pick a location';

  @override
  String get searchAddress => 'Search address';

  @override
  String get locationServicesDisabled => 'Location services are disabled.';

  @override
  String get locationPermissionDenied => 'Location permission denied.';

  @override
  String get locationPermissionDeniedForever => 'Location permission permanently denied.';

  @override
  String get locationError => 'Location error:';

  @override
  String get editTerrain => 'Edit terrain';

  @override
  String get save => 'Save';

  @override
  String reserveTerrain(Object terrainName) {
    return 'Reserve $terrainName';
  }

  @override
  String failedToLoadReservations(Object error) {
    return 'Failed to load reservations: $error';
  }

  @override
  String get alreadyReserved => 'This slot is already reserved.';

  @override
  String get reservationConfirmed => 'Reservation confirmed!';

  @override
  String get reservationFailed => 'Reservation failed';

  @override
  String get reservedHours => 'Reserved hours';

  @override
  String get fullyBooked => 'Fully booked!';

  @override
  String get noReservations => 'No reservations found';

  @override
  String get fullTag => 'FULL';

  @override
  String get reserve => 'Reserve';

  @override
  String get failedLoadReservations => 'Failed to load reservations';

  @override
  String get slotAlreadyReserved => 'This slot is already reserved.';

  @override
  String get fullLabel => 'FULL';

  @override
  String get reservationFailedGeneric => 'Reservation failed.';

  @override
  String get mustBeLoggedIn => 'You must be logged in to reserve';

  @override
  String get reserved => 'Reserved';

  @override
  String get available => 'Available';

  @override
  String get reservationForTerrain => 'Reservation for terrain';

  @override
  String get start => 'Start';

  @override
  String get end => 'End';

  @override
  String get status => 'Status';

  @override
  String get reservationForPlayer => 'Reservation for your terrain';

  @override
  String get phone => 'Phone';

  @override
  String get failedUpdateStatus => 'Failed to update status';

  @override
  String statusUpdated(Object status) {
    return 'Status updated to $status';
  }

  @override
  String get unknownTerrain => 'Unknown terrain';

  @override
  String get unknownUser => 'Unknown user';

  @override
  String statusLabel(String status) {
    String _temp0 = intl.Intl.selectLogic(
      status,
      {
        'pending': 'Pending',
        'accepted': 'Accepted',
        'declined': 'Declined',
        'cancelled': 'Cancelled',
        'other': 'Unknown',
      },
    );
    return '$_temp0';
  }
}
