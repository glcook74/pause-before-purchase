# Dopamine Delay - Mac App Store resubmission guide (Safari + Apple In-App Purchase)

Written for a beginner. Do this on your Mac, one section at a time. Each section ends with
"You know it worked when..." so you can check before moving on.

## Why we are doing this

Apple rejected the Safari version under Guideline 3.1.1 because the only way to buy Pro was a
Stripe link outside the app. The fix: on Safari, Pro is bought as an Apple subscription inside the
Mac app, and the extension asks the Mac app "is Pro active?". Chrome keeps using Stripe and licence
keys exactly as before.

Prices: you set one base price per product in App Store Connect and Apple works out every other
currency for you (GBP, EUR, AUD and so on). Nothing extra to manage.

## Before you start (10 minutes)

1. A Mac with Xcode installed from the Mac App Store (free, large download). Open it once so it
   finishes installing its extra components.
2. Your Apple Developer account signed in to Xcode: Xcode menu > Settings > Accounts > "+" >
   Apple ID.
3. Terminal open (Spotlight, type Terminal).
4. Get the latest code onto the Mac. In Terminal:

       cd ~/Desktop
       git clone -b claude/dopamine-delay-extension-XCWIH https://github.com/glcook74/pause-before-purchase.git
       cd pause-before-purchase

   If you already have the repo on the Mac, instead run inside it:

       git fetch origin
       git checkout claude/dopamine-delay-extension-XCWIH
       git pull

You know it worked when: `ls safari-app/DopamineDelay` shows six files
(StoreManager.swift, StoreView.swift, ContentView.swift, DopamineDelayApp.swift,
SafariWebExtensionHandler.swift, Configuration.storekit).

## Part 1 - Let Apple's tool build the Xcode project (15 minutes)

Apple ships a converter that turns a web extension folder into a ready-made Xcode project.
Use it rather than creating a project by hand.

1. In Terminal, from inside the `pause-before-purchase` folder:

       xcrun safari-web-extension-converter . --project-location ~/Desktop/DopamineDelayXcode --app-name "Dopamine Delay" --bundle-identifier com.kailietech.dopaminedelay --swift --macos-only --no-open

   If it asks about the `nativeMessaging` permission or anything unsupported, press Enter to
   continue. Warnings are fine, errors are not.

2. Open the result: `open ~/Desktop/DopamineDelayXcode/"Dopamine Delay"/"Dopamine Delay.xcodeproj"`

3. In Xcode's left-hand file list you will see two folders: **Dopamine Delay** (the Mac app) and
   **Dopamine Delay Extension** (the Safari extension, containing a copy of your JS files).

You know it worked when: press the Play button (top left) and a small window called
"Dopamine Delay" opens with a button to open Safari extension settings.

## Part 2 - Drop in the Swift files (10 minutes)

The converter made placeholder Swift files. Replace them with ours.

1. In Finder, open `pause-before-purchase/safari-app/DopamineDelay`.
2. In Xcode, in the **Dopamine Delay** (app) folder, delete the generated `ContentView.swift`
   and the `...App.swift` file (right-click > Delete > Move to Trash). Leave `Assets`, `Info.plist`
   and the `.entitlements` file alone.
3. Drag these four files from Finder into the **Dopamine Delay** app folder in Xcode:
   `DopamineDelayApp.swift`, `ContentView.swift`, `StoreView.swift`, `StoreManager.swift`.
   In the dialog that appears tick **Copy items if needed** and tick the **Dopamine Delay** target.
4. In the **Dopamine Delay Extension** folder, delete the generated
   `SafariWebExtensionHandler.swift` and drag ours in. This time tick the
   **Dopamine Delay Extension** target.
5. Now the important bit. Click `StoreManager.swift` in Xcode. On the right, open the File
   Inspector (the first icon in the right-hand panel, or View > Inspectors > File). Under
   **Target Membership** tick BOTH "Dopamine Delay" and "Dopamine Delay Extension".
   The extension needs StoreManager to answer "is Pro active?".
6. Drag `Configuration.storekit` into the app folder too (tick the app target).

You know it worked when: Product > Build (Cmd+B) says "Build Succeeded". If it says
"Cannot find StoreManager in scope" you missed step 5.

## Part 3 - Capabilities and the URL scheme (10 minutes)

Click the blue project icon at the very top of the file list, then pick the target in the middle
pane and open the **Signing & Capabilities** tab.

For the **Dopamine Delay** (app) target:

1. Tick **Automatically manage signing** and choose your Team.
2. Click **+ Capability** and add **In-App Purchase**.
3. Click **+ Capability** and add **App Groups**. Click "+" under it and enter
   `group.com.kailietech.dopaminedelay`.
   If Xcode refuses the `group.` prefix on macOS, use `<YOURTEAMID>.com.kailietech.dopaminedelay`
   instead (Team ID is shown next to your team name) and change `appGroupID` in
   StoreManager.swift to match.
4. Open the **Info** tab for the same target. Scroll to **URL Types**, click "+", and enter
   Identifier `com.kailietech.dopaminedelay`, URL Schemes `dopaminedelay`.
   This lets the extension's "Unlock Pro" button bring the app forward.

For the **Dopamine Delay Extension** target:

1. Same signing settings.
2. Add **App Groups** with exactly the same group name as above.
3. Note its Bundle Identifier (General tab). It should be
   `com.kailietech.dopaminedelay.Extension`. If it is different, change `NATIVE_APP_ID` in
   `background.js` and the identifier in `ContentView.swift` to match.

You know it worked when: Cmd+B still says Build Succeeded and no red signing errors show.

## Part 4 - Create the subscriptions in App Store Connect (20 minutes)

1. Go to appstoreconnect.apple.com > My Apps > Dopamine Delay.
2. In the left menu under **Monetisation**, click **Subscriptions**.
3. Create a **Subscription Group** called `Dopamine Delay Pro`.
4. Inside it, click "+" to create the first subscription:
   Reference Name `Pro Monthly`, Product ID `com.kailietech.dopaminedelay.pro.monthly`.
   Duration 1 month. Add a price: pick your base price (the earlier plan was USD 6.99,
   about GBP 5.49); Apple fills in every other country. Add an English (UK) localisation:
   display name `Dopamine Delay Pro Monthly`, description `Dark pattern alerts, full insights,
   purchase history`.
5. Repeat for `Pro Yearly`, Product ID `com.kailietech.dopaminedelay.pro.yearly`, duration
   1 year, base price USD 55.99, description ending `- save 33%`.
6. Each subscription needs a review screenshot before you can submit. Take one of the app's
   purchase screen later (Part 5) and upload it here.
7. Under the app's **App Information**, make sure the **Privacy Policy URL** points to
   https://dopaminedelay.com/privacy.html and add a **Terms of Use (EULA)** link
   (https://dopaminedelay.com/terms.html). Apple requires both visible for subscriptions.
8. Under **Agreements, Tax and Banking**, the **Paid Apps** agreement must be signed and
   banking/tax forms complete. Subscriptions will not load in the app until this is done.

The Product IDs must match StoreManager.swift and Configuration.storekit letter for letter.

You know it worked when: both subscriptions show status "Ready to Submit" (or "Missing
Metadata" only for the screenshot).

## Part 5 - Test without spending money (15 minutes)

1. In Xcode: Product > Scheme > Edit Scheme > Run > Options. Set **StoreKit Configuration** to
   `Configuration.storekit`. Close.
2. Press Play. In the app window you should see "Upgrade to Pro" with Monthly and Yearly prices.
3. Click Monthly. A fake Apple purchase sheet appears; confirm it. The window should change to
   "Dopamine Delay Pro - You have full access".
4. Click "Open Safari Extension Settings", enable the extension in Safari, allow it on the sites.
5. In Safari, open a test checkout page (for example add something to a basket on amazon.co.uk).
   The pause overlay should show 4 activities instead of 3 and no locked card.
6. In Xcode, Debug > StoreKit > Manage Transactions lets you refund the test purchase to check
   the locked state comes back.
7. Take a screenshot of the purchase screen for App Store Connect (Part 4, step 6).

Real-money sandbox test (optional but recommended): App Store Connect > Users and Access >
Sandbox > Testers > create a tester with a fresh email. On the Mac, System Settings > App Store
(or Developer, depending on macOS version) > Sandbox Account > sign in as that tester. Run the
app WITHOUT the StoreKit configuration selected and buy Pro; no card is charged.

## Part 6 - Small Business Program (5 minutes, saves you half the commission)

Apple takes 15% instead of 30% if your App Store earnings are under USD 1 million a year.
Go to developer.apple.com/app-store/small-business-program and enrol as KAIlie Tech Ltd.
Do this before the first sale.

## Part 7 - Archive, upload and reply to the reviewer (20 minutes)

1. In Xcode, click the project icon > Dopamine Delay target > General. Increase **Build**
   (for example 1 -> 2). Keep Version 1.0.0 unless you want to change it.
2. Product > Archive. When the Organiser window appears, click **Distribute App** > App Store
   Connect > Upload, accept the defaults.
3. In App Store Connect, open the rejected version, scroll to **Build** and choose the new
   upload (it can take 15 minutes to appear).
4. Under **In-App Purchases and Subscriptions** on the version page, attach both subscriptions
   so they are reviewed with this build.
5. In **App Review Information > Notes**, paste:

       This build adds Apple In-App Purchase for Dopamine Delay Pro (monthly and yearly
       auto-renewable subscriptions). All Pro upgrades in the Safari extension now open the
       container app's purchase screen, which uses StoreKit. No external purchase links are
       shown in the Safari extension. Test: open the app > Upgrade to Pro. Restore Purchases
       is available on the same screen.

6. Reply to the rejection in Resolution Centre with one sentence saying the new build addresses
   3.1.1 by adding IAP, then click **Submit for Review**.

## If something goes wrong

- "No products found" / prices never load: Paid Apps agreement not signed, Product IDs do not
  match, or subscriptions not yet saved in App Store Connect. With the StoreKit configuration
  selected in the scheme this should always work, so test that first.
- "Unlock Pro" does nothing in Safari: check Safari > Settings > Extensions shows the extension
  enabled, and that `NATIVE_APP_ID` in background.js matches the extension bundle identifier.
  Safari > Develop > Web Extension Background Content > Dopamine Delay shows console errors.
- Build error mentioning App Groups or provisioning: the group name must be identical in both
  targets and in StoreManager.swift.
- Chrome users now see "Communicate with cooperating native applications" at install. That
  comes from the `nativeMessaging` permission Safari needs. If it bothers you later, keep a
  Safari-only copy of manifest.json inside the Xcode project and remove the permission from the
  Chrome one.
