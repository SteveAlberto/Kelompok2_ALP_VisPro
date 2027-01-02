import 'package:c_metric/domain/models/dashboard_data.dart';
import 'package:c_metric/ui/shared/number_formatter.dart';
import 'package:flutter/material.dart';

class TopSourcesListCard extends StatelessWidget {
  static const List<Color> _segmentColors = [
    Color(0xFF004795),
    Color(0xFF223145),
    Color(0xFF3A6566),
    Color(0xFF8EA4C8),
  ];

  final int year;
  final List<TopEmissionSource> sources;
  final VoidCallback onOpenRecommendations;

  const TopSourcesListCard({
    super.key,
    required this.year,
    required this.sources,
    required this.onOpenRecommendations,
  });

  Color _colorAt(int index) {
    return _segmentColors[index % _segmentColors.length];
  }

  @override
  Widget build(BuildContext context) {
    final totalShare = sources.fold<double>(
      0,
      (sum, item) => sum + (item.sharePercent > 0 ? item.sharePercent : 0),
    );

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFC2C6D4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: double.infinity,
            child: Wrap(
              spacing: 8,
              runSpacing: 4,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  'Sumber Emisi Terbesar (Tahun $year)',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF3A6566),
                    letterSpacing: -0.1,
                  ),
                ),
                InkWell(
                  onTap: onOpenRecommendations,
                  borderRadius: BorderRadius.circular(6),
                  child: const Padding(
                    padding: EdgeInsets.symmetric(vertical: 2, horizontal: 2),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Lihat Rekomendasi',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF004795),
                          ),
                        ),
                        SizedBox(width: 4),
                        Icon(
                          Icons.arrow_forward_rounded,
                          size: 15,
                          color: Color(0xFF004795),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: Container(
              height: 14,
              width: double.infinity,
              color: const Color(0xFFDEE2F0),
              child: totalShare <= 0
                  ? const SizedBox.shrink()
                  : Row(
                      children: [
                        for (var index = 0; index < sources.length; index++)
                          if (sources[index].sharePercent > 0)
                            Expanded(
                              flex: (sources[index].sharePercent * 10)
                                  .round()
                                  .clamp(1, 1000),
                              child: Container(color: _colorAt(index)),
                            ),
                      ],
                    ),
            ),
          ),
          const SizedBox(height: 14),
          if (sources.isEmpty)
            const Text(
              'Belum ada sumber emisi tercatat pada tahun ini.',
              style: TextStyle(
                fontSize: 13,
                color: Color(0xFF44474F),
              ),
            )
          else
            Column(
              children: [
                for (var index = 0; index < sources.length; index++) ...[
                  if (index > 0) const SizedBox(height: 8),
                  Row(
                    children: [
                      Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: _colorAt(index),
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          sources[index].name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 13,
                            color: Color(0xFF44474F),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        NumberFormatter.tonsCo2e(sources[index].co2eTon),
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF44474F),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        NumberFormatter.percent(sources[index].sharePercent),
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF191C20),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
        ],
      ),
    );
  }
}
