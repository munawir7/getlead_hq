import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:getlead_hq/core/constants/app_colors.dart';
import 'package:getlead_hq/core/constants/app_sizes.dart' show AppGap;
import 'package:getlead_hq/core/constants/app_strings.dart';
import 'package:getlead_hq/core/theme/app_text_styles.dart';
import 'package:getlead_hq/core/utils/date_helper.dart';
import 'package:getlead_hq/core/widgets/app_card.dart';
import 'package:getlead_hq/core/widgets/app_loader.dart';
import 'package:intl/intl.dart';

const double _chartHeight = 200;
const double _leftAxisSpace = 28;
const double _axisNameSpace = 18;
final TextStyle _axisStyle = AppTextStyles.tileLabel.copyWith(letterSpacing: 0, fontSize: 10);
final List<String> _monthLabels = [
  for (var m = 1; m <= 12; m++) DateFormat('MMM').format(DateTime(2000, m)),
];

/// Card with a title, an optional control (year / month selector) and a
/// chart that fades with a loader while new data loads.
class ChartCard extends StatelessWidget {
  final String title;
  final Widget? trailing;
  final Widget? subHeader;
  final bool isLoading;
  final Widget chart;

  const ChartCard({
    super.key,
    required this.title,
    required this.chart,
    this.trailing,
    this.subHeader,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    final control = trailing;
    final sub = subHeader;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(title, style: AppTextStyles.sectionTitle)),
              if (control != null) control,
            ],
          ),
          if (sub != null) ...[AppGap.h12, sub],
          AppGap.h16,
          SizedBox(
            height: _chartHeight,
            child: Stack(
              alignment: Alignment.center,
              children: [
                AnimatedOpacity(
                  opacity: isLoading ? 0.3 : 1,
                  duration: const Duration(milliseconds: 150),
                  child: chart,
                ),
                if (isLoading) const AppLoader(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Daily worked hours for one month (bars), labels every 3 days.
class WorkingHoursChart extends StatelessWidget {
  final DateTime month;
  final Map<int, double> dailyHours;

  const WorkingHoursChart({super.key, required this.month, required this.dailyHours});

  @override
  Widget build(BuildContext context) {
    final daysInMonth = DateTime(month.year, month.month + 1, 0).day;
    final maxHours = dailyHours.values.fold<double>(0, math.max);
    final maxY = math.max(1, maxHours.ceil() + 1).toDouble();

    return BarChart(
      BarChartData(
        maxY: maxY,
        minY: 0,
        alignment: BarChartAlignment.spaceBetween,
        barGroups: [
          for (var day = 1; day <= daysInMonth; day++)
            BarChartGroupData(
              x: day,
              barRods: [
                BarChartRodData(
                  toY: dailyHours[day] ?? 0,
                  width: 5,
                  color: AppColors.primary,
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(2)),
                ),
              ],
            ),
        ],
        titlesData: _titles(
          leftName: AppStrings.hoursAxis,
          leftInterval: _niceInterval(maxY),
          bottom: (value) {
            final day = value.toInt();
            return (day - 1) % 3 == 0 ? '$day' : '';
          },
        ),
        gridData: _grid(_niceInterval(maxY)),
        borderData: _border,
        barTouchData: BarTouchData(
          touchTooltipData: BarTouchTooltipData(
            getTooltipColor: (_) => AppColors.dark,
            getTooltipItem: (group, _, rod, _) => BarTooltipItem(
              '${AppStrings.dayLabel(group.x)}\n'
              '${formatDuration(Duration(minutes: (rod.toY * 60).round()))}',
              const TextStyle(color: AppColors.white, fontWeight: FontWeight.w600, fontSize: 12),
            ),
          ),
        ),
      ),
    );
  }
}

/// Days present per month for a year (bars).
class MonthlyAttendanceChart extends StatelessWidget {
  final List<int> values;

  const MonthlyAttendanceChart({super.key, required this.values});

  @override
  Widget build(BuildContext context) {
    final maxValue = values.fold<int>(0, math.max);
    // Round up to a multiple of 5 (22 -> 25), like the web chart.
    final maxY = math.max(5, ((maxValue + 1) / 5).ceil() * 5).toDouble();

    return BarChart(
      BarChartData(
        maxY: maxY,
        minY: 0,
        barGroups: [
          for (var i = 0; i < 12; i++)
            BarChartGroupData(
              x: i,
              barRods: [
                BarChartRodData(
                  toY: (i < values.length ? values[i] : 0).toDouble(),
                  width: 12,
                  color: AppColors.primary,
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(3)),
                ),
              ],
            ),
        ],
        titlesData: _titles(
          leftName: AppStrings.daysPresent,
          leftInterval: 5,
          bottom: (value) => _monthLabel(value.toInt()),
        ),
        gridData: _grid(5),
        borderData: _border,
        barTouchData: BarTouchData(
          touchTooltipData: BarTouchTooltipData(
            getTooltipColor: (_) => AppColors.dark,
            getTooltipItem: (group, _, rod, _) => BarTooltipItem(
              '${_monthLabel(group.x)}: ${rod.toY.toInt()}',
              const TextStyle(color: AppColors.white, fontWeight: FontWeight.w600, fontSize: 12),
            ),
          ),
        ),
      ),
    );
  }
}

/// Leave days per month for a year (line with dots).
class MonthlyLeaveChart extends StatelessWidget {
  final List<int> values;

  const MonthlyLeaveChart({super.key, required this.values});

  @override
  Widget build(BuildContext context) {
    final maxValue = values.fold<int>(0, math.max);
    final maxY = math.max(1, maxValue + 1).toDouble();

    return LineChart(
      LineChartData(
        minX: 0,
        maxX: 11,
        minY: 0,
        maxY: maxY,
        lineBarsData: [
          LineChartBarData(
            spots: [
              for (var i = 0; i < 12; i++)
                FlSpot(i.toDouble(), (i < values.length ? values[i] : 0).toDouble()),
            ],
            color: AppColors.primary,
            barWidth: 2,
            dotData: FlDotData(
              getDotPainter: (_, _, _, _) =>
                  FlDotCirclePainter(radius: 3.5, color: AppColors.primary, strokeWidth: 0),
            ),
          ),
        ],
        titlesData: _titles(
          leftName: AppStrings.leaveDaysAxis,
          leftInterval: _niceInterval(maxY),
          bottom: (value) => value == value.roundToDouble() ? _monthLabel(value.toInt()) : '',
        ),
        gridData: _grid(_niceInterval(maxY)),
        borderData: _border,
        lineTouchData: LineTouchData(
          touchTooltipData: LineTouchTooltipData(
            getTooltipColor: (_) => AppColors.dark,
            getTooltipItems: (spots) => [
              for (final s in spots)
                LineTooltipItem(
                  '${_monthLabel(s.x.toInt())}: ${s.y.toInt()}',
                  const TextStyle(
                    color: AppColors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

String _monthLabel(int index) => index >= 0 && index < 12 ? _monthLabels[index] : '';

/// About four labels on the left axis.
double _niceInterval(double maxY) => maxY <= 4 ? 1 : (maxY / 4).ceilToDouble();

FlTitlesData _titles({
  required String leftName,
  required double leftInterval,
  required String Function(double value) bottom,
}) {
  return FlTitlesData(
    topTitles: const AxisTitles(),
    rightTitles: const AxisTitles(),
    leftTitles: AxisTitles(
      axisNameSize: _axisNameSpace,
      axisNameWidget: Text(leftName, style: _axisStyle),
      sideTitles: SideTitles(
        showTitles: true,
        reservedSize: _leftAxisSpace,
        interval: leftInterval,
        getTitlesWidget: (value, meta) => SideTitleWidget(
          meta: meta,
          child: Text(value.toInt().toString(), style: _axisStyle),
        ),
      ),
    ),
    bottomTitles: AxisTitles(
      sideTitles: SideTitles(
        showTitles: true,
        interval: 1,
        reservedSize: 24,
        getTitlesWidget: (value, meta) => SideTitleWidget(
          meta: meta,
          child: Text(bottom(value), style: _axisStyle),
        ),
      ),
    ),
  );
}

FlGridData _grid(double interval) => FlGridData(
  drawVerticalLine: false,
  horizontalInterval: interval,
  getDrawingHorizontalLine: (_) => const FlLine(color: AppColors.border, strokeWidth: 1),
);

final FlBorderData _border = FlBorderData(
  show: true,
  border: const Border(
    left: BorderSide(color: AppColors.border),
    bottom: BorderSide(color: AppColors.border),
  ),
);
