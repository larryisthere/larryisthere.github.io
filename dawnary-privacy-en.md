# Dawnary - Privacy Policy

<script defer src="https://stats.zhoubian.com/script.js" data-website-id="7db62e00-6ce8-458f-ba50-d8bc3babf824" data-domains="zhxl.me,dawnary.zhoubian.com"></script>
<script src="/assets/theme.js?v=20260905-2"></script>
<link rel="stylesheet" href="/assets/theme.css?v=20260905-2" />

> Website visit analytics are described in the [Website Privacy Notice](/privacy/en/). No diary content or app data is collected.

**Effective Date:** January 23, 2025  
**Last Updated:** December 13, 2026

## Overview

Dawnary ("we," "our," or "this app") is a mobile application focused on personal diary recording. We take your privacy seriously, and this privacy policy details how we collect, use, store, and protect your information.

## Information Collection and Use

### Data Processor Information

**Data Processor:**
- **Developer Name:** larryisthere
- **Contact:** larryisthere@gmail.com
- **App Identifier:** com.larryisthere.diary

### Information We Collect

**Locally Stored Data:**
- Diary content you create (including text and images)
- Creation and editing timestamps of diary entries
- Application usage preferences
- **Location & Weather Metadata (Sensitive Personal Information, Optional):** If you enable Location & Weather and choose to insert location and/or weather into diary entries, we may store the city name, weather data, and the coordinates needed to restore this context in diary metadata. We collect this data only with your explicit consent and use it solely to add context to your diary entries.

- **Sync origin identifier:** The app creates a random identifier and stores it locally in secure storage to distinguish sync origins and handle conflicts. New identifiers are no longer generated from IDFV or systemGUID. Locally stored identifiers from older versions may be retained as compatibility hints for pending work. Keychain retention on the same device may let an identifier survive reinstallation; uninstalling is not guaranteed to remove it.

### Information We Do Not Collect

- Personal identification information (name, email, phone number, etc.)
- Precise location information for advertising, analytics, profiling, or sharing with third parties
- Network activity data
- Any other personal data

### Anonymous Usage Statistics

To learn whether Dawnary is useful enough for people to keep using it, the app sends a few anonymous counts to Dawnary's own server, located in mainland China and running the open-source Umami. It is on by default. You can turn it off at any time in Me ▸ Data & Backup ▸ Anonymous Usage Stats; nothing is recorded or sent once it is off.

- **When:** at most once a day for each of these: opening the app, opening the membership page, tapping a purchase button, tapping Redeem Code
- **What each record contains:** platform (iOS or macOS), app version, the day the app was installed (or "existing" for installs from before this feature), and the number of days since then. The daily record also contains how many of the previous 7 days have a diary entry (a number from 0 to 7) and the membership state (trial, earned, paid or ended), plus whether it is the first use on day 1, in days 7–13 or in days 30–43 after installation. A purchase tap also records which product
- **Not included:** diary content, titles, tags, word counts, photos, locations, device or advertising identifiers, your Apple Account, name or contact details
- **IP address:** the server passes each record on without your IP address and keeps no access log for it, so records are not linked to you
- **Retention and use:** records are kept for up to 13 months and used only to improve Dawnary. They are not shared, sold, or used for advertising or tracking
- The app does not report purchases themselves; sales figures come from App Store Connect

### Data Storage Methods

**Local Storage:**
- All diary content is stored locally on your device by default
- We do not upload your data to any third-party servers
- We do not access, read, or transmit your diary content
- Data is not shared with third parties

**iCloud Backup (Optional):**
- Newly uploaded diary records include the random sync origin identifier. It is written to your private CloudKit database only when sync is enabled, not to a Dawnary developer server. Older records may still contain legacy device identifiers; this upgrade does not rewrite or delete them in bulk.
- If you enable iCloud sync, your diary data will be synced across your devices through Apple's iCloud service
- iCloud backup uses your Apple ID, and data is stored on Apple's iCloud servers
- If Location & Weather is enabled, related diary metadata may include city names, weather data, and the coordinates needed to restore that context; this metadata syncs only to your private iCloud database
- Earlier versions may have stored data from the retired AI Companion feature in your private iCloud database. The current version no longer uses, displays, generates, or writes new records of those types. Existing records remain in your iCloud account until you remove Dawnary's iCloud data
- **Data Storage Location:** iCloud data may be stored on servers located outside your country/region, which may involve cross-border data transfer
- **Cross-Border Transfer Notice:** If you use iCloud backup, your data may be transferred to Apple's servers located outside your country/region. This data transfer is managed by Apple Inc. and is subject to Apple's privacy policy and terms of service. You can disable iCloud backup at any time in settings to stop cross-border data transfer
- iCloud data is protected by Apple's privacy policy and terms of service

**Live Mirror (macOS, iOS, and iPadOS, Optional):**
- When you choose a save location and enable Live Mirror, Dawnary creates or reuses a `Dawnary` subfolder there, then manages its complete contents as a projection of the diaries currently available in the app
- Files inside that `Dawnary` subfolder may be overwritten or deleted at any time. Do not store personal files there; keep them outside the managed subfolder
- A non-empty `Dawnary` subfolder is reused directly. Dawnary creates, replaces, or removes individual files as needed to match the app's current state
- Private diaries are excluded by default. Including them requires system identity verification; turning that authorization off removes their mirrored Markdown and images during the next update
- The folder may be managed by iCloud Drive, Dropbox, or another file service you choose. Storage, syncing, and access by other apps depend on your folder choice and the settings of those services
- You may disable Live Mirror at any time. Dawnary will stop updating the folder, while files already written remain under your control
- When you change the save location, Dawnary first completes an update at the new location and then asks whether to remove the previous `Dawnary` subfolder. If you choose removal, Dawnary attempts it immediately; if it fails, you are asked to handle the previous folder manually
- If Dawnary exits while that question or removal is in progress, the previous folder remains. Dawnary does not retain or restore a background removal task

### Purpose of Data Use

We use locally stored data only for:
- Providing diary recording and editing functionality
- Displaying your diary list
- Saving your application preferences
- Recording location and weather metadata (if enabled): Inserting city and/or weather into diary entries and restoring that context later
- Generating share images: Converting diary content to image format for download or sharing

## Permission Usage

This app may require the following permissions, all of which are optional:

**Photo Library Permission:**
- Purpose: Allow you to select images from your photo library to insert into diary entries, or save shared images to your photo library
- Usage: Only used when you actively choose images or save images
- Data Collection: We do not collect or upload your photo library content

**Camera Permission:**
- Purpose: Allow you to take photos and insert them into diary entries
- Usage: Only used when you actively use the camera feature
- Data Collection: We do not collect or upload photos you take

**Location Permission (Sensitive Personal Information):**
- Purpose: Add your current city and optional weather to diary entries, and restore that context later
- Necessity: Location information helps enhance diary context, but this feature is completely optional and does not affect core app functionality
- Usage: Only used when you explicitly grant location access and enable the corresponding insertion options in settings
- Data Collection: We may store city names, weather data, and the coordinates needed to restore this context in diary metadata
- Data Storage: This metadata is stored locally on your device and, if iCloud sync is enabled, in your private iCloud database. It is not uploaded to our own servers
- Control: You can disable future insertion of location and weather in settings, revoke location access in system settings, and disable iCloud sync at any time

All permissions can be revoked at any time in system settings.

## Data Security

### Security Measures
- All data is stored locally on your device by default
- We do not collect or transmit any sensitive information to third-party servers
- The app's core functionality is completely offline and does not require network connectivity
- Data is not shared with any third parties (except through optional iCloud synchronization between your devices)
- iCloud data is protected by Apple's encryption and security measures

### Data Control
- You can delete the app at any time to remove all data
- You can delete specific diary entries through the app's delete functionality
- You have complete control over your data

## Third-Party Services

**Apple Services:**
- **iCloud (Optional):** This app optionally uses Apple's iCloud service for data backup and synchronization. iCloud service is subject to Apple's privacy policy and terms of service. You can disable iCloud sync at any time in settings.
- **Apple WeatherKit (Optional):** If you enable weather insertion, the app calls the Apple WeatherKit API to fetch weather data. WeatherKit receives your GPS coordinates to return weather for your location; this is subject to Apple's privacy policy. We may store the returned weather data and the coordinates needed to restore this context in diary metadata. You can disable future weather insertion at any time in settings.

**No Other Third-Party Services:**
- This app does not integrate any third-party analytics services
- Does not contain advertising services
- Does not use any external data collection tools
- Does not connect to any cloud services or third-party servers other than Apple iCloud, Apple WeatherKit and Dawnary's own servers (font downloads and the anonymous usage statistics above)

## Children's Privacy

This app is suitable for users of all ages. Since we do not collect any personal identification information, there are no children's privacy concerns.

## Data Retention

- Your diary data will be retained on your device until you actively delete it
- If iCloud backup is enabled, data will also be retained in your iCloud account until you actively delete it
- Deleting the app will remove all related data on your device, but will not automatically delete data in iCloud (you need to manually delete it in iCloud settings)
- We do not retain any copies of your data

## Your Rights

You have the following rights:

**Right to Access:**
- Access all data stored locally on your device
- Understand how we collect and process your personal information

**Right to Delete:**
- Delete any or all diary content
- Delete diary entries that contain location and weather metadata, or remove synced diary data from your iCloud account
- Completely uninstall the app to remove all data on your device

**Right to Withdraw Consent:**
- Disable future location and weather insertion in settings at any time to withdraw consent for further location information collection
- Disable iCloud sync in settings at any time to withdraw consent for cross-border data transfer

**Right to Rectification:**
- Edit and correct your diary content at any time

**Other Rights:**
- Understand how we handle your data (this policy provides detailed information)
- Provide feedback or suggestions regarding personal information processing activities

**How to Exercise Your Rights:**
- You can exercise the above rights through the app's settings
- For assistance, please contact us at larryisthere@gmail.com

## Policy Changes

If we make significant changes to this privacy policy, we will:
- Update the "Last Updated" date in this policy
- Notify you of policy changes within the app
- Continue to protect your privacy rights

## Contact Us

If you have any questions or suggestions about this privacy policy, please contact us at:

**Developer:** larryisthere  
**Email:** larryisthere@gmail.com  
**Bundle ID:** com.larryisthere.diary

## Legal Notice

**Applicable Laws:**
- This privacy policy applies to users worldwide
- This policy complies with applicable privacy laws and regulations, including but not limited to GDPR (for EU users), CCPA (for California users), and PIPL (for China users)

**Consent and Authorization:**
- By using this app, you agree to be bound by this privacy policy
- For sensitive personal information (such as location information), we will process it only with your explicit consent
- You have the right to withdraw your consent at any time. Withdrawal of consent does not affect the lawfulness of processing based on consent before its withdrawal

**Policy Updates:**
- This policy may be updated in accordance with applicable laws
- For significant changes, we will notify you within the app and update the "Last Updated" date

---

**Important Notice:** Dawnary's core functionality is completely offline, and all your data is securely stored on your device by default. If you enable iCloud Sync, diary data is synced across your devices through Apple's iCloud service. Optional location and weather metadata is collected only with your explicit consent, and we do not upload your data to our own third-party servers.
