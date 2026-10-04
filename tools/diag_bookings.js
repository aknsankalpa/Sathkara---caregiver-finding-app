// Read-only diagnostic: summarise every bookingRequests doc so we can see
// which ones a caregiver's caregiverId query can and cannot pick up.
const admin = require('firebase-admin');
const path = require('path');

const serviceAccount = require(path.join(__dirname, 'serviceAccountKey.json'));
admin.initializeApp({ credential: admin.credential.cert(serviceAccount) });
const db = admin.firestore();

async function main() {
  const snap = await db.collection('bookingRequests').get();
  console.log('Total bookingRequests docs:', snap.size, '\n');
  for (const doc of snap.docs) {
    const d = doc.data();
    const created = d.createdAt && d.createdAt._seconds
      ? new Date(d.createdAt._seconds * 1000).toISOString()
      : '(no createdAt)';
    console.log(
      doc.id.padEnd(22),
      'status=' + String(d.status).padEnd(10),
      'patientUid=' + String(d.patientUid).padEnd(30),
      'caregiverId=' + String(d.caregiverId).padEnd(30),
      'caregiverName="' + d.caregiverName + '"',
      'isAdvanced=' + d.isAdvanced,
      created,
    );
  }
}

main().catch(err => { console.error(err); process.exit(1); });
