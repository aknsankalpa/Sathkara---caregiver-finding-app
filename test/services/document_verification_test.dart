import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_application_1/services/document_verification.dart';
import 'package:flutter_application_1/services/matching_service.dart';

void main() {
  group('allDocumentsApproved', () {
    test('no police clearance on file is not verified', () {
      expect(allDocumentsApproved({'documentReviews': {}}), isFalse);
    });

    test('police clearance still awaiting a decision is not verified', () {
      expect(
        allDocumentsApproved({'policeClearanceUrl': 'u', 'documentReviews': {}}),
        isFalse,
      );
    });

    test('a rejected certificate blocks verification', () {
      expect(
        allDocumentsApproved({
          'policeClearanceUrl': 'u',
          'certificateUrls': ['c'],
          'documentReviews': {
            'policeClearance': {'status': 'approved'},
            'cert0': {'status': 'rejected'},
          },
        }),
        isFalse,
      );
    });

    test('every submitted document approved is verified', () {
      expect(
        allDocumentsApproved({
          'policeClearanceUrl': 'u',
          'certificateUrls': ['c'],
          'otherDocumentUrls': ['o'],
          'documentReviews': {
            'policeClearance': {'status': 'approved'},
            'cert0': {'status': 'approved'},
            'other0': {'status': 'approved'},
          },
        }),
        isTrue,
      );
    });
  });

  test('unverified caregivers are excluded from ranking', () {
    final caregiver = {
      'uid': 'x',
      'nicVerified': true,
      'careCategory': 'Elder care',
      'careTypes': ['Full-time'],
      'skills': ['Mobility assistance'],
      'gender': 'Female',
      'policeClearanceUrl': 'u',
      'documentReviews': {'policeClearance': {'status': 'rejected'}},
      'city': 'Colombo',
    };
    final ctx = MatchContext(requestArgs: {'careType': 'Elder care', 'schedule': 'Full-time', 'requiredSkills': ['Mobility assistance']});
    expect(MatchingService.isEligible(caregiver, ctx), isFalse);
  });
}
