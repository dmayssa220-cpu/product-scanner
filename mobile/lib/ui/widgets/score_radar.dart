import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';
import '../../core/theme.dart';
import '../../data/models/product.dart';

class ScoreRadar extends StatelessWidget {
  const ScoreRadar({super.key, required this.score, this.size = 220});
  final ProductScore score;
  final double size;

  @override
  Widget build(BuildContext context) {
    final color = AppTheme.scoreColor(score.total);
    return SizedBox(
      width: size,
      height: size,
      child: RadarChart(
        RadarChartData(
          radarBackgroundColor: Colors.transparent,
          borderData: FlBorderData(show: false),
          radarBorderData: BorderSide(color: color.withValues(alpha: 0.4)),
          tickCount: 4,
          ticksTextStyle: const TextStyle(color: Colors.transparent, fontSize: 0),
          tickBorderData: BorderSide(color: color.withValues(alpha: 0.15)),
          gridBorderData: BorderSide(color: color.withValues(alpha: 0.3), width: 1),
          titlePositionPercentageOffset: 0.15,
          titleTextStyle: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
          getTitle: (index, _) => RadarChartTitle(
            text: ['Nutrition', 'Additifs', 'Transfo.'][index],
          ),
          dataSets: [
            RadarDataSet(
              fillColor: color.withValues(alpha: 0.2),
              borderColor: color,
              borderWidth: 2,
              entryRadius: 3,
              dataEntries: [
                RadarEntry(value: score.nutrition),
                RadarEntry(value: score.additives),
                RadarEntry(value: score.processing),
              ],
            ),
          ],
          radarShape: RadarShape.polygon,
        ),
      ),
    );
  }
}