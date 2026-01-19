# Home Screen Implementation Plan

## Overview
Replace the placeholder "Home Screen - Coming Soon" text in [`home_screen.dart`](jimpitanku/lib/screens/home_screen.dart:13) with a fully functional home screen that displays income summaries and provides navigation to other app features.

## Existing Resources

### Available Services
- [`FirestoreService`](jimpitanku/lib/services/firestore_service.dart:1) - Provides data access methods:
  - [`getTotalIncome()`](jimpitanku/lib/services/firestore_service.dart:153) - Stream for total income
  - [`getDailyIncome(DateTime date)`](jimpitanku/lib/services/firestore_service.dart:165) - Stream for daily income
  - [`getMonthlyIncome(int year, int month)`](jimpitanku/lib/services/firestore_service.dart:183) - Stream for monthly income
  - [`getIncomeEntriesByDate(DateTime date)`](jimpitanku/lib/services/firestore_service.dart:42) - Stream for today's entries
  - [`endDay(DateTime date)`](jimpitanku/lib/services/firestore_service.dart:109) - End day functionality

### Available Models
- [`IncomeEntry`](jimpitanku/lib/models/income_entry.dart:1) - Income entry model

### Available Utilities
- [`AmountFormatter`](jimpitanku/lib/widgets/amount_formatter.dart:1) - Currency formatting:
  - [`formatCurrency(double amount)`](jimpitanku/lib/widgets/amount_formatter.dart:5) - Full currency format
  - [`formatCompact(double amount)`](jimpitanku/lib/widgets/amount_formatter.dart:14) - Compact format (rb/jt)
  - [`formatCompactWithSymbol(double amount)`](jimpitanku/lib/widgets/amount_formatter.dart:23) - Compact with symbol

### Available Constants
- [`AppConstants`](jimpitanku/lib/utils/constants.dart:1) - App constants:
  - [`appName`](jimpitanku/lib/utils/constants.dart:15) - "JimpitanKu"
  - [`currencySymbol`](jimpitanku/lib/utils/constants.dart:26) - "Rp"
  - [`locale`](jimpitanku/lib/utils/constants.dart:27) - "id_ID"
  - [`dateFormat`](jimpitanku/lib/utils/constants.dart:22) - "dd MMMM yyyy"

## Implementation Architecture

### Component Structure
```mermaid
graph TD
    A[HomeScreen] --> B[AppBar with Theme Toggle]
    A --> C[SingleChildScrollView]
    C --> D[Total Income Card]
    C --> E[Daily Income Card]
    C --> F[Monthly Income Card]
    C --> G[Quick Stats Row]
    C --> H[Action Buttons Grid]
    H --> H1[Add Income Button]
    H --> H2[History Button]
    H --> H3[Statistics Button]
    H --> H4[End Day Button]
    A --> I[FloatingActionButton - Add Income]
```

### Data Flow
```mermaid
graph LR
    A[HomeScreen] --> B[FirestoreService]
    B --> C[Firebase Cloud Firestore]
    C --> B
    B --> A
    A --> D[User Actions]
    D --> E[Navigation]
    D --> F[End Day]
    F --> B
```

## Detailed Implementation Steps

### Step 1: Update Home Screen State Management
Convert [`HomeScreen`](jimpitanku/lib/screens/home_screen.dart:3) from StatelessWidget to StatefulWidget to handle:
- Theme toggle state
- End day confirmation dialog
- Loading states for income data

### Step 2: Create Income Card Widget
Create a reusable `_IncomeCard` widget for displaying income summaries:
- Properties: title, amount, subtitle, icon, color
- Use Material 3 Card design
- Support for both light and dark themes

### Step 3: Implement App Bar with Theme Toggle
- Title: "JimpitanKu"
- Theme toggle button (sun/moon icon)
- Settings button (gear icon)
- Use `Theme.of(context).brightness` to detect current theme

### Step 4: Implement Total Income Card
- Use [`FirestoreService.getTotalIncome()`](jimpitanku/lib/services/firestore_service.dart:153) stream
- Display large amount using [`AmountFormatter.formatCurrency()`](jimpitanku/lib/widgets/amount_formatter.dart:5)
- Label: "Total Pemasukan"
- Icon: wallet or money icon
- Color: Primary green

### Step 5: Implement Daily Income Card
- Use [`FirestoreService.getDailyIncome(DateTime.now())`](jimpitanku/lib/services/firestore_service.dart:165) stream
- Display today's amount using [`AmountFormatter.formatCurrency()`](jimpitanku/lib/widgets/amount_formatter.dart:5)
- Label: "Pemasukan Hari Ini"
- Show entry count using [`getIncomeEntriesByDate()`](jimpitanku/lib/services/firestore_service.dart:42)
- Icon: calendar or today icon
- Color: Secondary blue

### Step 6: Implement Monthly Income Card
- Use [`FirestoreService.getMonthlyIncome(year, month)`](jimpitanku/lib/services/firestore_service.dart:183) stream
- Display current month's amount using [`AmountFormatter.formatCurrency()`](jimpitanku/lib/widgets/amount_formatter.dart:5)
- Label: "Pemasukan Bulan Ini"
- Show day count
- Icon: calendar_month icon
- Color: Accent orange

### Step 7: Implement Quick Stats Row
- Today's entry count
- Average per entry today (daily income / entry count)
- Display in a horizontal row with small cards

### Step 8: Implement Action Buttons Grid
Create a 2x2 grid of action buttons:

#### Add Income Button
- Icon: add_circle
- Label: "Tambah Pemasukan"
- Color: Green
- Action: Navigate to income input screen (placeholder for now)

#### History Button
- Icon: history
- Label: "Riwayat"
- Color: Blue
- Action: Navigate to history screen (placeholder for now)

#### Statistics Button
- Icon: bar_chart
- Label: "Statistik"
- Color: Purple
- Action: Navigate to statistics screen (placeholder for now)

#### End Day Button
- Icon: event_available
- Label: "End Day"
- Color: Red/Orange
- Action: Show confirmation dialog, then call [`FirestoreService.endDay()`](jimpitanku/lib/services/firestore_service.dart:109)

### Step 9: Implement End Day Confirmation Dialog
- AlertDialog with warning message
- Confirm button: "Ya, Akhiri Hari Ini"
- Cancel button: "Batal"
- On confirm: Call [`FirestoreService.endDay(DateTime.now())`](jimpitanku/lib/services/firestore_service.dart:109)
- Show success/error message using ScaffoldMessenger

### Step 10: Implement Theme Toggle Functionality
- Use `Theme.of(context).brightness` to detect current theme
- Toggle between light and dark theme
- Note: Full theme persistence will require SharedPreferences integration (future enhancement)

### Step 11: Add Loading States
- Show circular progress indicator while loading income data
- Show error message if data loading fails
- Use StreamBuilder with proper error handling

### Step 12: Add Empty State Handling
- Show friendly message when no income data exists
- Display "Belum ada pemasukan" message
- Encourage user to add first income entry

## File Structure

### Files to Modify
- [`jimpitanku/lib/screens/home_screen.dart`](jimpitanku/lib/screens/home_screen.dart:1) - Main implementation

### Files to Reference (No Changes Needed)
- [`jimpitanku/lib/services/firestore_service.dart`](jimpitanku/lib/services/firestore_service.dart:1) - Data access
- [`jimpitanku/lib/widgets/amount_formatter.dart`](jimpitanku/lib/widgets/amount_formatter.dart:1) - Currency formatting
- [`jimpitanku/lib/utils/constants.dart`](jimpitanku/lib/utils/constants.dart:1) - App constants

## UI Design Specifications

### Color Scheme
- Primary: Green (for income)
- Secondary: Blue (for daily stats)
- Accent: Orange (for monthly stats)
- Warning: Red/Orange (for end day action)

### Typography
- Title: Large, bold
- Amount: Extra large, prominent
- Labels: Medium, secondary color
- Stats: Small, muted

### Spacing
- Card padding: 16px
- Card margin: 8px
- Button padding: 12px
- Section spacing: 24px

### Icons
- Total Income: account_balance_wallet
- Daily Income: today
- Monthly Income: calendar_month
- Add Income: add_circle
- History: history
- Statistics: bar_chart
- End Day: event_available
- Theme Toggle: light_mode/dark_mode
- Settings: settings

## Code Structure Template

```dart
import 'package:flutter/material.dart';
import '../services/firestore_service.dart';
import '../widgets/amount_formatter.dart';
import '../utils/constants.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final FirestoreService _firestoreService = FirestoreService();
  bool _isDarkMode = false;

  // Methods for theme toggle, end day, navigation

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(AppConstants.appName),
        actions: [
          // Theme toggle button
          // Settings button
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Total Income Card
            // Daily Income Card
            // Monthly Income Card
            // Quick Stats Row
            // Action Buttons Grid
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        // Add income action
      ),
    );
  }

  // Widget methods for cards and buttons
}
```

## Testing Checklist

- [ ] Total income displays correctly
- [ ] Daily income updates in real-time
- [ ] Monthly income shows current month data
- [ ] Entry count displays accurately
- [ ] Average per entry calculates correctly
- [ ] Theme toggle switches between light/dark mode
- [ ] End day confirmation dialog appears
- [ ] End day action completes successfully
- [ ] Loading states display properly
- [ ] Empty state shows when no data exists
- [ ] All buttons are responsive and accessible
- [ ] UI looks good in both light and dark themes
- [ ] Responsive design works on different screen sizes

## Future Enhancements

1. **Navigation Integration**
   - Connect Add Income button to actual income input screen
   - Connect History button to history screen
   - Connect Statistics button to statistics screen
   - Connect Settings button to settings screen

2. **Theme Persistence**
   - Save theme preference to SharedPreferences
   - Load theme preference on app startup

3. **Pull-to-Refresh**
   - Add pull-to-refresh functionality to reload data

4. **Notifications**
   - Show notification when end day is completed
   - Show notification when income targets are reached

5. **Animations**
   - Add smooth transitions between screens
   - Add animation when income cards update

6. **Offline Support**
   - Show offline indicator when no network
   - Cache income data locally using Hive
