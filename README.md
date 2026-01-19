# JimpitanKu

A simple Flutter application for tracking daily money collection (jimpitan) from multiple houses with Firebase backend.

## Features

- **House-Based Input Collection** - Multiple inputs per day, all contributing to daily total
- **End Day Functionality** - Automatic at midnight + manual option
- **Data Aggregation** - Daily summaries automatically move to monthly totals
- **Edit/Delete** - Modify or remove income entries
- **Export Data** - Both CSV and PDF formats with date range filtering
- **Dark Mode** - Toggleable theme with persistence
- **Income Statistics** - Both monthly and daily with charts and visualizations
- **Backup/Restore** - Create and restore data backups
- **Offline Mode** - Works without internet, syncs when connection restored
- **Data Synchronization** - Bidirectional sync between local and remote storage

## Tech Stack

- **Frontend:** Flutter
- **Backend:** Firebase Cloud Firestore
- **Local Storage:** Hive
- **Charts:** fl_chart
- **Export:** pdf, csv, share_plus

## Project Structure

```
lib/
├── main.dart                      # App entry point
├── models/
│   ├── income_entry.dart          # Income entry data model
│   ├── daily_summary.dart         # Daily summary data model
│   ├── monthly_summary.dart       # Monthly summary data model
│   └── backup_metadata.dart       # Backup metadata model
├── services/
│   ├── firestore_service.dart     # Firebase operations
│   ├── hive_service.dart          # Local storage operations
│   └── sync_service.dart          # Data synchronization (to be implemented)
├── screens/
│   ├── home_screen.dart           # Main dashboard (placeholder)
│   ├── history_screen.dart        # Income history list (to be implemented)
│   ├── income_input_screen.dart   # Add income form (to be implemented)
│   ├── edit_income_screen.dart    # Edit income form (to be implemented)
│   ├── statistics_screen.dart     # Statistics and charts (to be implemented)
│   └── backup_restore_screen.dart # Backup/restore screen (to be implemented)
├── widgets/
│   ├── income_card.dart           # Reusable income display card (to be implemented)
│   ├── income_list_item.dart      # History list item widget (to be implemented)
│   ├── daily_summary_card.dart    # Daily summary widget (to be implemented)
│   ├── amount_formatter.dart      # Currency formatting utility
│   ├── chart_widget.dart          # Reusable chart widget (to be implemented)
│   ├── export_dialog.dart         # Export options dialog (to be implemented)
│   ├── offline_banner.dart        # Offline status indicator (to be implemented)
│   └── sync_indicator.dart        # Sync status indicator (to be implemented)
└── utils/
    ├── constants.dart             # App constants
    ├── date_utils.dart            # Date formatting utilities
    ├── chart_utils.dart           # Chart configuration
    └── network_utils.dart         # Network connectivity utilities
```

## Getting Started

### Prerequisites

1. **Flutter SDK** - Install Flutter SDK (>=3.3.4)
2. **Firebase Account** - Create a Firebase project at [console.firebase.google.com](https://console.firebase.google.com/)
3. **Android Studio / VS Code** - For development

### Setup Instructions

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd jimpitanku
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Configure Firebase**

   a. Create a new Firebase project at [console.firebase.google.com](https://console.firebase.google.com/)

   b. Add an Android app:
      - Go to Project Settings
      - Click "Add app"
      - Select Android
      - Register app with package name: `com.jimpitanku.jimpitanku`

   c. Download `google-services.json`:
      - From Project Settings > General
      - Download the configuration file

   d. Place `google-services.json` in:
      - `android/app/google-services.json`

   e. Enable Cloud Firestore:
      - Go to Build > Firestore Database
      - Click "Create database"
      - Choose "Start in test mode"
      - Set rules (see below)

4. **Run the app**
   ```bash
   flutter run
   ```

### Firestore Rules (Development)

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /income_entries/{document=**} {
      allow read, write: if true;
    }
    match /daily_summaries/{document=**} {
      allow read, write: if true;
    }
    match /monthly_summaries/{document=**} {
      allow read, write: if true;
    }
  }
}
```

### Firebase Configuration

Add the following to your `android/app/build.gradle`:

```gradle
apply plugin: 'com.google.gms.google-services'
```

## Development Status

### Completed ✅

- [x] Project structure initialized
- [x] Dependencies configured
- [x] Data models created
  - [x] IncomeEntry
  - [x] DailySummary
  - [x] MonthlySummary
  - [x] BackupMetadata
- [x] Utility files created
  - [x] Constants
  - [x] DateUtils
  - [x] ChartUtils
  - [x] NetworkUtils
- [x] Widget files created
  - [x] AmountFormatter
- [x] Services created
  - [x] FirestoreService
  - [x] HiveService
- [x] Placeholder screens created
  - [x] HomeScreen
- [x] Main entry point created

### In Progress 🚧

- [ ] Firebase project setup
- [ ] Remaining services implementation
  - [ ] SyncService
  - [ ] ExportService
  - [ ] BackupService
  - [ ] ThemeService
  - [ ] NotificationService
- [ ] Screen implementations
  - [ ] HomeScreen (full implementation)
  - [ ] HistoryScreen
  - [ ] IncomeInputScreen
  - [ ] EditIncomeScreen
  - [ ] StatisticsScreen
  - [ ] BackupRestoreScreen
- [ ] Widget implementations
  - [ ] IncomeCard
  - [ ] IncomeListItem
  - [ ] DailySummaryCard
  - [ ] ChartWidget
  - [ ] ExportDialog
  - [ ] OfflineBanner
  - [ ] SyncIndicator

### Pending ⏳

- [ ] Firebase integration
- [ ] Offline mode implementation
- [ ] Data synchronization
- [ ] End day functionality (automatic & manual)
- [ ] Export functionality (CSV & PDF)
- [ ] Backup/restore functionality
- [ ] Dark mode implementation
- [ ] Statistics & charts implementation
- [ ] Testing
- [ ] Deployment

## Key Features

### 1. House-Based Input Collection
- Multiple inputs can be added for the same day
- Each input represents collection from a house
- All inputs contribute to daily total
- No individual house tracking required
- Quick add options for common amounts

### 2. End Day Functionality

**Automatic End Day:**
- Runs at midnight (00:00)
- Creates daily summary for completed day
- Archives income entries
- Updates monthly summary
- Sends notification

**Manual End Day:**
- User can trigger end day from home screen
- Confirmation dialog before execution
- Same process as automatic end day
- Useful for testing or early closing

### 3. Data Models

**IncomeEntry:**
- id, amount, date, description
- createdAt, updatedAt timestamps
- isArchived, isSynced, isDeleted flags

**DailySummary:**
- id, date, totalAmount, entryCount
- createdAt, archivedAt timestamps
- isSynced flag

**MonthlySummary:**
- id, year, month, totalAmount, dayCount
- createdAt, lastUpdated timestamps
- isSynced flag

### 4. Services

**FirestoreService:**
- CRUD operations for income entries
- CRUD operations for daily summaries
- CRUD operations for monthly summaries
- End day functionality
- Income calculations (total, daily, monthly)

**HiveService:**
- Local storage operations
- Offline data management
- Sync status tracking
- Theme persistence

### 5. Offline Mode Strategy

**Online Mode:**
- All operations go directly to Firestore
- Local storage is updated as cache
- Sync status is always "synced"

**Offline Mode:**
- All operations go to local Hive database
- Sync status is set to "pending"
- Operations are queued for later sync

**Sync Process:**
- When connection is restored, sync queued operations
- Handle conflicts (last write wins)
- Update sync status after successful sync

## Testing

```bash
# Run tests
flutter test

# Run app
flutter run

# Build APK
flutter build apk --release
```

## Deployment

### Android

1. Update version in `pubspec.yaml`
2. Build release APK:
   ```bash
   flutter build apk --release
   ```
3. Upload to Google Play Store

### iOS

1. Update version in `pubspec.yaml`
2. Build release IPA:
   ```bash
   flutter build ios --release
   ```
3. Upload to App Store

## Contributing

This is a personal project. Contributions are not accepted at this time.

## License

This project is for personal use only.

## Support

For issues or questions, please refer to the project plan document at [`plans/jimpitanku-app-plan.md`](plans/jimpitanku-app-plan.md).
