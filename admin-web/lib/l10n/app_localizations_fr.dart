// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'Product Scanner Admin';

  @override
  String get loginTitle => 'Connexion administrateur';

  @override
  String get email => 'Adresse e-mail';

  @override
  String get emailRequired => 'Adresse e-mail requise';

  @override
  String get emailInvalid => 'Adresse e-mail invalide';

  @override
  String get password => 'Mot de passe';

  @override
  String get passwordRequired => 'Mot de passe requis';

  @override
  String get signIn => 'Se connecter';

  @override
  String get dashboard => 'Tableau de bord';

  @override
  String get dashboardHint =>
      'Cliquez sur une statistique pour afficher les détails.';

  @override
  String get products => 'Produits';

  @override
  String get users => 'Utilisateurs';

  @override
  String get submissions => 'Soumissions';

  @override
  String get profile => 'Profil';

  @override
  String get logout => 'Se déconnecter';

  @override
  String get retry => 'Réessayer';

  @override
  String get noResults => 'Aucun résultat.';

  @override
  String get previousPage => 'Page précédente';

  @override
  String get nextPage => 'Page suivante';

  @override
  String pageIndicator(Object page, Object pages) {
    return 'Page $page / $pages';
  }

  @override
  String get searchProduct => 'Rechercher un produit';

  @override
  String get search => 'Rechercher';

  @override
  String get searchUser => 'Rechercher par adresse e-mail';

  @override
  String barcode(Object barcode) {
    return 'Code-barres : $barcode';
  }

  @override
  String get administrator => 'Administrateur';

  @override
  String get user => 'Utilisateur';

  @override
  String registeredOn(Object date) {
    return 'Inscrit le $date';
  }

  @override
  String get all => 'Toutes';

  @override
  String get pending => 'En attente';

  @override
  String get approved => 'Approuvées';

  @override
  String get rejected => 'Rejetées';

  @override
  String get statusPending => 'En attente';

  @override
  String get statusApproved => 'Approuvée';

  @override
  String get statusRejected => 'Rejetée';

  @override
  String rejectionReason(Object reason) {
    return 'Motif : $reason';
  }

  @override
  String get profileTitle => 'Profil administrateur';

  @override
  String get profileEmail => 'Adresse e-mail';

  @override
  String get profileId => 'Identifiant';

  @override
  String get profileRole => 'Rôle';

  @override
  String get viewDetails => 'Voir les détails';

  @override
  String get pendingSubmissions => 'Soumissions en attente';

  @override
  String get approvedSubmissions => 'Soumissions approuvées';

  @override
  String get rejectedSubmissions => 'Soumissions rejetées';

  @override
  String get language => 'Langue';

  @override
  String get french => 'Français';

  @override
  String get english => 'English';

  @override
  String get arabic => 'العربية';

  @override
  String get notAdmin => 'Cette interface est réservée aux administrateurs.';

  @override
  String get invalidCredentials => 'Identifiants invalides.';

  @override
  String get serverError => 'Erreur serveur.';

  @override
  String get networkError => 'Impossible de joindre le serveur.';

  @override
  String get sessionError => 'Impossible de vérifier la session.';

  @override
  String get approve => 'Approuver';

  @override
  String get reject => 'Rejeter';

  @override
  String get approveConfirmation => 'Approuver cette soumission ?';

  @override
  String get rejectConfirmation => 'Rejeter cette soumission ?';

  @override
  String get rejectionReasonLabel => 'Motif du rejet';

  @override
  String get cancel => 'Annuler';

  @override
  String get approveSuccess => 'Soumission approuvée.';

  @override
  String get rejectSuccess => 'Soumission rejetée.';

  @override
  String get actionError => 'Impossible de traiter cette soumission.';
}
