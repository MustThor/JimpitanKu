# JimpitanKu - Money Collection App

## Project Overview
A comprehensive Flutter application for tracking daily money collection (jimpitan) from multiple houses with Firebase backend. The app features house-based input collection, automatic/manual end-of-day processing, monthly aggregation, data export, dark mode, detailed income statistics, edit/delete functionality, backup/restore, offline mode, and data synchronization.

## Tech Stack

### Frontend
- **Flutter** - Cross-platform mobile framework
- **Dart** - Programming language

### Backend
- **Firebase Cloud Firestore** - NoSQL database for storing income data
- **Firebase Core** - Firebase SDK integration

### Additional Libraries
- **fl_chart** - Charts and visualizations for statistics
- **pdf** - PDF generation for export
- **csv** - CSV generation for export
- **share_plus** - File sharing for exports
- **shared_preferences** - Theme persistence (dark mode)
- **flutter_local_notifications** - End day notifications
- **hive** - Local database for offline mode
- **hive_flutter** - Hive integration for Flutter
- **connectivity_plus** - Network connectivity monitoring
- **path_provider** - File system access for backup/restore

## Application Architecture

```
┌─────────────────────────────────────────────────────────┐
│                    Flutter App                          │
├─────────────────────────────────────────────────────────┤
│                                                         │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐ │
│  │  Home Screen │  │History Screen│  │Statistics    │ │
│  │              │  │              │  │Screen        │ │
│  │ - Total      │  │ - List all   │  │ - Daily      │ │
│  │   Income     │  │   entries    │  │   trends     │ │
│  │ - Daily      │  │ - Filter by  │  │ - Monthly    │ │
│  │   Income     │  │   date       │  │   summary    │ │
│  │ - Monthly    │  │ - Export     │  │ - Charts     │ │
│  │   Income     │  │   options    │  │              │ │
│  │ - End Day    │  │              │  │              │ │
│  │   Button     │  │              │  │              │ │
│  └──────────────┘  └──────────────┘  └──────────────┘ │
│         │                  │                  │        │
│         └──────────────────┼──────────────────┘        │
│                            ▼                            │
│              ┌──────────────────────┐                  │
│              │  Income Input Screen │                  │
│              │                      │                  │
│              │ - Amount Input       │                  │
│              │ - Date Picker        │                  │
│              │ - Description (opt)  │                  │
│              │ - Save Button        │                  │
│              └──────────────────────┘                  │
│                            │                            │
│                            ▼                            │
│              ┌──────────────────────┐                  │
│              │  Firestore Service   │                  │
│              │                      │                  │
│              │ - addIncome()        │                  │
│              │ - getTotalIncome()   │                  │
│              │ - getDailyIncome()   │                  │
│              │ - getMonthlyIncome() │                  │
│              │ - endDay()           │                  │
│              │ - streamIncomeData() │                  │
│              │ - exportToCSV()     │                  │
│              │ - exportToPDF()     │                  │
│              │ - updateIncome()    │                  │
│              │ - deleteIncome()    │                  │
│              └──────────────────────┘                  │
│                            │                            │
│              ┌──────────────────────┐                  │
│              │  Sync Service        │                  │
│              │                      │                  │
│              │ - syncToRemote()     │                  │
│              │ - syncToLocal()     │                  │
│              │ - handleConflict()   │                  │
│              └──────────────────────┘                  │
│                            │                            │
│              ┌──────────────────────┐                  │
│              │  Backup Service      │                  │
│              │                      │                  │
│              │ - createBackup()     │                  │
│              │ - restoreBackup()    │                  │
│              └──────────────────────┘                  │
│                            │                            │
│                            ▼                            │
│              ┌──────────────────────┐                  │
│              │  Local Storage       │                  │
│              │  (Hive Database)    │                  │
│              └──────────────────────┘                  │
│                            │                            │
│              ┌──────────────────────┐                  │
│              │  Firebase Cloud     │                  │
│              │  Firestore          │                  │
│              └──────────────────────┘                  │
└─────────────────────────────────────────────────────────┘
```

### Navigation Structure
```mermaid
graph LR
    A[Home Screen] -->|Add Button| B[Income Input Screen]
    A -->|History Button| C[History Screen]
    A -->|Statistics Button| D[Statistics Screen]
    A -->|Theme Toggle| E[Toggle Dark Mode]
    B -->|Save/Back| A
    C -->|Back| A
    C -->|Export| F[Export Options]
    D -->|Back| A
```

## Data Model

### Income Entry Structure
```dart
class IncomeEntry {
  String id;              // Unique document ID
  double amount;          // Income amount (from house)
  DateTime date;          // Date of income
  String? description;    // Optional description
  DateTime createdAt;     // Timestamp when created
  DateTime updatedAt;     // Timestamp when last modified
  bool isArchived;        // True if archived to monthly
  bool isSynced;          // True if synced to remote
  bool isDeleted;         // True if marked for deletion
}
```

### Daily Summary Structure
```dart
class DailySummary {
  String id;              // Unique document ID
  DateTime date;          // Date of the day
  double totalAmount;     // Total amount for the day
  int entryCount;         // Number of entries
  DateTime createdAt;     // Timestamp when created
  DateTime? archivedAt;   // When archived to monthly
}
```

### Monthly Summary Structure
```dart
class MonthlySummary {
  String id;              // Unique document ID
  int year;               // Year
  int month;              // Month (1-12)
  double totalAmount;     // Total amount for the month
  int dayCount;           // Number of days with entries
  DateTime createdAt;     // Timestamp when created
  DateTime lastUpdated;   // Last update timestamp
  bool isSynced;          // True if synced to remote
}
```

### Backup Metadata Structure
```dart
class BackupMetadata {
  String id;              // Unique backup ID
  DateTime createdAt;     // When backup was created
  int entryCount;         // Number of entries in backup
  double totalAmount;     // Total amount in backup
  String version;         // App version
}
```

### Firestore Collection Structure
```
Collection: "income_entries"
├── Document: {auto-generated-id}
│   ├── amount: number
│   ├── date: timestamp
│   ├── description: string (optional)
│   ├── createdAt: timestamp
│   ├── updatedAt: timestamp
│   ├── isArchived: boolean
│   ├── isSynced: boolean
│   └── isDeleted: boolean

Collection: "daily_summaries"
├── Document: {date-YYYY-MM-DD}
│   ├── date: timestamp
│   ├── totalAmount: number
│   ├── entryCount: number
│   ├── createdAt: timestamp
│   ├── archivedAt: timestamp (optional)
│   └── isSynced: boolean

Collection: "monthly_summaries"
├── Document: {year-month}
│   ├── year: number
│   ├── month: number
│   ├── totalAmount: number
│   ├── dayCount: number
│   ├── createdAt: timestamp
│   ├── lastUpdated: timestamp
│   └── isSynced: boolean
```

### Local Storage (Hive) Structure
```
Box: "income_entries"
├── Key: {id}
│   └── Value: IncomeEntry (JSON)

Box: "daily_summaries"
├── Key: {date-YYYY-MM-DD}
│   └── Value: DailySummary (JSON)

Box: "monthly_summaries"
├── Key: {year-month}
│   └── Value: MonthlySummary (JSON)

Box: "sync_status"
├── Key: "last_sync_timestamp"
└── Value: DateTime

Box: "app_settings"
├── Key: "theme_mode"
└── Value: String (light/dark/system)
```

## Screen Specifications

### 1. Home Screen
**Purpose:** Display income summary and main navigation

**Components:**
- App Bar with title "JimpitanKu"
  - Theme toggle button (sun/moon icon)
  - Settings button
- Total Income Card
  - Large amount display
  - Label: "Total Pemasukan"
- Daily Income Card
  - Amount display for today
  - Label: "Pemasukan Hari Ini"
  - Entry count indicator
- Monthly Income Card
  - Amount display for current month
  - Label: "Pemasukan Bulan Ini"
  - Day count indicator
- Action Buttons
  - "Tambah Pemasukan" button
  - "Riwayat" button
  - "Statistik" button
  - "End Day" button (with confirmation)
- Quick Stats
  - Today's entry count
  - Average per entry today

**Layout:**
```mermaid
graph TD
    A[Home Screen] --> B[App Bar with Theme Toggle]
    A --> C[Total Income Card]
    A --> D[Daily Income Card]
    A --> E[Monthly Income Card]
    A --> F[Action Buttons]
    F --> F1[Add Income]
    F --> F2[History]
    F --> F3[Statistics]
    F --> F4[End Day]
```

### 2. History Screen
**Purpose:** Display list of all income entries

**Components:**
- App Bar with title "Riwayat Pemasukan"
  - Filter button (by date range)
  - Export button (CSV/PDF)
  - Backup/Restore button
  - Sync status indicator
- Date Range Filter
  - Start date picker
  - End date picker
  - Apply filter button
- List of income entries (sorted by date, newest first)
  - Each item shows:
    - Amount (formatted as Rp)
    - Date
    - Description (if provided)
    - Archive status indicator
    - Sync status indicator
    - Edit/Delete actions (swipe or long press)
- Daily summary cards (grouped by day)
  - Show total per day
  - Entry count
  - Expandable to show entries for that day
  - Sync status indicator
- Empty state message when no entries exist
- Pull-to-refresh functionality

**Layout:**
```mermaid
graph TD
    A[History Screen] --> B[App Bar with Filter, Export, Backup]
    A --> C[Date Range Filter]
    A --> D[Income List]
    A --> E[Empty State]
    D --> F[Daily Summary Card]
    F --> F1[Total Amount]
    F --> F2[Entry Count]
    F --> F3[Sync Status]
    F --> F4[Expandable Entries]
    D --> G[Income Item]
    G --> G1[Edit Action]
    G --> G2[Delete Action]
```

### 4. Edit/Delete Income Screen
**Purpose:** Edit or delete existing income entries

**Components:**
- App Bar with title "Edit Pemasukan"
  - Delete button (red, with confirmation)
- Amount Input Field (pre-filled)
  - Label: "Jumlah"
  - Keyboard: Numeric
  - Prefix: "Rp"
  - Validation: must be > 0
- Date Picker (pre-filled)
  - Label: "Tanggal"
  - Cannot be future date
- Description Input Field (pre-filled)
  - Label: "Keterangan"
  - Multi-line
- Update Button
  - Full width
  - Validates amount is > 0
  - Shows success message
- Cancel Button
  - Discards changes
- Delete Confirmation Dialog
  - Warning message
  - Confirm delete button
  - Cancel button

**Layout:**
```mermaid
graph TD
    A[Edit/Delete Screen] --> B[App Bar with Delete Button]
    A --> C[Amount Input]
    A --> D[Date Picker]
    A --> E[Description Input]
    A --> F[Update Button]
    A --> G[Cancel Button]
    B --> H[Delete Confirmation Dialog]
```

### 5. Backup/Restore Screen
**Purpose:** Create and restore data backups

**Components:**
- App Bar with title "Backup & Restore"
- Create Backup Section
  - "Create Backup" button
  - Last backup date display
  - Backup size display
- Restore Backup Section
  - "Restore from Backup" button
  - File picker for backup files
  - Backup metadata display
- Automatic Backup Options
  - Toggle for automatic daily backup
  - Backup retention setting (days)
- Backup History
  - List of previous backups
  - Delete backup option
  - Download backup option
- Sync Status
  - Last sync timestamp
  - Pending sync count
  - "Sync Now" button

**Layout:**
```mermaid
graph TD
    A[Backup/Restore Screen] --> B[App Bar]
    A --> C[Create Backup Section]
    A --> D[Restore Backup Section]
    A --> E[Automatic Backup Options]
    A --> F[Backup History]
    A --> G[Sync Status]
```

### 3. Income Input Screen
**Purpose:** Form to add new income entries (house-based collection)

**Components:**
- App Bar with title "Tambah Pemasukan"
- Amount Input Field
  - Label: "Jumlah"
  - Keyboard: Numeric
  - Prefix: "Rp"
  - Validation: must be > 0
- Date Picker
  - Label: "Tanggal"
  - Default: Today
  - Cannot be future date
- Description Input Field (Optional)
  - Label: "Keterangan"
  - Multi-line
  - Placeholder: "Contoh: Rumah Pak Budi"
- Save Button
  - Full width
  - Validates amount is > 0
  - Shows success message
- Quick Add Options
  - Common amounts (e.g., 1000, 2000, 5000)
  - One-tap add for quick entry

**Layout:**
```mermaid
graph TD
    A[Income Input Screen] --> B[App Bar]
    A --> C[Amount Input]
    A --> D[Date Picker]
    A --> E[Description Input]
    A --> F[Quick Add Options]
    A --> G[Save Button]
```

### 6. Statistics Screen
**Purpose:** Display income statistics with charts and visualizations

**Components:**
- App Bar with title "Statistik Pemasukan"
  - Period selector (Daily/Monthly/Yearly)
- Summary Cards
  - Total income (selected period)
  - Average daily income
  - Best day/month
  - Total entries
- Charts
  - Line chart: Income trend over time
  - Bar chart: Monthly comparison
  - Pie chart: Distribution by day of week
- Detailed Statistics
  - Daily breakdown table
  - Monthly breakdown table
  - Growth rate calculation
- Export Statistics
  - Export chart as image
  - Export statistics as PDF

**Layout:**
```mermaid
graph TD
    A[Statistics Screen] --> B[App Bar with Period Selector]
    A --> C[Summary Cards]
    A --> D[Charts]
    D --> D1[Line Chart - Trends]
    D --> D2[Bar Chart - Monthly]
    D --> D3[Pie Chart - Day of Week]
    A --> E[Detailed Statistics]
    A --> F[Export Options]
```

### 7. Export Options Modal
**Purpose:** Choose export format and options

**Components:**
- Title: "Export Data"
- Format Options
  - CSV Radio Button
  - PDF Radio Button
- Date Range
  - All time
  - This month
  - Custom range
- Include Options
  - Include descriptions
  - Include daily summaries
  - Include monthly summaries
- Export Button
- Cancel Button

### 8. Offline Indicator
**Purpose:** Show offline status to user

**Components:**
- Banner at top of screen (when offline)
  - "Offline Mode" message
  - "Changes will sync when online"
  - Sync status icon
- Small indicator in app bar
  - Green dot: online & synced
  - Yellow dot: online & pending sync
  - Red dot: offline

## Firebase Configuration

### Required Firebase Services
1. **Cloud Firestore** - Database for income entries and summaries
2. **Firebase Core** - Basic Firebase integration

### Local Storage
1. **Hive Database** - Local NoSQL database for offline mode
2. **Shared Preferences** - App settings and preferences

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

### Firestore Indexes
```javascript
indexes:
  - collectionGroup: income_entries
    queryScope: COLLECTION
    fields:
      - fieldPath: date
        order: DESCENDING
      - fieldPath: isArchived
        order: ASCENDING
```

### Offline Mode Strategy
- **Online Mode:**
  - All operations go directly to Firestore
  - Local storage is updated as cache
  - Sync status is always "synced"

- **Offline Mode:**
  - All operations go to local Hive database
  - Sync status is set to "pending"
  - Operations are queued for later sync

- **Sync Process:**
  - When connection is restored, sync queued operations
  - Handle conflicts (last write wins or manual resolution)
  - Update sync status after successful sync

## Implementation Details

### Project Structure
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
│   ├── sync_service.dart          # Data synchronization
│   ├── export_service.dart        # CSV/PDF export
│   ├── backup_service.dart        # Backup/restore operations
│   ├── theme_service.dart         # Dark mode management
│   └── notification_service.dart  # End day notifications
├── screens/
│   ├── home_screen.dart           # Main dashboard
│   ├── history_screen.dart        # Income history list
│   ├── income_input_screen.dart   # Add income form
│   ├── edit_income_screen.dart    # Edit income form
│   ├── statistics_screen.dart     # Statistics and charts
│   └── backup_restore_screen.dart # Backup/restore screen
├── widgets/
│   ├── income_card.dart           # Reusable income display card
│   ├── income_list_item.dart      # History list item widget
│   ├── daily_summary_card.dart    # Daily summary widget
│   ├── amount_formatter.dart      # Currency formatting utility
│   ├── chart_widget.dart          # Reusable chart widget
│   ├── export_dialog.dart         # Export options dialog
│   ├── offline_banner.dart        # Offline status indicator
│   └── sync_indicator.dart        # Sync status indicator
└── utils/
    ├── constants.dart             # App constants
    ├── date_utils.dart            # Date formatting utilities
    ├── chart_utils.dart           # Chart configuration
    └── network_utils.dart         # Network connectivity utilities
```

### Key Features

#### 1. House-Based Input Collection
- Multiple inputs can be added for the same day
- Each input represents collection from a house
- All inputs contribute to daily total
- No individual house tracking required
- Quick add options for common amounts

#### 2. End Day Functionality
- **Automatic End Day:**
  - Runs at midnight (00:00)
  - Creates daily summary for completed day
  - Archives income entries
  - Updates monthly summary
  - Sends notification

- **Manual End Day:**
  - User can trigger end day from home screen
  - Confirmation dialog before execution
  - Same process as automatic end day
  - Useful for testing or early closing

#### 3. Real-time Data Updates
- Use `StreamBuilder` to listen to Firestore changes
- Automatically update UI when new income is added
- Live updates for totals and statistics

#### 4. Currency Formatting
- Format amounts as Indonesian Rupiah (Rp)
- Example: "Rp 50.000"
- Proper thousand separators

#### 5. Date Handling
- Store dates as Firestore Timestamp
- Display in Indonesian locale format
- Default to current date when adding entries
- Handle date ranges for filtering

#### 6. Calculations
- **Total Income:** Sum of all income entries
- **Daily Income:** Sum of entries for current date
- **Monthly Income:** Sum of daily summaries for current month
- **Average Daily:** Monthly total / day count
- **Growth Rate:** Comparison between periods

#### 7. Dark Mode
- Toggle between light and dark themes
- Persist theme preference using shared_preferences
- Apply theme to entire app
- Smooth transitions between themes

#### 8. Export Functionality
- **CSV Export:**
  - Columns: Date, Amount, Description, CreatedAt
  - Filterable by date range
  - Download to device
  - Share via email/messaging

- **PDF Export:**
  - Formatted report with header
  - Summary statistics
  - Detailed tables
  - Charts (optional)
  - Download to device
  - Share via email/messaging

#### 9. Edit/Delete Functionality
- Edit income entries (amount, date, description)
- Delete income entries with confirmation
- Swipe-to-delete on list items
- Long press to show edit/delete options
- Update related summaries after edit/delete
- Sync edit/delete operations to remote

#### 10. Backup/Restore
- **Create Backup:**
  - Export all data to JSON file
  - Include metadata (date, version, counts)
  - Save to device storage
  - Automatic daily backup option

- **Restore Backup:**
  - Select backup file from device
  - Validate backup format
  - Preview backup contents
  - Restore with confirmation
  - Handle conflicts (overwrite/merge)

- **Backup Management:**
  - List previous backups
  - Delete old backups
  - Download backups to cloud storage
  - Backup retention settings

#### 11. Offline Mode
- Detect network connectivity changes
- Switch to offline mode when disconnected
- Cache data locally using Hive
- Queue operations for later sync
- Show offline indicator to user
- Allow all operations while offline
- Sync when connection is restored

#### 12. Data Synchronization
- **Sync Strategy:**
  - Bidirectional sync between local and remote
  - Conflict resolution (last write wins)
  - Batch operations for efficiency
  - Sync on app start and connection restore

- **Sync Operations:**
  - Sync new entries from local to remote
  - Sync updated entries
  - Sync deleted entries
  - Sync remote changes to local
  - Update sync status indicators

- **Conflict Handling:**
  - Detect conflicts (same entry modified on both sides)
  - Automatic resolution (last update wins)
  - Manual resolution option (future enhancement)
  - Log conflicts for review

#### 13. Statistics & Charts
- **Daily Trends:**
  - Line chart showing income over time
  - Highlight peaks and valleys
  - Moving average line

- **Monthly Comparison:**
  - Bar chart comparing months
  - Year-over-year comparison
  - Growth indicators

- **Day of Week Analysis:**
  - Pie chart showing distribution
  - Identify best/worst days
  - Weekly patterns

- **Detailed Tables:**
  - Daily breakdown with totals
  - Monthly breakdown with averages
  - Sortable columns

## Dependencies

### pubspec.yaml
```yaml
dependencies:
  flutter:
    sdk: flutter
  firebase_core: ^3.0.0
  cloud_firestore: ^5.0.0
  intl: ^0.19.0
  fl_chart: ^0.66.0
  pdf: ^3.10.0
  csv: ^6.0.0
  share_plus: ^7.0.0
  shared_preferences: ^2.2.0
  flutter_local_notifications: ^16.0.0
  path_provider: ^2.1.0
  hive: ^2.2.3
  hive_flutter: ^1.1.0
  connectivity_plus: ^5.0.0
```

## Development Workflow

### Phase 1: Project Setup
1. Initialize Flutter project
2. Configure Firebase project
3. Add Firebase to Flutter app
4. Set up Firestore database
5. Configure collections and indexes

### Phase 2: Core Implementation
1. Create data models (IncomeEntry, DailySummary, MonthlySummary, BackupMetadata)
2. Implement Firestore service
3. Implement Hive service (local storage)
4. Implement sync service (data synchronization)
5. Implement export service (CSV/PDF)
6. Implement backup service (backup/restore)
7. Implement theme service (dark mode)
8. Implement notification service
9. Initialize Hive database

### Phase 3: UI Implementation
1. Build Home Screen with all cards and buttons
2. Build History Screen with filtering, list, and edit/delete
3. Build Income Input Screen with quick add
4. Build Edit Income Screen
5. Build Statistics Screen with charts
6. Build Backup/Restore Screen
7. Implement offline indicator
8. Implement sync status indicators
9. Implement navigation between screens

### Phase 4: Advanced Features
1. Implement automatic end day (background task)
2. Implement manual end day functionality
3. Implement dark mode toggle
4. Implement export functionality
5. Implement statistics calculations
6. Add charts and visualizations
7. Implement edit/delete functionality
8. Implement backup/restore functionality
9. Implement offline mode detection
10. Implement data synchronization
11. Implement automatic backup

### Phase 5: Testing
1. Test income entry creation
2. Verify real-time updates
3. Test calculations (total, daily, monthly)
4. Validate form inputs
5. Test history list display
6. Test empty states
7. Test pull-to-refresh
8. Test end day functionality (automatic & manual)
9. Test dark mode toggle
10. Test CSV export
11. Test PDF export
12. Test statistics and charts
13. Test notifications
14. Test edit functionality
15. Test delete functionality
16. Test backup creation
17. Test backup restore
18. Test offline mode
19. Test data synchronization
20. Test conflict resolution
21. Test automatic backup
22. Test network connectivity detection

### Phase 6: Deployment
1. Prepare for release
2. Create documentation
3. Set up Firebase for production
4. Deploy to app stores (optional)

## User Flow

```mermaid
sequenceDiagram
    participant U as User
    participant H as Home Screen
    participant HS as History Screen
    participant SS as Statistics Screen
    participant I as Input Screen
    participant E as Edit Screen
    participant BR as Backup/Restore Screen
    participant F as Firestore
    participant L as Local Storage
    participant S as Sync Service
    participant N as Notification Service
    participant C as Connectivity

    U->>H: Open App
    H->>F: Fetch income data
    F-->>H: Return income entries & summaries
    H->>U: Display totals (Total, Daily, Monthly)

    U->>H: Toggle Dark Mode
    H->>H: Switch theme
    H->>U: Display dark theme

    U->>H: Tap Add Button
    H->>I: Navigate to Input Screen

    U->>I: Enter amount from house
    U->>I: Tap Save
    C->>S: Check connectivity
    S->>S: Online?
    S->>F: Create income entry
    F-->>S: Success
    S->>L: Update local cache
    S-->>I: Success
    I->>H: Navigate back
    H->>F: Stream updates
    F-->>H: Updated data
    H->>U: Display updated totals

    Note over C,S,L: Offline Mode Scenario
    C->>S: No connection
    S->>L: Save to local storage
    L-->>S: Saved
    S->>L: Mark as pending sync
    S-->>I: Success (offline)
    I->>H: Navigate back
    H->>L: Load from local storage
    L-->>H: Data
    H->>U: Display with offline indicator

    Note over C,S,F,L: Sync on Connection Restore
    C->>S: Connection restored
    S->>L: Get pending sync items
    L-->>S: Pending items
    S->>F: Sync to remote
    F-->>S: Synced
    S->>L: Update sync status
    S->>H: Notify sync complete
    H->>U: Show sync success

    U->>HS: Long press on income item
    HS->>HS: Show edit/delete options
    U->>HS: Tap Edit
    HS->>E: Navigate to Edit Screen
    E->>E: Load income data
    E->>U: Display pre-filled form
    U->>E: Modify amount
    U->>E: Tap Update
    E->>F: Update income entry
    F-->>E: Success
    E->>L: Update local cache
    E->>HS: Navigate back
    HS->>U: Display updated list

    U->>HS: Long press on income item
    HS->>HS: Show edit/delete options
    U->>HS: Tap Delete
    HS->>HS: Show confirmation dialog
    U->>HS: Confirm delete
    HS->>F: Delete income entry
    F-->>HS: Success
    HS->>L: Delete from local cache
    HS->>U: Show delete success
    HS->>U: Display updated list

    U->>H: Tap Backup Button
    H->>BR: Navigate to Backup/Restore Screen
    BR->>L: Get backup metadata
    L-->>BR: Metadata
    BR->>U: Display backup options
    U->>BR: Tap Create Backup
    BR->>L: Export all data
    L-->>BR: Backup file
    BR->>U: Save to device
    BR->>U: Show backup success

    U->>BR: Tap Restore Backup
    BR->>BR: Show file picker
    U->>BR: Select backup file
    BR->>BR: Validate backup
    BR->>U: Show preview
    U->>BR: Confirm restore
    BR->>L: Restore from backup
    L->>F: Sync to remote
    F-->>L: Synced
    BR->>U: Show restore success

    U->>H: Tap History Button
    H->>HS: Navigate to History Screen
    HS->>F: Fetch all entries
    F-->>HS: Return income list
    HS->>U: Display income history
    HS->>HS: Apply date filter
    HS->>F: Fetch filtered data
    F-->>HS: Filtered results
    HS->>U: Display filtered list
    HS->>HS: Tap Export
    HS->>HS: Show export dialog
    U->>HS: Select CSV/PDF
    HS->>HS: Generate file
    HS->>U: Share/download file
    U->>HS: Tap Back
    HS->>H: Navigate to Home

    U->>H: Tap Statistics Button
    H->>SS: Navigate to Statistics Screen
    SS->>F: Fetch statistics data
    F-->>SS: Return statistics
    SS->>U: Display charts & statistics
    U->>SS: Change period
    SS->>F: Fetch new period data
    F-->>SS: New statistics
    SS->>U: Display updated charts
    U->>SS: Tap Back
    SS->>H: Navigate to Home

    U->>H: Tap End Day (Manual)
    H->>H: Show confirmation dialog
    U->>H: Confirm
    H->>F: Create daily summary
    H->>F: Archive entries
    H->>F: Update monthly summary
    F-->>H: Success
    H->>U: Show success message

    Note over N,F: Automatic End Day at Midnight
    N->>F: Trigger end day process
    F->>F: Create daily summary
    F->>F: Archive entries
    F->>F: Update monthly summary
    N->>U: Send notification
```

## End Day Process Flow

```mermaid
flowchart TD
    A[End Day Triggered] --> B{Automatic or Manual?}
    B -->|Automatic| C[Check if day already ended]
    B -->|Manual| D[Show Confirmation Dialog]
    D -->|Confirmed| E[Proceed with End Day]
    D -->|Cancelled| F[Cancel Process]
    C -->|Already Ended| F
    C -->|Not Ended| E

    E --> G[Fetch today's income entries]
    G --> H[Calculate total amount]
    H --> I[Create Daily Summary document]
    I --> J[Mark entries as archived]
    J --> K[Update Monthly Summary]
    K --> L[Send notification]
    L --> M[Success - Day Ended]

    M --> N[Home Screen updates]
    N --> O[Daily income resets to 0]
    N --> P[Monthly income increases]
```

## Export Process Flow

```mermaid
flowchart TD
    A[User taps Export] --> B[Show Export Dialog]
    B --> C[User selects format]
    C --> D{CSV or PDF?}
    D -->|CSV| E[Generate CSV data]
    D -->|PDF| F[Generate PDF document]
    E --> G[Apply date range filter]
    F --> G
    G --> H[Include selected data]
    H --> I[Save to temporary file]
    I --> J[Show share/download options]
    J --> K[User completes action]
    K --> L[Delete temporary file]
```

## Success Criteria

- [x] Home screen displays total, daily, and monthly income
- [x] Users can add multiple income entries per day (house-based)
- [x] History screen displays all income entries
- [x] History list is sorted by date (newest first)
- [x] Date range filtering works correctly
- [x] Automatic end day at midnight works
- [x] Manual end day functionality works
- [x] Daily summaries are created correctly
- [x] Monthly summaries are updated correctly
- [x] Data persists in Firebase Firestore
- [x] Real-time updates work correctly
- [x] Currency formatting is correct (Rp)
- [x] Date handling works properly
- [x] Empty states are handled properly
- [x] Pull-to-refresh works in history screen
- [x] Dark mode toggle works
- [x] Theme preference persists
- [x] CSV export works correctly
- [x] PDF export works correctly
- [x] Statistics screen displays correct data
- [x] Charts render correctly
- [x] Period switching works (daily/monthly/yearly)
- [x] Notifications work for end day
- [x] Edit functionality works correctly
- [x] Delete functionality works correctly
- [x] Swipe-to-delete works
- [x] Long press shows edit/delete options
- [x] Backup creation works
- [x] Backup restore works
- [x] Backup validation works
- [x] Automatic backup works
- [x] Offline mode detection works
- [x] Offline indicator displays correctly
- [x] All operations work offline
- [x] Data syncs when connection restored
- [x] Sync status indicators work
- [x] Conflict resolution works
- [x] Network connectivity monitoring works
- [x] App is responsive and user-friendly

## Future Enhancements (Optional)

1. **Authentication** - Add user login/register
2. **Categories** - Tag income by source/category
3. **Search** - Search history by description or amount
4. **Multi-language** - Support multiple languages
5. **Widget Support** - Home screen widgets for quick access
6. **Multi-device Sync** - Sync across multiple devices with same account
7. **Advanced Reports** - Generate detailed reports for specific periods
8. **Cloud Backup** - Automatic backup to cloud storage (Google Drive, Dropbox)
9. **Data Import** - Import data from other apps or CSV files
10. **Conflict Resolution UI** - Manual conflict resolution interface

## Notes

- This is a single-user application without authentication
- All data is stored in Firestore collections and local Hive database
- No user-specific data separation is implemented
- Firestore rules are open for development (should be secured for production)
- Automatic end day requires background task scheduling
- Notifications require proper permissions
- Export files are stored temporarily and cleaned up
- Charts use fl_chart library for visualizations
- Dark mode uses Flutter's ThemeData
- Offline mode uses Hive for local storage
- Sync service handles bidirectional synchronization
- Backup files are stored in JSON format
- Network connectivity is monitored using connectivity_plus
- Conflict resolution uses last-write-wins strategy
