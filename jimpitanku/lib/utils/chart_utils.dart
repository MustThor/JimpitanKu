import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

class ChartUtils {
  static LineChartData createLineChartData(
    List<FlSpot> spots,
    List<String> labels,
  ) {
    return LineChartData(
      lineBarsData: [
        LineChartBarData(
          spots: spots,
          isCurved: true,
          color: const Color(0xFF4CAF50),
          barWidth: 3,
          isStrokeCapRound: true,
          dotData: FlDotData(
            show: true,
            getDotPainter: (spot, percent, barData, index) =>
                FlDotCirclePainter(
              radius: 4,
              color: Colors.white,
              strokeWidth: 2,
              strokeColor: const Color(0xFF4CAF50),
            ),
          ),
          belowBarData: BarAreaData(
            show: true,
            color: const Color(0xFF4CAF50).withOpacity(0.3),
          ),
        ),
      ],
      minY: 0,
      titlesData: FlTitlesData(
        bottomTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 30,
            getTitlesWidget: (value, meta) {
              final index = value.toInt();
              if (index >= 0 && index < labels.length) {
                return Padding(
                  padding: const EdgeInsets.only(top: 8.0),
                  child: Text(
                    labels[index],
                    style: const TextStyle(
                      color: Color(0xFF67727d),
                      fontWeight: FontWeight.bold,
                      fontSize: 10,
                    ),
                  ),
                );
              }
              return const Text('');
            },
          ),
        ),
        leftTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 40,
            getTitlesWidget: (value, meta) {
              return Text(
                _formatCurrency(value.toInt()),
                style: const TextStyle(
                  color: Color(0xFF67727d),
                  fontWeight: FontWeight.bold,
                  fontSize: 10,
                ),
              );
            },
          ),
        ),
        topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
        rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
      ),
      gridData: FlGridData(
        show: true,
        drawVerticalLine: false,
        horizontalInterval: _calculateInterval(spots),
        getDrawingHorizontalLine: (value) {
          return FlLine(
            color: const Color(0xFF37434f).withOpacity(0.1),
            strokeWidth: 1,
          );
        },
      ),
      borderData: FlBorderData(
        show: true,
        border: Border.all(
          color: const Color(0xFF37434f).withOpacity(0.1),
        ),
      ),
    );
  }

  static BarChartData createBarChartData(
    List<BarChartGroupData> barGroups,
    List<String> labels,
  ) {
    return BarChartData(
      barGroups: barGroups,
      alignment: BarChartAlignment.spaceAround,
      titlesData: FlTitlesData(
        bottomTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 30,
            getTitlesWidget: (value, meta) {
              final index = value.toInt();
              if (index >= 0 && index < labels.length) {
                return Padding(
                  padding: const EdgeInsets.only(top: 8.0),
                  child: Text(
                    labels[index],
                    style: const TextStyle(
                      color: Color(0xFF67727d),
                      fontWeight: FontWeight.bold,
                      fontSize: 10,
                    ),
                  ),
                );
              }
              return const Text('');
            },
          ),
        ),
        leftTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 40,
            getTitlesWidget: (value, meta) {
              return Text(
                _formatCurrency(value.toInt()),
                style: const TextStyle(
                  color: Color(0xFF67727d),
                  fontWeight: FontWeight.bold,
                  fontSize: 10,
                ),
              );
            },
          ),
        ),
        topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
        rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
      ),
      gridData: FlGridData(
        show: true,
        drawVerticalLine: false,
        getDrawingHorizontalLine: (value) {
          return FlLine(
            color: const Color(0xFF37434f).withOpacity(0.1),
            strokeWidth: 1,
          );
        },
      ),
      borderData: FlBorderData(
        show: true,
        border: Border.all(
          color: const Color(0xFF37434f).withOpacity(0.1),
        ),
      ),
    );
  }

  static PieChartData createPieChartData(
    List<PieChartSectionData> sections,
  ) {
    return PieChartData(
      sectionsSpace: 2,
      centerSpaceRadius: 40,
      sections: sections,
      pieTouchData: PieTouchData(
        touchCallback: (FlTouchEvent event, pieTouchResponse) {},
      ),
    );
  }

  static List<PieChartSectionData> createPieSections(
    Map<String, double> data,
    List<Color> colors,
  ) {
    final total = data.values.reduce((a, b) => a + b);
    final sections = <PieChartSectionData>[];
    var index = 0;

    data.forEach((key, value) {
      final percentage = (value / total * 100);
      sections.add(
        PieChartSectionData(
          color: colors[index % colors.length],
          value: value,
          title: '${percentage.toStringAsFixed(1)}%',
          radius: 50,
          titleStyle: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      );
      index++;
    });

    return sections;
  }

  static String _formatCurrency(int value) {
    if (value >= 1000000) {
      return '${(value / 1000000).toStringAsFixed(1)}jt';
    } else if (value >= 1000) {
      return '${(value / 1000).toStringAsFixed(1)}rb';
    }
    return '${value}rb';
  }

  static double _calculateInterval(List<FlSpot> spots) {
    if (spots.isEmpty) return 10000;
    final values = spots.map((spot) => spot.y).toList();
    final max = values.reduce((a, b) => a > b ? a : b);
    final min = values.reduce((a, b) => a < b ? a : b);
    final range = max - min;
    if (range == 0) return 10000;
    final intervals = range / 5;
    return intervals < 1000 ? 1000 : intervals.roundToDouble();
  }
}
