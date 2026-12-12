package com.mesflit.tide;

import android.app.Activity;
import com.google.android.gms.ads.*;
import com.google.android.gms.ads.rewarded.*;
import com.google.android.ump.*;
import java.util.concurrent.atomic.AtomicInteger;

public final class TideAds {
    private static final AtomicInteger earned = new AtomicInteger();
    private static volatile boolean ready, privacy;
    private static RewardedAd ad;
    private static boolean loading, initialized;

    public static void begin(Activity a) {
        a.runOnUiThread(() -> {
            ConsentInformation info = UserMessagingPlatform.getConsentInformation(a);
            info.requestConsentInfoUpdate(a, new ConsentRequestParameters.Builder().build(),
                () -> UserMessagingPlatform.loadAndShowConsentFormIfRequired(a, error -> prepare(a)),
                error -> prepare(a));
        });
    }
    private static void prepare(Activity a) {
        ConsentInformation info = UserMessagingPlatform.getConsentInformation(a);
        privacy = info.getPrivacyOptionsRequirementStatus() ==
                ConsentInformation.PrivacyOptionsRequirementStatus.REQUIRED;
        if (!info.canRequestAds() || loading || ad != null || a.isFinishing()) return;
        loading = true;
        if (!initialized) {
            initialized = true;
            MobileAds.initialize(a, status -> a.runOnUiThread(() -> load(a)));
        } else load(a);
    }
    private static void load(Activity a) {
        if (!UserMessagingPlatform.getConsentInformation(a).canRequestAds()) {
            loading = false;
            return;
        }
        RewardedAd.load(a, "UNIT_ID", new AdRequest.Builder().build(),
            new RewardedAdLoadCallback() {
                @Override public void onAdFailedToLoad(LoadAdError e) { loading = false; }
                @Override public void onAdLoaded(RewardedAd next) {
                    loading = false;
                    ad = next;
                    ready = true;
                }
            });
    }
    public static boolean available() { return ready; }
    public static boolean privacyRequired() { return privacy; }
    public static int collectReward() { return earned.getAndSet(0); }
    public static void retry(Activity a) { a.runOnUiThread(() -> prepare(a)); }
    public static void settings(Activity a) {
        a.runOnUiThread(() -> {
            ad = null;
            ready = false;
            UserMessagingPlatform.showPrivacyOptionsForm(a, error -> prepare(a));
        });
    }
    public static void show(Activity a, int reward) {
        a.runOnUiThread(() -> {
            if (!ready || ad == null || !UserMessagingPlatform.getConsentInformation(a).canRequestAds()) return;
            RewardedAd current = ad;
            ready = false;
            ad = null;
            current.setFullScreenContentCallback(new FullScreenContentCallback() {
                @Override public void onAdDismissedFullScreenContent() { prepare(a); }
                @Override public void onAdFailedToShowFullScreenContent(AdError e) { prepare(a); }
            });
            current.show(a, item -> earned.addAndGet(reward));
        });
    }
}
