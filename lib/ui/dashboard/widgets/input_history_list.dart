import 'package:c_metric/domain/models/category_summary.dart';
import 'package:c_metric/domain/rules/messages.dart';
import 'package:c_metric/ui/shared/number_formatter.dart';
import 'package:flutter/material.dart';

class InputHistoryListCard extends StatelessWidget {
  final int year;
  final List<CategorySummaryItem> items;
  final void Function(int categoryId) onOpenCategory;
  final VoidCallback onOpenCalculator;

  const InputHistoryListCard({
    super.key,
    required this.year,
    required this.items,
    required this.onOpenCategory,
    required this.onOpenCalculator,
  });

  Widget _statusPill(String status) {
    final isRecorded = status == 'recorded';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: isRecorded
            ? const Color(0xFFC4F1CC)
            : const Color(0xFFFEF3C7),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        AppMessages.categoryStatusLabel(status),
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: isRecorded
              ? const Color(0xFF00561C)
              : const Color(0xFF92400E),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final visibleItems = items
        .where((item) => item.status == 'recorded' || item.status == 'draft')
        .toList();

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
          Text(
            'Riwayat Input & Laporan Emisi ($year)',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: Color(0xFF3A6566),
              letterSpacing: -0.1,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Kategori emisi yang sudah tercatat atau masih berupa draf.',
            style: TextStyle(
              fontSize: 12,
              color: Color(0xFF44474F),
            ),
          ),
          const SizedBox(height: 14),
          if (visibleItems.isEmpty) ...[
            const Text(
              'Belum ada kategori yang tercatat atau tersimpan sebagai draf.',
              style: TextStyle(
                fontSize: 13,
                color: Color(0xFF44474F),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              height: 44,
              child: OutlinedButton(
                onPressed: onOpenCalculator,
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Color(0xFFC2C6D4)),
                  foregroundColor: const Color(0xFF004795),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: const Text(
                  'Buka Kalkulator',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ] else
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFC2C6D4)),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(7),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      decoration: const BoxDecoration(
                        color: Color(0xFFEFF4FF),
                        border: Border(
                          bottom: BorderSide(color: Color(0xFFC2C6D4)),
                        ),
                      ),
                      child: const Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Kategori',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF44474F),
                              ),
                            ),
                          ),
                          Text(
                            'Status & Emisi',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF44474F),
                            ),
                          ),
                        ],
                      ),
                    ),
                    for (var index = 0; index < visibleItems.length; index++) ...[
                      if (index > 0)
                        const Divider(
                          height: 1,
                          thickness: 1,
                          color: Color(0xFFDEE2F0),
                        ),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 12,
                        ),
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
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFF191C20),
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 4,
                                    crossAxisAlignment:
                                        WrapCrossAlignment.center,
                                    children: [
                                      _statusPill(visibleItems[index].status),
                                      Text(
                                        '${visibleItems[index].itemsCount} data',
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: Color(0xFF44474F),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 10),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  NumberFormatter.tonsCo2e(
                                    visibleItems[index].co2eTon,
                                  ),
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF191C20),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                InkWell(
                                  onTap: () => onOpenCategory(
                                    visibleItems[index].categoryId,
                                  ),
                                  child: Text(
                                    visibleItems[index].status == 'recorded'
                                        ? 'Lihat'
                                        : 'Lengkapi',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xFF004795),
                                      decoration: TextDecoration.underline,
                                      decorationColor: Color(0xFF004795),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
