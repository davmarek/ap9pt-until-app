# Until

Until is an iOS app for tracking birthdays and namedays. It shows how many days remain until each upcoming event and sends a notification on the day itself.

This is a school project built with SwiftUI and SwiftData.

## Features

- Track birthdays and namedays
- Countdown to each event in days
- Today section highlighting events happening right now
- Per-event optional phone number and note
- Nameday lookup from a bundled list
- Filter events by type (birthdays or namedays)
- Daily notifications at a configurable time, separately for birthdays and namedays
- Light, dark, and system appearance themes

## Requirements

- Xcode 15 or later
- iOS 17 or later

## Running the app

Open `Until.xcodeproj` in Xcode, select a simulator or connected device, and press Run.

## Project structure

```
Until/
  Models/         Event and AppTheme data models (SwiftData)
  Views/          SwiftUI views
  Helpers/        DateUtils and NotificationManager
  Resources/      Bundled namedays JSON
```
