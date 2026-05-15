/*
  Firestore seed script
  Usage:
    1) Put service account key at: ./serviceAccountKey.json
    2) npm install
    3) npm run seed:firestore
*/

const admin = require('firebase-admin');
const path = require('path');

const serviceAccountPath = path.join(__dirname, 'serviceAccountKey.json');
const serviceAccount = require(serviceAccountPath);

admin.initializeApp({
  credential: admin.credential.cert(serviceAccount),
});

const db = admin.firestore();

const users = [
  {
    id: 'customer_001',
    name: 'Ayesha Fernando',
    email: 'customer1@tasksphere.app',
    phone: '+94770000001',
    role: 'customer',
    isVerified: false,
  },
  {
    id: 'worker_001',
    name: 'Nuwan Perera',
    email: 'worker1@tasksphere.app',
    phone: '+94770000002',
    role: 'service_provider',
    isVerified: true,
  },
  {
    id: 'worker_002',
    name: 'Chamindi Silva',
    email: 'worker2@tasksphere.app',
    phone: '+94770000003',
    role: 'service_provider',
    isVerified: true,
  },
];

const providers = [
  {
    id: 'provider_001',
    workerUserId: 'worker_001',
    name: 'Nuwan Perera',
    category: 'Plumbing',
    rating: 4.8,
    reviewCount: 156,
    hourlyRate: 2500,
    location: 'Colombo',
    isVerified: true,
    bio: 'Experienced home plumbing specialist.',
    skills: ['Leak fixing', 'Pipe replacement'],
  },
  {
    id: 'provider_002',
    workerUserId: 'worker_002',
    name: 'Chamindi Silva',
    category: 'Home Care',
    rating: 4.7,
    reviewCount: 84,
    hourlyRate: 1800,
    location: 'Kandy',
    isVerified: true,
    bio: 'Trusted home care professional.',
    skills: ['Elder care', 'House support'],
  },
  {
    id: 'provider_003',
    workerUserId: 'worker_001',
    name: 'Rohan Dissanayake',
    category: 'Technician',
    rating: 4.6,
    reviewCount: 62,
    hourlyRate: 3000,
    location: 'Galle',
    isVerified: true,
    bio: 'Electrical and appliance technician.',
    skills: ['Electrical repair', 'Appliance setup'],
  },
];

const bookings = [
  {
    id: 'booking_001',
    customerId: 'customer_001',
    providerId: 'worker_001',
    scheduledAt: new Date(Date.now() + 24 * 60 * 60 * 1000).toISOString(),
    notes: 'Kitchen sink leakage issue.',
    status: 'pending',
    totalAmount: 2500,
  },
];

const verifications = [
  {
    id: 'verification_001',
    workerId: 'worker_001',
    certificateId: 'CERT-2026-001',
    status: 'verified',
    moderationStatus: 'approved',
    message: 'Certificate verified successfully.',
    filePath: 'verifications/worker_001/verification_001/certificate.pdf',
    fileUrl: null,
    submittedAt: new Date().toISOString(),
    moderation: {
      reviewStatus: 'approved',
      reviewedBy: 'admin_001',
      reviewedAt: new Date().toISOString(),
      reason: null,
    },
  },
  {
    id: 'verification_002',
    workerId: 'worker_002',
    certificateId: 'CERT-2026-002',
    status: 'pending',
    moderationStatus: 'pending',
    message: 'Certificate under review.',
    filePath: 'verifications/worker_002/verification_002/certificate.pdf',
    fileUrl: null,
    submittedAt: new Date().toISOString(),
    moderation: {
      reviewStatus: 'pending',
      reviewedBy: null,
      reviewedAt: null,
      reason: null,
    },
  },
];

async function seedCollection(collectionName, docs) {
  const batch = db.batch();
  for (const doc of docs) {
    const ref = db.collection(collectionName).doc(doc.id);
    batch.set(
      ref,
      {
        ...doc,
        updatedAt: admin.firestore.FieldValue.serverTimestamp(),
        createdAt: doc.createdAt || admin.firestore.FieldValue.serverTimestamp(),
      },
      { merge: true },
    );
  }
  await batch.commit();
  console.log(`Seeded ${docs.length} documents into ${collectionName}`);
}

async function seed() {
  await seedCollection('users', users);
  await seedCollection('service_providers', providers);
  await seedCollection('bookings', bookings);
  await seedCollection('verifications', verifications);
  console.log('Firestore seed completed successfully.');
}

seed().catch((error) => {
  console.error('Seed failed:', error);
  process.exit(1);
});
