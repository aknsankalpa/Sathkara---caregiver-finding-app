import 'package:cloud_firestore/cloud_firestore.dart';

/// One care journal per patient, shared by every caregiver that patient hires.
/// Timeline entries live at `patientProfiles/{patientUid}/careJournal/{entryId}`
/// and the patient's current mood, vitals and activity checklist live in one
/// `careJournalState/current` document alongside them. Firestore's own offline
/// cache is the whole "draft" story: a write made offline is queryable
/// immediately with `hasPendingWrites: true` and flips to false once the server
/// confirms it.
class CareJournalService {
  CareJournalService._();
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  static CollectionReference<Map<String, dynamic>> _entries(String patientUid) =>
      _firestore.collection('patientProfiles').doc(patientUid).collection('careJournal');

  static DocumentReference<Map<String, dynamic>> _state(String patientUid) =>
      _firestore.collection('patientProfiles').doc(patientUid).collection('careJournalState').doc('current');

  static Future<void> addEntry({
    required String patientUid,
    required String authorUid,
    required String authorName,
    required String category,
    required String text,
    String? photoUrl,
    bool flagged = false,
    DateTime? occurredAt,
  }) {
    return _entries(patientUid).add({
      'category': category,
      'text': text,
      if (photoUrl != null) 'photoUrl': photoUrl,
      'flagged': flagged,
      'authorUid': authorUid,
      'authorName': authorName,
      'createdAt': occurredAt != null ? Timestamp.fromDate(occurredAt) : FieldValue.serverTimestamp(),
    });
  }

  static Future<void> updateEntry(String patientUid, String entryId, String text) {
    return _entries(patientUid).doc(entryId).update({
      'text': text,
      'editedAt': FieldValue.serverTimestamp(),
    });
  }

  static Future<void> deleteEntry(String patientUid, String entryId) {
    return _entries(patientUid).doc(entryId).delete();
  }

  /// `includeMetadataChanges: true` so the "pending sync" state updates in
  /// real time as writes move from local-only to server-confirmed.
  static Stream<QuerySnapshot<Map<String, dynamic>>> streamEntries(String patientUid) {
    return _entries(patientUid)
        .orderBy('createdAt', descending: true)
        .snapshots(includeMetadataChanges: true);
  }

  static Stream<Map<String, dynamic>> streamState(String patientUid) {
    return _state(patientUid).snapshots().map((snap) => snap.data() ?? const {});
  }

  static Future<void> setMood(String patientUid, String mood) {
    return _state(patientUid).set({'mood': mood}, SetOptions(merge: true));
  }

  static Future<void> setVital(String patientUid, String key, String value) {
    return _state(patientUid).set({'vitals': {key: value}}, SetOptions(merge: true));
  }

  static Future<void> setActivityDone(String patientUid, String key, bool done) {
    return _state(patientUid).set({'activities': {key: done}}, SetOptions(merge: true));
  }
}
