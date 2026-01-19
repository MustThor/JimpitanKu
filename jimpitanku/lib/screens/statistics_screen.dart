import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../models/income_entry.dart';
import '../models/daily_summary.dart';
import '../models/monthly_summary.dart';
import '../services/firestore_service.dart';
import '../utils/chart_utils.dart';
import '../widgets/amount_formatter.dart';
import '../utils/constants.dart';

enum StatisticsPeriod { daily, monthly, yearly }

class StatisticsScreen extends StatefulWidget {
  const StatisticsScreen({super.key});

  @override
  State<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen> {
  final FirestoreService _firestoreService = FirestoreService();
  StatisticsPeriod _selectedPeriod = StatisticsPeriod.daily;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Statistik Pemasukan'),
        actions: [
          PopupMenuButton<StatisticsPeriod>(
            onSelected: (StatisticsPeriod result) {
              setState(() {
                _selectedPeriod = result;
              });
            },
            itemBuilder: (BuildContext context) =>
                <PopupMenuEntry<StatisticsPeriod>>[
              const PopupMenuItem<StatisticsPeriod>(
                value: StatisticsPeriod.daily,
                child: Text('Harian'),
              ),
              const PopupMenuItem<StatisticsPeriod>(
                value: StatisticsPeriod.monthly,
                child: Text('Bulanan'),
              ),
              const PopupMenuItem<StatisticsPeriod>(
                value: StatisticsPeriod.yearly,
                child: Text('Tahunan'),
              ),
            ],
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildSummaryCards(),
            const SizedBox(height: 24),
            _buildCharts(),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryCards() {
    switch (_selectedPeriod) {
      case StatisticsPeriod.daily:
        return _buildDailySummaryCards();
      case StatisticsPeriod.monthly:
        return _buildMonthlySummaryCards();
      case StatisticsPeriod.yearly:
        return _buildYearlySummaryCards();
    }
  }

  Widget _buildDailySummaryCards() {
    return StreamBuilder<List<IncomeEntry>>(
      stream: _firestoreService.getIncomeEntries(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return const Center(child: Text('Gagal memuat data'));
        }

        final entries = snapshot.data ?? [];
        if (entries.isEmpty) {
          return _buildEmptyState();
        }

        final totalAmount = entries.fold<double>(
          0,
          (sum, entry) => sum + entry.amount,
        );

        final average = entries.isNotEmpty ? totalAmount / entries.length : 0.0;

        // Find best day
        final groupedByDate = <DateTime, List<IncomeEntry>>{};
        for (final entry in entries) {
          final dateKey = DateTime(
            entry.date.year,
            entry.date.month,
            entry.date.day,
          );
          if (!groupedByDate.containsKey(dateKey)) {
            groupedByDate[dateKey] = [];
          }
          groupedByDate[dateKey]!.add(entry);
        }

        DateTime? bestDay;
        double bestDayAmount = 0;
        groupedByDate.forEach((date, dayEntries) {
          final dayTotal = dayEntries.fold<double>(
            0,
            (sum, entry) => sum + entry.amount,
          );
          if (dayTotal > bestDayAmount) {
            bestDayAmount = dayTotal;
            bestDay = date;
          }
        });

        return Column(
          children: [
            _SummaryCard(
              title: 'Total Pemasukan',
              value: AmountFormatter.formatCurrency(totalAmount),
              icon: Icons.account_balance_wallet,
              color: Colors.green,
            ),
            const SizedBox(height: 12),
            _SummaryCard(
              title: 'Rata-rata Harian',
              value: AmountFormatter.formatCompact(average),
              icon: Icons.trending_up,
              color: Colors.blue,
            ),
            const SizedBox(height: 12),
            _SummaryCard(
              title: 'Jumlah Transaksi',
              value: '${entries.length}',
              icon: Icons.receipt_long,
              color: Colors.orange,
            ),
            const SizedBox(height: 12),
            if (bestDay != null)
              _SummaryCard(
                title: 'Hari Terbaik',
                value: DateFormat(AppConstants.dateFormat).format(bestDay!),
                icon: Icons.star,
                color: Colors.purple,
              ),
          ],
        );
      },
    );
  }

  Widget _buildMonthlySummaryCards() {
    return StreamBuilder<List<MonthlySummary>>(
      stream: _firestoreService.getMonthlySummaries(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return const Center(child: Text('Gagal memuat data'));
        }

        final summaries = snapshot.data ?? [];
        if (summaries.isEmpty) {
          return _buildEmptyState();
        }

        final totalAmount = summaries.fold<double>(
          0,
          (sum, summary) => sum + summary.totalAmount,
        );

        final average =
            summaries.isNotEmpty ? totalAmount / summaries.length : 0.0;

        // Find best month
        MonthlySummary? bestMonth;
        double bestMonthAmount = 0;
        for (final summary in summaries) {
          if (summary.totalAmount > bestMonthAmount) {
            bestMonthAmount = summary.totalAmount;
            bestMonth = summary;
          }
        }

        return Column(
          children: [
            _SummaryCard(
              title: 'Total Pemasukan',
              value: AmountFormatter.formatCurrency(totalAmount),
              icon: Icons.account_balance_wallet,
              color: Colors.green,
            ),
            const SizedBox(height: 12),
            _SummaryCard(
              title: 'Rata-rata Bulanan',
              value: AmountFormatter.formatCompact(average),
              icon: Icons.trending_up,
              color: Colors.blue,
            ),
            const SizedBox(height: 12),
            _SummaryCard(
              title: 'Jumlah Bulan',
              value: '${summaries.length}',
              icon: Icons.calendar_month,
              color: Colors.orange,
            ),
            const SizedBox(height: 12),
            if (bestMonth != null)
              _SummaryCard(
                title: 'Bulan Terbaik',
                value: '${bestMonth!.monthName} ${bestMonth!.year}',
                icon: Icons.star,
                color: Colors.purple,
              ),
          ],
        );
      },
    );
  }

  Widget _buildYearlySummaryCards() {
    return StreamBuilder<List<MonthlySummary>>(
      stream: _firestoreService.getMonthlySummaries(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return const Center(child: Text('Gagal memuat data'));
        }

        final summaries = snapshot.data ?? [];
        if (summaries.isEmpty) {
          return _buildEmptyState();
        }

        // Group by year
        final groupedByYear = <int, List<MonthlySummary>>{};
        for (final summary in summaries) {
          if (!groupedByYear.containsKey(summary.year)) {
            groupedByYear[summary.year] = [];
          }
          groupedByYear[summary.year]!.add(summary);
        }

        final years = groupedByYear.keys.toList()..sort();
        if (years.isEmpty) {
          return _buildEmptyState();
        }

        final totalAmount = summaries.fold<double>(
          0,
          (sum, summary) => sum + summary.totalAmount,
        );

        final average = years.isNotEmpty ? totalAmount / years.length : 0.0;

        // Find best year
        int? bestYear;
        double bestYearAmount = 0;
        groupedByYear.forEach((year, yearSummaries) {
          final yearTotal = yearSummaries.fold<double>(
            0,
            (sum, summary) => sum + summary.totalAmount,
          );
          if (yearTotal > bestYearAmount) {
            bestYearAmount = yearTotal;
            bestYear = year;
          }
        });

        return Column(
          children: [
            _SummaryCard(
              title: 'Total Pemasukan',
              value: AmountFormatter.formatCurrency(totalAmount),
              icon: Icons.account_balance_wallet,
              color: Colors.green,
            ),
            const SizedBox(height: 12),
            _SummaryCard(
              title: 'Rata-rata Tahunan',
              value: AmountFormatter.formatCompact(average),
              icon: Icons.trending_up,
              color: Colors.blue,
            ),
            const SizedBox(height: 12),
            _SummaryCard(
              title: 'Jumlah Tahun',
              value: '${years.length}',
              icon: Icons.calendar_today,
              color: Colors.orange,
            ),
            const SizedBox(height: 12),
            if (bestYear != null)
              _SummaryCard(
                title: 'Tahun Terbaik',
                value: '$bestYear',
                icon: Icons.star,
                color: Colors.purple,
              ),
          ],
        );
      },
    );
  }

  Widget _buildCharts() {
    switch (_selectedPeriod) {
      case StatisticsPeriod.daily:
        return _buildDailyCharts();
      case StatisticsPeriod.monthly:
        return _buildMonthlyCharts();
      case StatisticsPeriod.yearly:
        return _buildYearlyCharts();
    }
  }

  Widget _buildDailyCharts() {
    return StreamBuilder<List<IncomeEntry>>(
      stream: _firestoreService.getIncomeEntries(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError ||
            snapshot.data == null ||
            snapshot.data!.isEmpty) {
          return const SizedBox.shrink();
        }

        final entries = snapshot.data!;

        // Group by date
        final groupedByDate = <DateTime, List<IncomeEntry>>{};
        for (final entry in entries) {
          final dateKey = DateTime(
            entry.date.year,
            entry.date.month,
            entry.date.day,
          );
          if (!groupedByDate.containsKey(dateKey)) {
            groupedByDate[dateKey] = [];
          }
          groupedByDate[dateKey]!.add(entry);
        }

        final sortedDates = groupedByDate.keys.toList()..sort();
        final spots = <FlSpot>[];
        final labels = <String>[];

        for (int i = 0; i < sortedDates.length && i < 30; i++) {
          final date = sortedDates[i];
          final dayTotal = groupedByDate[date]!.fold<double>(
            0,
            (sum, entry) => sum + entry.amount,
          );
          spots.add(FlSpot(i.toDouble(), dayTotal));
          labels.add(DateFormat('dd/MM').format(date));
        }

        return Column(
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Tren Pemasukan (30 Hari Terakhir)',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      height: 250,
                      child: LineChart(
                        ChartUtils.createLineChartData(spots, labels),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildMonthlyCharts() {
    return StreamBuilder<List<MonthlySummary>>(
      stream: _firestoreService.getMonthlySummaries(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError ||
            snapshot.data == null ||
            snapshot.data!.isEmpty) {
          return const SizedBox.shrink();
        }

        final summaries = snapshot.data!;
        final sortedSummaries = summaries
          ..sort((a, b) {
            if (a.year != b.year) return a.year.compareTo(b.year);
            return a.month.compareTo(b.month);
          });

        final barGroups = <BarChartGroupData>[];
        final labels = <String>[];

        for (int i = 0; i < sortedSummaries.length && i < 12; i++) {
          final summary = sortedSummaries[i];
          barGroups.add(
            BarChartGroupData(
              x: i,
              barRods: [
                BarChartRodData(
                  toY: summary.totalAmount,
                  color: const Color(0xFF4CAF50),
                  width: 16,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(4),
                    topRight: Radius.circular(4),
                  ),
                ),
              ],
            ),
          );
          labels.add('${summary.month}/${summary.year}');
        }

        return Column(
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Perbandingan Bulanan',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      height: 250,
                      child: BarChart(
                        ChartUtils.createBarChartData(barGroups, labels),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildYearlyCharts() {
    return StreamBuilder<List<MonthlySummary>>(
      stream: _firestoreService.getMonthlySummaries(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError ||
            snapshot.data == null ||
            snapshot.data!.isEmpty) {
          return const SizedBox.shrink();
        }

        final summaries = snapshot.data!;

        // Group by year
        final groupedByYear = <int, List<MonthlySummary>>{};
        for (final summary in summaries) {
          if (!groupedByYear.containsKey(summary.year)) {
            groupedByYear[summary.year] = [];
          }
          groupedByYear[summary.year]!.add(summary);
        }

        final years = groupedByYear.keys.toList()..sort();
        final barGroups = <BarChartGroupData>[];
        final labels = <String>[];

        for (int i = 0; i < years.length; i++) {
          final year = years[i];
          final yearTotal = groupedByYear[year]!.fold<double>(
            0,
            (sum, summary) => sum + summary.totalAmount,
          );
          barGroups.add(
            BarChartGroupData(
              x: i,
              barRods: [
                BarChartRodData(
                  toY: yearTotal,
                  color: const Color(0xFF4CAF50),
                  width: 16,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(4),
                    topRight: Radius.circular(4),
                  ),
                ),
              ],
            ),
          );
          labels.add('$year');
        }

        return Column(
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Perbandingan Tahunan',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      height: 250,
                      child: BarChart(
                        ChartUtils.createBarChartData(barGroups, labels),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.bar_chart,
            size: 64,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            'Belum ada data statistik',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          Text(
            'Tambahkan pemasukan untuk melihat statistik',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.grey[600],
                ),
          ),
        ],
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _SummaryCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            Icon(
              icon,
              size: 32,
              color: color,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.grey[600],
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    value,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: color,
                        ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
