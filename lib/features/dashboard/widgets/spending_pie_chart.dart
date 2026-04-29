import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme.dart';
import '../dashboard_provider.dart';
import '../../chat/transaction_parser.dart' show formatCurrency;

// Distinct palette — ordered for visual contrast.
const List<Color> _palette = [
  Color(0xFF1A2E4A), // primary deep blue
  Color(0xFFC8A96E), // accent gold
  Color(0xFF4A7FC1), // steel blue
  Color(0xFF6CB8A0), // teal
  Color(0xFFE07B5A), // terracotta
  Color(0xFF9B6BB5), // muted purple
];

class SpendingPieChart extends StatefulWidget {
  const SpendingPieChart({
    super.key,
    required this.categories,
    required this.total,
  });

  final List<CategorySpending> categories;
  final double total;

  @override
  State<SpendingPieChart> createState() => _SpendingPieChartState();
}

class _SpendingPieChartState extends State<SpendingPieChart> {
  int _touchedIndex = -1;

  @override
  Widget build(BuildContext context) {
    if (widget.categories.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 32),
        child: Center(
          child: Text(
            'Nenhum gasto registrado ainda.',
            style: AppTextStyles.bodyMedium
                .copyWith(color: AppColors.textSecondary),
          ),
        ),
      );
    }

    return Column(
      children: [
        SizedBox(
          height: 200,
          child: PieChart(
            PieChartData(
              pieTouchData: PieTouchData(
                touchCallback: (FlTouchEvent event, PieTouchResponse? resp) {
                  setState(() {
                    _touchedIndex = (!event.isInterestedForInteractions ||
                            resp?.touchedSection == null)
                        ? -1
                        : resp!.touchedSection!.touchedSectionIndex;
                  });
                },
              ),
              centerSpaceRadius: 44,
              sectionsSpace: 2,
              sections: List.generate(widget.categories.length, (i) {
                final cat = widget.categories[i];
                final pct = widget.total > 0
                    ? cat.total / widget.total * 100
                    : 0.0;
                final isTouched = i == _touchedIndex;
                return PieChartSectionData(
                  value: cat.total,
                  color: _palette[i % _palette.length],
                  radius: isTouched ? 72 : 58,
                  title: isTouched ? '${pct.toStringAsFixed(1)}%' : '',
                  titleStyle: GoogleFonts.dmSans(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                );
              }),
            ),
          ),
        ),
        const SizedBox(height: 16),
        // Legend rows
        ...List.generate(widget.categories.length, (i) {
          final cat = widget.categories[i];
          final pct = widget.total > 0
              ? (cat.total / widget.total * 100).toStringAsFixed(1)
              : '0.0';
          return Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 6),
            child: Row(
              children: [
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: _palette[i % _palette.length],
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    cat.name,
                    style: AppTextStyles.bodySmall
                        .copyWith(color: AppColors.textPrimary),
                  ),
                ),
                Text(
                  '$pct%',
                  style: AppTextStyles.bodySmall,
                ),
                const SizedBox(width: 12),
                Text(
                  formatCurrency(cat.total),
                  style: AppTextStyles.labelLarge.copyWith(fontSize: 12),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }
}
