import 'package:flutter/material.dart';
import '../services/firestore_service.dart';
import '../models/income_entry.dart';
import '../widgets/amount_formatter.dart';
import '../utils/constants.dart';
import '../services/theme_service.dart';
import '../services/notification_service.dart';
import '../services/backup_service.dart';
import 'income_input_screen.dart';
import 'history_screen.dart';
import 'statistics_screen.dart';
import 'backup_restore_screen.dart';

class HomeScreen extends StatefulWidget {
  final Function(ThemeMode) onThemeChanged;
  final ThemeMode currentThemeMode;

  const HomeScreen({
    super.key,
    required this.onThemeChanged,
    required this.currentThemeMode,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final FirestoreService _firestoreService = FirestoreService();
  final NotificationService _notificationService = NotificationService();
  final BackupService _backupService = BackupService();

  // State to track backup status
  int _backupCount = 0;

  @override
  void initState() {
    super.initState();
    print('[DEBUG UI] HomeScreen initialized');
    print(
        '[DEBUG UI] HomeScreen is reading data from FIRESTORE (cloud database)');
    print(
        '[DEBUG UI] This is different from the backup system which uses HIVE (local storage)');

    // Check backup status on initialization
    _checkBackupStatus();
  }

  /// Check backup status and update state
  Future<void> _checkBackupStatus() async {
    print('[DEBUG BACKUP ICON] Checking backup status...');
    try {
      final backups = await _backupService.getBackupList();
      final count = backups.length;
      print('[DEBUG BACKUP ICON] Found $count backup(s)');

      if (mounted) {
        setState(() {
          _backupCount = count;
        });
        print('[DEBUG BACKUP ICON] Backup count updated to: $_backupCount');
      }
    } catch (e) {
      print('[DEBUG BACKUP ICON] Error checking backup status: $e');
    }
  }

  void _toggleTheme() {
    print(
        '[DEBUG] Toggle theme pressed. Current theme: ${widget.currentThemeMode}');

    // Toggle between light and dark mode
    final newThemeMode = widget.currentThemeMode == ThemeMode.light
        ? ThemeMode.dark
        : ThemeMode.light;

    print('[DEBUG] Switching to theme mode: $newThemeMode');
    widget.onThemeChanged(newThemeMode);
  }

  void _showEndDayDialog() {
    final now = DateTime.now();
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Akhiri Hari Ini'),
          content: Text(
            'Apakah Anda yakin ingin mengakhiri hari ini (${now.day}/${now.month}/${now.year})? '
            'Semua pemasukan hari ini akan diarsipkan.',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () async {
                Navigator.of(context).pop();
                await _performEndDay();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange,
                foregroundColor: Colors.white,
              ),
              child: const Text('Ya, Akhiri Hari Ini'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _performEndDay() async {
    try {
      await _firestoreService.endDay(DateTime.now());

      // Show notification
      await _notificationService.showEndDayNotification(
        date: DateTime.now(),
        totalAmount:
            await _firestoreService.getDailyIncome(DateTime.now()).first,
        entryCount: (await _firestoreService
                .getIncomeEntriesByDate(DateTime.now())
                .first)
            .length,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Hari berhasil diakhiri!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal mengakhiri hari: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _navigateToAddIncome() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const IncomeInputScreen(),
      ),
    );

    if (result == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pemasukan berhasil ditambahkan!'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  void _navigateToHistory() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const HistoryScreen(),
      ),
    );
  }

  void _navigateToStatistics() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const StatisticsScreen(),
      ),
    );
  }

  void _navigateToSettings() async {
    print('[DEBUG BACKUP ICON] Navigating to BackupRestoreScreen...');
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const BackupRestoreScreen(),
      ),
    );
    print('[DEBUG BACKUP ICON] Returned from BackupRestoreScreen');

    // Check backup status after returning
    await _checkBackupStatus();
  }

  Future<void> _testFirestoreConnection() async {
    print('[DEBUG] Testing Firestore connection...');
    final scaffoldMessenger = ScaffoldMessenger.of(context);

    try {
      await _firestoreService.testFirestoreConnection();
      if (mounted) {
        scaffoldMessenger.showSnackBar(
          const SnackBar(
            content: Text(
                '✅ Firestore connection test completed! Check console for details.'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 5),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        scaffoldMessenger.showSnackBar(
          SnackBar(
            content: Text('❌ Firestore test failed: $e'),
            backgroundColor: Colors.red,
            duration: Duration(seconds: 5),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(AppConstants.appName),
        actions: [
          IconButton(
            icon: Icon(widget.currentThemeMode == ThemeMode.dark
                ? Icons.light_mode
                : Icons.dark_mode),
            onPressed: _toggleTheme,
            tooltip: widget.currentThemeMode == ThemeMode.dark
                ? 'Mode Terang'
                : 'Mode Gelap',
          ),
          // Backup icon - changes based on _backupCount
          // Shows Icons.backup when backups exist, Icons.settings_backup_restore when no backups
          IconButton(
            icon: Icon(
              _backupCount > 0 ? Icons.backup : Icons.settings_backup_restore,
              color: _backupCount > 0 ? Colors.green : Colors.grey,
            ),
            onPressed: _navigateToSettings,
            tooltip: _backupCount > 0
                ? 'Backup & Restore ($_backupCount backup tersedia)'
                : 'Backup & Restore (Belum ada backup)',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Total Income Card
            StreamBuilder<double>(
              stream: _firestoreService.getTotalIncome(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const _IncomeCard(
                    title: 'Total Pemasukan',
                    amount: '...',
                    subtitle: 'Memuat...',
                    icon: Icons.account_balance_wallet,
                    color: Colors.green,
                  );
                }
                if (snapshot.hasError) {
                  return _IncomeCard(
                    title: 'Total Pemasukan',
                    amount: 'Error',
                    subtitle: 'Gagal memuat data',
                    icon: Icons.account_balance_wallet,
                    color: Colors.green,
                  );
                }
                final totalIncome = snapshot.data ?? 0.0;
                return _IncomeCard(
                  title: 'Total Pemasukan',
                  amount: AmountFormatter.formatCurrency(totalIncome),
                  subtitle: 'Semua waktu',
                  icon: Icons.account_balance_wallet,
                  color: Colors.green,
                );
              },
            ),
            const SizedBox(height: 16),

            // Monthly Income Card
            StreamBuilder<double>(
              stream: _firestoreService.getMonthlyIncome(
                DateTime.now().year,
                DateTime.now().month,
              ),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const _IncomeCard(
                    title: 'Pemasukan Bulan Ini',
                    amount: '...',
                    subtitle: 'Memuat...',
                    icon: Icons.calendar_month,
                    color: Colors.orange,
                  );
                }
                if (snapshot.hasError) {
                  return _IncomeCard(
                    title: 'Pemasukan Bulan Ini',
                    amount: 'Error',
                    subtitle: 'Gagal memuat data',
                    icon: Icons.calendar_month,
                    color: Colors.orange,
                  );
                }
                final monthlyIncome = snapshot.data ?? 0.0;
                return _IncomeCard(
                  title: 'Pemasukan Bulan Ini',
                  amount: AmountFormatter.formatCurrency(monthlyIncome),
                  subtitle:
                      'Bulan ${DateTime.now().month}/${DateTime.now().year}',
                  icon: Icons.calendar_month,
                  color: Colors.orange,
                );
              },
            ),
            const SizedBox(height: 16),

            // Daily Income Card
            StreamBuilder<double>(
              stream: _firestoreService.getDailyIncome(DateTime.now()),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const _IncomeCard(
                    title: 'Pemasukan Hari Ini',
                    amount: '...',
                    subtitle: 'Memuat...',
                    icon: Icons.today,
                    color: Colors.blue,
                  );
                }
                if (snapshot.hasError) {
                  return _IncomeCard(
                    title: 'Pemasukan Hari Ini',
                    amount: 'Error',
                    subtitle: 'Gagal memuat data',
                    icon: Icons.today,
                    color: Colors.blue,
                  );
                }
                final dailyIncome = snapshot.data ?? 0.0;
                return StreamBuilder<List<IncomeEntry>>(
                  stream:
                      _firestoreService.getIncomeEntriesByDate(DateTime.now()),
                  builder: (context, entriesSnapshot) {
                    final entryCount = entriesSnapshot.data?.length ?? 0;
                    return _IncomeCard(
                      title: 'Pemasukan Hari Ini',
                      amount: AmountFormatter.formatCurrency(dailyIncome),
                      subtitle: '$entryCount transaksi hari ini',
                      icon: Icons.today,
                      color: Colors.blue,
                    );
                  },
                );
              },
            ),
            const SizedBox(height: 24),

            // Quick Stats Row
            StreamBuilder<double>(
              stream: _firestoreService.getDailyIncome(DateTime.now()),
              builder: (context, snapshot) {
                final dailyIncome = snapshot.data ?? 0.0;
                return StreamBuilder<List<IncomeEntry>>(
                  stream:
                      _firestoreService.getIncomeEntriesByDate(DateTime.now()),
                  builder: (context, entriesSnapshot) {
                    final entryCount = entriesSnapshot.data?.length ?? 0;
                    final average =
                        entryCount > 0 ? dailyIncome / entryCount : 0.0;

                    return Row(
                      children: [
                        Expanded(
                          child: _QuickStatCard(
                            title: 'Transaksi',
                            value: entryCount.toString(),
                            icon: Icons.receipt_long,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _QuickStatCard(
                            title: 'Rata-rata',
                            value: AmountFormatter.formatCompact(average),
                            icon: Icons.trending_up,
                          ),
                        ),
                      ],
                    );
                  },
                );
              },
            ),
            const SizedBox(height: 24),

            // Action Buttons Grid
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              children: [
                _ActionButton(
                  icon: Icons.add_circle,
                  label: 'Tambah Pemasukan',
                  color: Colors.green,
                  onTap: _navigateToAddIncome,
                ),
                _ActionButton(
                  icon: Icons.history,
                  label: 'Riwayat',
                  color: Colors.blue,
                  onTap: _navigateToHistory,
                ),
                _ActionButton(
                  icon: Icons.bar_chart,
                  label: 'Statistik',
                  color: Colors.purple,
                  onTap: _navigateToStatistics,
                ),
                _ActionButton(
                  icon: Icons.event_available,
                  label: 'End Day',
                  color: Colors.orange,
                  onTap: _showEndDayDialog,
                ),
              ],
            ),
            const SizedBox(height: 12),
            // Firestore Diagnostic Button
            ElevatedButton.icon(
              onPressed: _testFirestoreConnection,
              icon: const Icon(Icons.bug_report),
              label: const Text('Test Firestore Connection'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.grey,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _navigateToAddIncome,
        icon: const Icon(Icons.add),
        label: const Text('Tambah'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
      ),
    );
  }
}

class _IncomeCard extends StatelessWidget {
  final String title;
  final String amount;
  final String subtitle;
  final IconData icon;
  final Color color;

  const _IncomeCard({
    required this.title,
    required this.amount,
    required this.subtitle,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  icon,
                  color: color,
                  size: 24,
                ),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              amount,
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickStatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;

  const _QuickStatCard({
    required this.title,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 1,
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  icon,
                  size: 16,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 4),
                Text(
                  title,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Card(
        elevation: 2,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 32,
                color: color,
              ),
              const SizedBox(height: 8),
              Text(
                label,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
