/// A caregiver can only be ranked or requested once an admin has approved every
/// document they submitted (police clearance, certificates, other documents).
/// Decisions come from caregiverProfiles.documentReviews, written by
/// CaregiverService.setDocumentReviewStatus. Police clearance is required at
/// onboarding, so a profile without one is never verified.
bool allDocumentsApproved(Map<String, dynamic> caregiver) {
  final reviews = (caregiver['documentReviews'] as Map?)?.cast<String, dynamic>() ?? const {};
  String? statusOf(String key) => (reviews[key] as Map?)?['status'] as String?;

  final police = (caregiver['policeClearanceUrl'] as String?)?.trim() ?? '';
  if (police.isEmpty || statusOf('policeClearance') != 'approved') return false;

  final certs = (caregiver['certificateUrls'] as List?) ?? const [];
  for (var i = 0; i < certs.length; i++) {
    if (statusOf('cert$i') != 'approved') return false;
  }
  final other = (caregiver['otherDocumentUrls'] as List?) ?? const [];
  for (var i = 0; i < other.length; i++) {
    if (statusOf('other$i') != 'approved') return false;
  }
  return true;
}
