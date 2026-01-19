import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/income_entry.dart';
import '../models/daily_summary.dart';
import '../services/firestore_service.dart';
import '../services/export_service.dart';
import '../widgets/amount_formatter.dart';
import '../utils/constants.dart';
import 'income_input_screen.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final FirestoreService _firestoreService = FirestoreService();
  final ExportService _exportService = ExportService();

  DateTime? _startDate;
  DateTime? _endDate;
  bool _isFiltering = false;
  bool _isExporting = false;

  @override
  void initState() {
    super.initState();
    print('[DEBUG UI] HistoryScreen initialized');
    print(
        '[DEBUG UI] HistoryScreen is reading data from FIRESTORE (cloud database)');
    print(
        '[DEBUG UI] This is different from the backup system which uses HIVE (local storage)');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Riwayat Pemasukan'),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: _showFilterDialog,
            tooltip: 'Filter',
          ),
          PopupMenuButton<String>(
            onSelected: (String result) async {
              if (result == 'export_csv') {
                await _exportData(ExportFormat.csv);
              } else if (result == 'export_pdf') {
                await _exportData(ExportFormat.pdf);
              }
            },
            itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
              const PopupMenuItem<String>(
                value: 'export_csv',
                child: Row(
                  children: [
                    Icon(Icons.description),
                    SizedBox(width: 8),
                    Text('Export CSV'),
                  ],
                ),
              ),
              const PopupMenuItem<String>(
                value: 'export_pdf',
                child: Row(
                  children: [
                    Icon(Icons.picture_as_pdf),
                    SizedBox(width: 8),
                    Text('Export PDF'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: StreamBuilder<List<IncomeEntry>>(
        stream: _firestoreService.getIncomeEntries(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 64, color: Colors.red),
                  const SizedBox(height: 16),
                  Text('Gagal memuat data: ${snapshot.error}'),
                ],
              ),
            );
          }

          final entries = snapshot.data ?? [];

          // DIAGNOSTIC: Log isSynced status for all entries
          print('[DEBUG HISTORY] Displaying ${entries.length} income entries');
          final syncedCount = entries.where((e) => e.isSynced).length;
          final notSyncedCount = entries.where((e) => !e.isSynced).length;
          print('[DEBUG HISTORY] Current isSynced status:');
          print(
              '[DEBUG HISTORY]   - Synced (green cloud icon): $syncedCount entries');
          print(
              '[DEBUG HISTORY]   - Not synced (orange cloud icon): $notSyncedCount entries');

          // Apply date filter if active
          List<IncomeEntry> filteredEntries = entries;
          if (_startDate != null || _endDate != null) {
            filteredEntries = entries.where((entry) {
              if (_startDate != null && entry.date.isBefore(_startDate!)) {
                return false;
              }
              if (_endDate != null && entry.date.isAfter(_endDate!)) {
                return false;
              }
              return true;
            }).toList();
          }

          if (filteredEntries.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.receipt_long,
                    size: 64,
                    color: Colors.grey[400],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Belum ada pemasukan',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Tekan tombol + untuk menambahkan pemasukan pertama',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Colors.grey[600],
                        ),
                  ),
                ],
              ),
            );
          }

          // Group entries by date
          final groupedEntries = _groupEntriesByDate(filteredEntries);

          return RefreshIndicator(
            onRefresh: () async {
              setState(() {});
            },
            child: ListView.builder(
              itemCount: groupedEntries.length,
              itemBuilder: (context, index) {
                final date = groupedEntries.keys.elementAt(index);
                final entriesForDate = groupedEntries[date]!;

                return _DailySummaryCard(
                  date: date,
                  entries: entriesForDate,
                  onTap: (entry) => _navigateToEdit(entry),
                );
              },
            ),
          );
        },
      ),
    );
  }

  Map<DateTime, List<IncomeEntry>> _groupEntriesByDate(
      List<IncomeEntry> entries) {
    final grouped = <DateTime, List<IncomeEntry>>{};
    for (final entry in entries) {
      final dateKey = DateTime(
        entry.date.year,
        entry.date.month,
        entry.date.day,
      );
      if (!grouped.containsKey(dateKey)) {
        grouped[dateKey] = [];
      }
      grouped[dateKey]!.add(entry);
    }
    return grouped;
  }

  void _showFilterDialog() {
    final startDateController = TextEditingController(
      text: _startDate != null
          ? DateFormat('yyyy-MM-dd').format(_startDate!)
          : '',
    );
    final endDateController = TextEditingController(
      text: _endDate != null ? DateFormat('yyyy-MM-dd').format(_endDate!) : '',
    );

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Filter Tanggal'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: startDateController,
              decoration: const InputDecoration(
                labelText: 'Tanggal Mulai',
                hintText: 'YYYY-MM-DD',
                prefixIcon: Icon(Icons.calendar_today),
              ),
              keyboardType: TextInputType.datetime,
              onTap: () async {
                final DateTime? picked = await showDatePicker(
                  context: context,
                  initialDate: _startDate ?? DateTime.now(),
                  firstDate: DateTime(2020),
                  lastDate: DateTime.now(),
                );
                if (picked != null) {
                  startDateController.text =
                      DateFormat('yyyy-MM-dd').format(picked!);
                }
              },
            ),
            const SizedBox(height: 16),
            TextField(
              controller: endDateController,
              decoration: const InputDecoration(
                labelText: 'Tanggal Akhir',
                hintText: 'YYYY-MM-DD',
                prefixIcon: Icon(Icons.calendar_today),
              ),
              keyboardType: TextInputType.datetime,
              onTap: () async {
                final DateTime? picked = await showDatePicker(
                  context: context,
                  initialDate: _endDate ?? DateTime.now(),
                  firstDate: DateTime(2020),
                  lastDate: DateTime.now(),
                );
                if (picked != null) {
                  endDateController.text =
                      DateFormat('yyyy-MM-dd').format(picked!);
                }
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
            },
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () {
              setState(() {
                _startDate = null;
                _endDate = null;
              });
              Navigator.of(context).pop();
            },
            child: const Text('Reset'),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                if (startDateController.text.isNotEmpty) {
                  _startDate =
                      DateFormat('yyyy-MM-dd').parse(startDateController.text);
                } else {
                  _startDate = null;
                }
                if (endDateController.text.isNotEmpty) {
                  _endDate =
                      DateFormat('yyyy-MM-dd').parse(endDateController.text);
                } else {
                  _endDate = null;
                }
              });
              Navigator.of(context).pop();
            },
            child: const Text('Terapkan'),
          ),
        ],
      ),
    );
  }

  Future<void> _exportData(ExportFormat format) async {
    setState(() {
      _isExporting = true;
    });

    try {
      final entries = await _firestoreService.getIncomeEntries().first;

      if (entries.isEmpty) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Tidak ada data untuk diexport'),
              backgroundColor: Colors.orange,
            ),
          );
        }
        setState(() {
          _isExporting = false;
        });
        return;
      }

      final fileName =
          'pemasukan_${DateFormat('yyyyMMdd_HHmmss').format(DateTime.now())}';

      if (format == ExportFormat.csv) {
        final csvData = await _exportService.exportToCSV(entries);
        await _exportService.shareCSV(csvData, fileName);
      } else {
        final pdfData = await _exportService.exportToPDF(
          entries,
          title: 'Laporan Pemasukan',
        );
        await _exportService.sharePDF(pdfData, fileName);
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
                'Export ${format == ExportFormat.csv ? 'CSV' : 'PDF'} berhasil!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal export: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isExporting = false;
        });
      }
    }
  }

  Future<void> _navigateToEdit(IncomeEntry entry) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => IncomeInputScreen(entry: entry),
      ),
    );

    if (result == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pemasukan berhasil diperbarui!'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }
}

class _DailySummaryCard extends StatelessWidget {
  final DateTime date;
  final List<IncomeEntry> entries;
  final Function(IncomeEntry) onTap;

  const _DailySummaryCard({
    required this.date,
    required this.entries,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final totalAmount = entries.fold<double>(
      0,
      (sum, entry) => sum + entry.amount,
    );

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: ExpansionTile(
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              DateFormat(AppConstants.dateFormat).format(date),
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            Text(
              AmountFormatter.formatCurrency(totalAmount),
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
          ],
        ),
        subtitle: Text('${entries.length} transaksi'),
        children: [
          ...entries.map((entry) => ListTile(
                title: Text(
                  AmountFormatter.formatCurrency(entry.amount),
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text(
                  entry.description ?? 'Tidak ada keterangan',
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (entry.isSynced)
                      const Icon(
                        Icons.cloud_done,
                        size: 16,
                        color: Colors.green,
                      )
                    else
                      const Icon(
                        Icons.cloud_off,
                        size: 16,
                        color: Colors.orange,
                      ),
                    const SizedBox(width: 8),
                    const Icon(Icons.chevron_right),
                  ],
                ),
                onTap: () => onTap(entry),
              )),
        ],
      ),
    );
  }
}
