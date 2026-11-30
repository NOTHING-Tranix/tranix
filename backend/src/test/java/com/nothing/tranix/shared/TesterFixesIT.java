package com.nothing.tranix.shared;

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import java.time.YearMonth;
import java.time.ZoneId;
import java.util.List;
import java.util.Map;
import java.util.UUID;

import com.nothing.tranix.IntegrationTest;
import com.nothing.tranix.TestApi;
import com.nothing.tranix.TripFixtures;
import com.nothing.tranix.engagement.api.Notifier;
import com.nothing.tranix.shared.integrations.fake.FakePushSender;
import com.nothing.tranix.shared.types.NotificationTab;

import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.context.annotation.Import;
import org.springframework.jdbc.core.JdbcTemplate;

/** B-1620 … B-1623: findings of the friends' testing on 2026-11-30. */
@IntegrationTest
@Import({TestApi.class, TripFixtures.class})
class TesterFixesIT {

    @Autowired
    TestApi api;

    @Autowired
    TripFixtures trips;

    @Autowired
    JdbcTemplate jdbc;

    @Autowired
    Notifier notifier;

    @Autowired
    FakePushSender push;

    /** B-1620: a device token the push provider reports as gone (app uninstalled) is forgotten; others stay. */
    @Test
    void deadDeviceTokenIsRemovedAfterAFailedPush() throws Exception {
        TestApi.Session d = api.verified("DRIVER");
        String dead = "gone-" + d.mobile();
        String alive = "alive-" + d.mobile();
        api.send("/api/v1/me/devices", Map.of("fcmToken", dead, "platform", "ANDROID"), d).andExpect(status().isNoContent());
        api.send("/api/v1/me/devices", Map.of("fcmToken", alive, "platform", "ANDROID"), d).andExpect(status().isNoContent());
        push.markGone(dead);

        notifier.notify(d.userId(), NotificationTab.TRIPS, "NEW_SUGGESTION",
                Map.of("pickup", "Chennai", "drop", "Vellore", "amount", "5000"), "/driver/suggestions");

        List<String> tokens = jdbc.queryForList("select fcm_token from identity_device where user_id = ?", String.class, d.userId());
        assertThat(tokens).containsExactly(alive);
        assertThat(push.sent()).anyMatch(p -> p.fcmToken().equals(alive));
    }

    /** B-1621: a verified user's replaced document shows up for the admin; the account stays VERIFIED. */
    @Test
    void replacedDocumentOfAVerifiedUserIsInTheAdminQueue() throws Exception {
        TestApi.Session lp = api.verified("LOAD_PROVIDER");
        TestApi.Session admin = api.admin();
        api.send("/api/v1/me/documents", Map.of("type", "PHOTO", "fileIds", List.of(api.uploadPng(lp))), lp)
                .andExpect(status().isOk());

        api.get("/api/v1/admin/verifications?tab=IDENTITY", admin)
                .andExpect(status().isOk())
                .andExpect(jsonPath("$[?(@.userId == '" + lp.userId() + "')].documents[0].status").value("PENDING"));
        assertThat(jdbc.queryForObject("select verification_status from identity_user where id = ?", String.class, lp.userId()))
                .isEqualTo("VERIFIED");
    }

    /** B-1622: the driving-licence document number uses the same format check as the driver profile. */
    @Test
    void drivingLicenceNumberIsChecked() throws Exception {
        TestApi.Session d = api.signUp("DRIVER");
        String until = java.time.LocalDate.now().plusYears(5).toString();
        api.send("/api/v1/me/documents", Map.of("type", "DRIVING_LICENCE", "fileIds", List.of(api.uploadPng(d)),
                "number", "XXXXXXBSKL", "expiresOn", until), d)
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.fields[0].field").value("number"));
        api.send("/api/v1/me/documents", Map.of("type", "DRIVING_LICENCE", "fileIds", List.of(api.uploadPng(d)),
                "number", "TN01 20150001234", "expiresOn", until), d)
                .andExpect(status().isOk());
    }

    /** B-1623: a trip delivered this month is in this month's history even when its planned pickup is next month. */
    @Test
    void historyUsesTheDeliveryMonthNotThePlannedPickup() throws Exception {
        TripFixtures.Trip t = trips.accepted("LOAD_PROVIDER", "SHIPPER", null);
        trips.deliver(t);
        jdbc.update("update loads_load set pickup_window_start = pickup_window_start + interval '45 days', "
                + "pickup_window_end = pickup_window_end + interval '45 days' where id = ?", UUID.fromString(t.loadId()));

        YearMonth now = YearMonth.now(ZoneId.of("Asia/Kolkata"));
        api.get("/api/v1/driver/history?month=" + now, t.driver())
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.items[?(@.id == '" + t.loadId() + "')]").isNotEmpty());
        api.get("/api/v1/driver/history?month=" + now.plusMonths(2), t.driver())
                .andExpect(jsonPath("$.items[?(@.id == '" + t.loadId() + "')]").isEmpty());
    }
}
