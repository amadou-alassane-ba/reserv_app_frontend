// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get createAccount => 'Créer un compte';

  @override
  String get phoneNumber => 'Numéro de téléphone';

  @override
  String get password => 'Mot de passe';

  @override
  String get role => 'Rôle';

  @override
  String get signup => 'S\'inscrire';

  @override
  String get signin => 'Se connecter';

  @override
  String get welcomeBack => 'Bon retour';

  @override
  String get signinLink => 'Vous avez un compte ? Connectez-vous';

  @override
  String get signupLink => 'Vous n\'avez pas de compte ? Inscrivez-vous';

  @override
  String get phoneRequired => 'Numéro de téléphone requis';

  @override
  String get passwordRequired => 'Mot de passe requis';

  @override
  String get roleRequired => 'Rôle requis';

  @override
  String get signupFailed => 'Échec de l\'inscription. Réessayez';

  @override
  String get signinFailed => 'Numéro de téléphone ou mot de passe invalide';

  @override
  String welcomeTitle(Object role) {
    return 'Bienvenue, $role 👋';
  }

  @override
  String get welcomeSubtitle => 'Choisissez ce que vous voulez explorer';

  @override
  String get terrains => 'Terrains';

  @override
  String get myTerrains => 'Mes terrains';

  @override
  String get reservations => 'Réservations';

  @override
  String get adminDashboard => 'Tableau de bord administrateur';

  @override
  String get searchHint => 'Rechercher des terrains...';

  @override
  String get city => 'Ville';

  @override
  String get createTerrain => 'Créer un terrain';

  @override
  String get name => 'Nom';

  @override
  String get pricePerHour => 'Prix par heure';

  @override
  String get pickAddress => 'Choisir une adresse';

  @override
  String get selectedAddress => 'Adresse sélectionnée';

  @override
  String get cancel => 'Annuler';

  @override
  String get create => 'Créer';

  @override
  String get delete => 'Supprimer';

  @override
  String get deleted => 'Supprimé';

  @override
  String get reservation => 'Réservation';

  @override
  String get confirmDelete => 'Supprimer un terrain';

  @override
  String confirmDeleteMessage(Object terrainName) {
    return 'Voulez-vous vraiment supprimer $terrainName ?';
  }

  @override
  String reservationRequested(Object terrainName) {
    return 'Réservation demandée pour $terrainName';
  }

  @override
  String get noAddressSelected => 'Aucune adresse sélectionnée';

  @override
  String get pickLocation => 'Choisir un emplacement';

  @override
  String get searchAddress => 'Rechercher une adresse';

  @override
  String get locationServicesDisabled => 'Les services de localisation sont désactivés.';

  @override
  String get locationPermissionDenied => 'Autorisation de localisation refusée.';

  @override
  String get locationPermissionDeniedForever => 'Autorisation de localisation refusée définitivement.';

  @override
  String get locationError => 'Erreur de localisation :';

  @override
  String get editTerrain => 'Modifier terrain';

  @override
  String get save => 'Enregistrer';

  @override
  String reserveTerrain(Object terrainName) {
    return 'Réserver $terrainName';
  }

  @override
  String failedToLoadReservations(Object error) {
    return 'Échec du chargement des réservations : $error';
  }

  @override
  String get alreadyReserved => 'Ce créneau est déjà réservé.';

  @override
  String get reservationConfirmed => 'Réservation confirmée !';

  @override
  String get reservationFailed => 'Échec de la réservation';

  @override
  String get reservedHours => 'Heures réservées';

  @override
  String get fullyBooked => 'Complet !';

  @override
  String get noReservations => 'Aucune réservation trouvée';

  @override
  String get fullTag => 'COMPLET';

  @override
  String get reserve => 'Réserver';

  @override
  String get failedLoadReservations => 'Échec du chargement des réservations';

  @override
  String get slotAlreadyReserved => 'Ce créneau est déjà réservé.';

  @override
  String get fullLabel => 'COMPLET';

  @override
  String get reservationFailedGeneric => 'Échec de la réservation.';

  @override
  String get mustBeLoggedIn => 'Vous devez être connecté pour réserver';

  @override
  String get reserved => 'Réservé';

  @override
  String get available => 'Disponible';

  @override
  String get reservationForTerrain => 'Réservation pour le terrain';

  @override
  String get start => 'Début';

  @override
  String get end => 'Fin';

  @override
  String get status => 'Statut';

  @override
  String get reservationForPlayer => 'Réservation pour votre terrain';

  @override
  String get phone => 'Téléphone';

  @override
  String get failedUpdateStatus => 'Échec de la mise à jour du statut';

  @override
  String statusUpdated(Object status) {
    return 'Statut mis à jour en $status';
  }

  @override
  String get unknownTerrain => 'Terrain inconnu';

  @override
  String get unknownUser => 'Utilisateur inconnu';

  @override
  String statusLabel(String status) {
    String _temp0 = intl.Intl.selectLogic(
      status,
      {
        'pending': 'En attente',
        'accepted': 'Acceptée',
        'declined': 'Refusée',
        'cancelled': 'Annulée',
        'other': 'Inconnu',
      },
    );
    return '$_temp0';
  }
}
