const functions = require("firebase-functions");
const admin = require("firebase-admin");

admin.initializeApp();

exports.sendBookingNotification = functions.firestore
  .document("bookings/{bookingId}")
  .onCreate(async (snapshot, context) => {
    const booking = snapshot.data();
    const agentId = booking.agentId;
    const bookingId = context.params.bookingId;

    if (!agentId) {
      console.log(`[${bookingId}] No agentId on booking – skipping notification.`);
      return null;
    }

    console.log(`[${bookingId}] New booking for agentId: ${agentId}. Looking up FCM token...`);

    try {
      let fcmToken = null;

      // ── Primary lookup: agent's Firestore UID == agentId ──────────────────
      const directDoc = await admin.firestore().collection("users").doc(agentId).get();
      if (directDoc.exists) {
        fcmToken = directDoc.data().fcmToken || null;
        console.log(`[${bookingId}] Found user doc via direct UID lookup. FCM token present: ${!!fcmToken}`);
      }

      // ── Fallback lookup: query by a stored 'agentId' field ─────────────────
      // (handles cases where the agentId field differs from the Firebase Auth UID)
      if (!fcmToken) {
        console.log(`[${bookingId}] Direct lookup failed or had no token. Trying field query...`);
        const querySnap = await admin
          .firestore()
          .collection("users")
          .where("agentId", "==", agentId)
          .limit(1)
          .get();

        if (!querySnap.empty) {
          const userData = querySnap.docs[0].data();
          fcmToken = userData.fcmToken || null;
          console.log(`[${bookingId}] Found user doc via agentId field. FCM token present: ${!!fcmToken}`);
        }
      }

      if (!fcmToken) {
        console.log(`[${bookingId}] No FCM token found for agent "${agentId}". The agent may not be logged in on any device.`);
        return null;
      }

      // ── Send the notification ────────────────────────────────────────────
      const message = {
        notification: {
          title: "New Booking Request!",
          body: `You have a new viewing request for "${booking.propertyTitle || "your property"}".`,
        },
        data: {
          bookingId: bookingId,
          propertyId: booking.propertyId || "",
          type: "new_booking",
          click_action: "FLUTTER_NOTIFICATION_CLICK",
        },
        token: fcmToken,
      };

      const response = await admin.messaging().send(message);
      console.log(`[${bookingId}] Notification sent successfully. Response: ${response}`);
    } catch (error) {
      console.error(`[${bookingId}] Error sending booking notification:`, error);
    }

    return null;
  });
