package com.nothing.tranix.shared.integrations;

import java.util.Map;

/** Sends a push notification to one device (real provider: FCM). */
public interface PushSender {

    /** Outcome of one send. {@link #TOKEN_GONE}: the provider says the device token no longer exists (app removed). */
    enum Result { SENT, TOKEN_GONE, FAILED }

    /** @param data payload for the app, e.g. {@code route} for deep links */
    Result send(String fcmToken, String title, String body, Map<String, String> data);
}
