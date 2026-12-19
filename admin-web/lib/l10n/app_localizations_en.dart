// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Product Scanner Admin';

  @override
  String get loginTitle => 'Administrator login';

  @override
  String get email => 'Email address';

  @override
  String get emailRequired => 'Email address is required';

  @override
  String get emailInvalid => 'Invalid email address';

  @override
  String get password => 'Password';

  @override
  String get passwordRequired => 'Password is required';

  @override
  String get signIn => 'Sign in';

  @override
  String get dashboard => 'Dashboard';

  @override
  String get dashboardHint => 'Click a statistic to view its details.';

  @override
  String get products => 'Products';

  @override
  String get users => 'Users';

  @override
  String get submissions => 'Submissions';

  @override
  String get profile => 'Profile';

  @override
  String get logout => 'Sign out';

  @override
  String get retry => 'Retry';

  @override
  String get noResults => 'No results.';

  @override
  String get previousPage => 'Previous page';

  @override
  String get nextPage => 'Next page';

  @override
  String pageIndicator(Object page, Object pages) {
    return 'Page $page / $pages';
  }

  @override
  String get searchProduct => 'Search for a product';

  @override
  String get search => 'Search';

  @override
  String get searchUser => 'Search by email address';

  @override
  String barcode(Object barcode) {
    return 'Barcode: $barcode';
  }

  @override
  String get administrator => 'Administrator';

  @override
  String get user => 'User';

  @override
  String registeredOn(Object date) {
    return 'Registered on $date';
  }

  @override
  String get all => 'All';

  @override
  String get pending => 'Pending';

  @override
  String get approved => 'Approved';

  @override
  String get rejected => 'Rejected';

  @override
  String get statusPending => 'Pending';

  @override
  String get statusApproved => 'Approved';

  @override
  String get statusRejected => 'Rejected';

  @override
  String rejectionReason(Object reason) {
    return 'Reason: $reason';
  }

  @override
  String get profileTitle => 'Administrator profile';

  @override
  String get profileEmail => 'Email address';

  @override
  String get profileId => 'Identifier';

  @override
  String get profileRole => 'Role';

  @override
  String get viewDetails => 'View details';

  @override
  String get pendingSubmissions => 'Pending submissions';

  @override
  String get approvedSubmissions => 'Approved submissions';

  @override
  String get rejectedSubmissions => 'Rejected submissions';

  @override
  String get language => 'Language';

  @override
  String get french => 'Français';

  @override
  String get english => 'English';

  @override
  String get arabic => 'العربية';

  @override
  String get notAdmin => 'This interface is reserved for administrators.';

  @override
  String get invalidCredentials => 'Invalid credentials.';

  @override
  String get serverError => 'Server error.';

  @override
  String get networkError => 'Unable to connect to the server.';

  @override
  String get sessionError => 'Unable to verify the session.';

  @override
  String get approve => 'Approve';

  @override
  String get reject => 'Reject';

  @override
  String get approveConfirmation => 'Approve this submission?';

  @override
  String get rejectConfirmation => 'Reject this submission?';

  @override
  String get rejectionReasonLabel => 'Rejection reason';

  @override
  String get cancel => 'Cancel';

  @override
  String get approveSuccess => 'Submission approved.';

  @override
  String get rejectSuccess => 'Submission rejected.';

  @override
  String get actionError => 'Unable to process this submission.';
}
