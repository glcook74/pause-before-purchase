# Dopamine Delay — Safari + StoreKit IAP Setup Guide

This guide walks you through creating the Xcode project, adding In-App Purchase,
and resubmitting to the Mac App Store.

## Overview

Apple rejected the app because Pro features are only purchasable via Stripe
(Guideline 3.1.1). We need to add Apple In-App Purchase alongside Stripe.

**What this adds:**
- StoreKit 2 subscription management (monthly $6.99 + yearly $55.99)
- Native purchase UI in the container app
- JS bridge so the extension checks IAP status via native messaging
- Apple handles all currency conversions automatically

## Step-by-step

### 1. Create the Xcode project (if not already done)

1. Open Xcode → File → New → Project
2. Choose **Safari Extension App** (under macOS tab)
3. Settings:
   - Product Name: **Dopamine Delay**
   - Team: **KailieTech Ltd**
   - Organization Identifier: **com.kailietech**
   - Bundle Identifier: **com.kailietech.dopaminedelay**
   - Language: **Swift**
   - Interface: **SwiftUI**
4. Save the project

### 2. Copy the extension files

Copy all files from the repo root into the Extension folder that Xcode created:
- `manifest.json`
- `background.js`
- `content.js`
- `overlay.css`, `overlay.html`
- `popup.html`, `popup.js`, `popup.css`, `popup-auth.js`
- `onboarding.html`, `onboarding.js`
- `supabase.js`, `supabase-config.js`
- `lib/` folder (storage.js, alternatives.js, keys.js, browser-polyfill.js, pro-status.js)
- `icons/` folder

### 3. Add the Swift files

Copy these files from `safari-app/DopamineDelay/` into the main app target in Xcode:
- `DopamineDelayApp.swift` (replace the generated App file)
- `ContentView.swift` (replace the generated ContentView)
- `StoreManager.swift`
- `StoreView.swift`
- `SafariWebExtensionHandler.swift` (replace the generated handler)

### 4. Add StoreKit configuration

1. Copy `Configuration.storekit` into the project
2. In Xcode: Edit Scheme → Run → Options → StoreKit Configuration → select `Configuration.storekit`
3. This lets you test purchases locally without an App Store Connect setup

### 5. Configure capabilities and entitlements

In Xcode, select the main app target → Signing & Capabilities:

1. Click **+ Capability** → add **In-App Purchase**
2. Click **+ Capability** → add **App Groups**
   - Add group: `group.com.kailietech.dopaminedelay`
3. Do the same for the Extension target (App Groups only)

### 6. Set up App Store Connect

1. Go to [App Store Connect](https://appstoreconnect.apple.com)
2. Navigate to your app → Subscriptions
3. Create a **Subscription Group** called "Dopamine Delay Pro"
4. Add two subscriptions:

   **Monthly:**
   - Reference Name: Pro Monthly
   - Product ID: `com.kailietech.dopaminedelay.pro.monthly`
   - Duration: 1 Month
   - Price: Tier 5 ($6.99 USD — Apple auto-converts to £5.99 GBP, €6.99 EUR, etc.)
   - Display Name: "Dopamine Delay Pro"
   - Description: "Dark pattern alerts, full behaviour insights, and purchase history"

   **Yearly:**
   - Reference Name: Pro Yearly
   - Product ID: `com.kailietech.dopaminedelay.pro.yearly`
   - Duration: 1 Year
   - Price: Tier 37 ($55.99 USD — Apple auto-converts to all currencies)
   - Display Name: "Dopamine Delay Pro (Yearly)"
   - Description: "Save 33% — dark pattern alerts, full behaviour insights, and purchase history"

5. Add a screenshot of the purchase screen for App Review

### 7. Apple Small Business Program

Since KailieTech is under $1M revenue, enrol in the
[App Store Small Business Program](https://developer.apple.com/app-store/small-business-program/).
This reduces Apple's commission from 30% to **15%**.

### 8. Test with StoreKit sandbox

1. Build and run the app in Xcode
2. The StoreKit configuration file simulates purchases locally
3. Test: purchase monthly, purchase yearly, restore purchases
4. Verify the extension overlay shows Pro features after purchase
5. Test cancellation flow

### 9. Update App Store submission notes

In App Store Connect → App Review Information, add a note:

> "Dopamine Delay Pro is available as an In-App Purchase subscription
> (monthly or yearly). The purchase flow is accessible from the main
> app window. Users who previously purchased via our website can also
> enter their licence key in the extension popup."

### 10. Bump version and resubmit

1. In Xcode: change version to **1.0** and build to **(3)** or higher
2. Archive → Distribute App → App Store Connect
3. In App Store Connect, submit for review

## Currency handling

Apple automatically generates localised prices for every territory.
You set one base USD price, and Apple converts to GBP, EUR, AUD, CAD, etc.
You don't need separate currency handling — Apple does it all.

## How it works (technical flow)

```
User taps "Unlock Pro" in overlay/popup
         │
    ┌────┴─────┐
    │  Safari?  │
    └────┬─────┘
     Yes │         No (Chrome)
         ▼              ▼
  Native message    Opens popup settings
  → StoreManager    → Licence key input
  → StoreKit 2      → DDKeys.isValid()
  → Apple IAP       → Stripe (web)
         │              │
         ▼              ▼
  dd_pro = true    dd_pro = true
  in storage       in storage
         │              │
         └──────┬───────┘
                ▼
    DDProStatus.isPro() → true
    Extension shows Pro features
```

## Files reference

| File | Purpose |
|------|---------|
| `StoreManager.swift` | StoreKit 2 subscription lifecycle |
| `StoreView.swift` | SwiftUI purchase UI |
| `ContentView.swift` | Main app window with extension status + Pro |
| `DopamineDelayApp.swift` | App entry point |
| `SafariWebExtensionHandler.swift` | Native messaging bridge |
| `Configuration.storekit` | Local testing config |
| `lib/pro-status.js` | JS module checking Pro from keys, IAP, or cache |
