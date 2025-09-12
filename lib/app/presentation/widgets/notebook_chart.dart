import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_dimensions.dart';

class NotebookDonutChart extends StatelessWidget {
  final List<ChartData> data;
  final double size;
  final String? centerText;
  final Color? centerTextColor;

  const NotebookDonutChart({
    super.key,
    required this.data,
    this.size = 200,
    this.centerText,
    this.centerTextColor,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: PieChart(
        PieChartData(
          sectionsSpace: 2,
          centerSpaceRadius: size * 0.4,
          sections: data.map((item) => _buildSection(item)).toList(),
        ),
      ),
    );
  }

  PieChartSectionData _buildSection(ChartData item) {
    return PieChartSectionData(
      color: item.color,
      value: item.value,
      title: item.label,
      radius: size * 0.35,
      titleStyle: const TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.bold,
        color: Colors.white,
      ),
    );
  }
}

class NotebookBarChart extends StatelessWidget {
  final List<BarChartData> data;
  final double height;
  final bool showValues;
  final Color? barColor;

  const NotebookBarChart({
    super.key,
    required this.data,
    this.height = 200,
    this.showValues = true,
    this.barColor,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: BarChart(
        BarChartData(
          alignment: BarChartAlignment.spaceAround,
          maxY: data.map((e) => e.value).reduce((a, b) => a > b ? a : b) * 1.2,
          barTouchData: BarTouchData(
            enabled: true,
            touchTooltipData: BarTouchTooltipData(
              tooltipBgColor: AppColors.card,
              tooltipRoundedRadius: AppDimensions.smallRadius,
              tooltipPadding: const EdgeInsets.all(AppDimensions.paddingSM),
            ),
          ),
          titlesData: FlTitlesData(
            show: true,
            rightTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            topTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  final index = value.toInt();
                  if (index >= 0 && index < data.length) {
                    return Text(
                      data[index].label,
                      style: const TextStyle(
                        color: AppColors.foreground,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    );
                  }
                  return const Text('');
                },
              ),
            ),
            leftTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
          ),
          borderData: FlBorderData(show: false),
          barGroups: data.map((item) => _buildBarGroup(item)).toList(),
        ),
      ),
    );
  }

  BarChartGroupData _buildBarGroup(BarChartData item) {
    return BarChartGroupData(
      x: data.indexOf(item),
      barRods: [
        BarChartRodData(
          toY: item.value,
          color: barColor ?? item.color,
          width: 20,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(AppDimensions.smallRadius),
            topRight: Radius.circular(AppDimensions.smallRadius),
          ),
        ),
      ],
    );
  }
}

class NotebookLineChart extends StatelessWidget {
  final List<LineChartData> data;
  final double height;
  final bool showDots;
  final Color? lineColor;

  const NotebookLineChart({
    super.key,
    required this.data,
    this.height = 200,
    this.showDots = true,
    this.lineColor,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: LineChart(
        LineChartData(
          gridData: const FlGridData(show: false),
          titlesData: FlTitlesData(
            show: true,
            rightTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            topTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  final index = value.toInt();
                  if (index >= 0 && index < data.length) {
                    return Text(
                      data[index].label,
                      style: const TextStyle(
                        color: AppColors.foreground,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    );
                  }
                  return const Text('');
                },
              ),
            ),
            leftTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
          ),
          borderData: FlBorderData(show: false),
          lineBarsData: [
            LineChartBarData(
              spots: data.map((item) => FlSpot(item.x, item.y)).toList(),
              isCurved: true,
              color: lineColor ?? AppColors.primary,
              barWidth: 3,
              isStrokeCapRound: true,
              dotData: FlDotData(
                show: showDots,
                getDotPainter: (spot, percent, barData, index) {
                  return FlDotCirclePainter(
                    radius: 4,
                    color: lineColor ?? AppColors.primary,
                    strokeWidth: 2,
                    strokeColor: Colors.white,
                  );
                },
              ),
              belowBarData: BarAreaData(
                show: true,
                color: (lineColor ?? AppColors.primary).withOpacity(0.1),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ChartData {
  final String label;
  final double value;
  final Color color;

  const ChartData({
    required this.label,
    required this.value,
    required this.color,
  });
}

class BarChartData {
  final String label;
  final double value;
  final Color color;

  const BarChartData({
    required this.label,
    required this.value,
    required this.color,
  });
}

class LineChartData {
  final String label;
  final double x;
  final double y;

  const LineChartData({
    required this.label,
    required this.x,
    required this.y,
  });
}
