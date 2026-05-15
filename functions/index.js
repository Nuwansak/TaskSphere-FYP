const admin = require('firebase-admin');
const { onDocumentCreated, onDocumentUpdated } = require('firebase-functions/v2/firestore');

admin.initializeApp();
const db = admin.firestore();

async function getUserTokens(userId) {
  const snap = await db.collection('users').doc(userId).collection('fcmTokens').get();
  return snap.docs.map((d) => d.id).filter(Boolean);
}

async function sendNotificationToUser(userId, title, body, data = {}) {
  const tokens = await getUserTokens(userId);
  if (!tokens.length) return;

  await admin.messaging().sendEachForMulticast({
    tokens,
    notification: { title, body },
    data: Object.fromEntries(
      Object.entries(data).map(([k, v]) => [k, String(v)])
    ),
  });
}

exports.onBookingCreatedNotify = onDocumentCreated('bookings/{bookingId}', async (event) => {
  const booking = event.data?.data();
  if (!booking) return;

  const bookingId = event.params.bookingId;

  if (booking.providerId) {
    await sendNotificationToUser(
      booking.providerId,
      'New booking request',
      'A customer requested your service.',
      { bookingId, type: 'booking_created' }
    );
  }

  if (booking.customerId) {
    await sendNotificationToUser(
      booking.customerId,
      'Booking created',
      'Your booking request has been sent to the worker.',
      { bookingId, type: 'booking_created_confirmation' }
    );
  }
});

exports.onBookingStatusUpdatedNotify = onDocumentUpdated('bookings/{bookingId}', async (event) => {
  const before = event.data?.before?.data();
  const after = event.data?.after?.data();
  if (!before || !after) return;

  if (before.status === after.status) return;

  const bookingId = event.params.bookingId;
  const status = after.status;

  if (status === 'accepted') {
    await sendNotificationToUser(
      after.customerId,
      'Booking accepted',
      'Your booking was accepted by the worker.',
      { bookingId, type: 'booking_accepted' }
    );
  }

  if (status === 'completed') {
    await sendNotificationToUser(
      after.customerId,
      'Booking completed',
      'Your booking has been marked as completed.',
      { bookingId, type: 'booking_completed' }
    );
  }

  if (status === 'cancelled') {
    await sendNotificationToUser(
      after.customerId,
      'Booking cancelled',
      'The booking was cancelled.',
      { bookingId, type: 'booking_cancelled' }
    );
  }
});

exports.onVerificationUpdatedNotify = onDocumentUpdated('verifications/{userId}', async (event) => {
  const before = event.data?.before?.data();
  const after = event.data?.after?.data();
  if (!before || !after) return;

  if (before.status === after.status) return;

  const status = after.status;
  const userId = event.params.userId;

  if (status === 'verified') {
    await sendNotificationToUser(
      userId,
      'Account Verified',
      'Your document has been approved. You can now access all features!',
      { type: 'verification_success' }
    );
  } else if (status === 'rejected') {
    await sendNotificationToUser(
      userId,
      'Verification Rejected',
      'Your document was rejected. Please check the requirements and try again.',
      { type: 'verification_failure' }
    );
  }
});
