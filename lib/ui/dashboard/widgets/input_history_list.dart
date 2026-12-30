import 'package:c_metric/app/app_theme.dart';
import 'package:c_metric/domain/models/category_summary.dart';
import 'package:c_metric/ui/shared/number_formatter.dart';
import 'package:c_metric/ui/shared/primary_button.dart';
import 'package:c_metric/ui/shared/status_badge.dart';
import 'package:flutter/material.dart';

class InputHistoryListCard extends StatelessWidget {
  final List<CategorySummaryItem> items;
  final void Function(int categoryId) onOpenCategory;
  final VoidCallback onOpenCalculator;

  const InputHistoryListCard({
    super.key,
    required this.items,
    required this.onOpenCategory,
    required this.onOpenCalculator,
  });

  @override
  Widget build(BuildContext context) {
    final visibleItems = items
        .where((item) => item.status == 'recorded' || item.status == 'draft')
        .toList();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Riwayat Input & Laporan Emisi',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 2),
            const Text(
              'Menampilkan kategori yang sudah tercatat atau masih draf',
              style: TextStyle(
                fontSize: 12,
                color: AppTheme.textSecondary,
              ),
            ),
            const SizedBox(height: 12),
            if (visibleItems.isEmpty) ...[
              const Text(
                'Belum ada kategori yang tercatat atau tersimpan sebagai draf.',
                style: TextStyle(
                  fontSize: 13,
                  color: AppTheme.textSecondary,
                ),
              ),
              const SizedBox(height: 12),
              PrimaryButton(
                label: 'Buka Kalkulator',
                isOutlined: true,
                onPressed: onOpenCalculator,
              ),
            ] else
              for (var index = 0; index < visibleItems.length; index++) ...[
                if (index > 0) const Divider(),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              visibleItems[index].name,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: AppTheme.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Wrap(
                              spacing: 8,
                              runSpacing: 6,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                StatusBadge.categoryStatus(
                                  visibleItems[index].status,
                                ),
                                Text(
                                  '${visibleItems[index].itemsCount} data',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppTheme.textSecondary,
                                  ),
                                ),
                                Text(
                                  NumberFormatter.tonsCo2e(
                                    visibleItems[index].co2eTon,
                                  ),
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: AppTheme.textPrimary,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      TextButton(
                        onPressed: () =>
                            onOpenCategory(visibleItems[index].categoryId),
                        child: Text(
                          visibleItems[index].status == 'recorded'
                              ? 'Lihat'
                              : 'Lengkapi',
                        ),
                      ),
                    ],
                  ),
                ),
              ],
          ],
        ),
      ),
    );
  }
}
