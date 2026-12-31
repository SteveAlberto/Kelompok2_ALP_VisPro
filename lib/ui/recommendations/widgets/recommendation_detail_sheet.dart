import 'package:c_metric/app/app_theme.dart';
import 'package:c_metric/domain/models/recommendation.dart';
import 'package:c_metric/domain/rules/messages.dart';
import 'package:c_metric/ui/shared/number_formatter.dart';
import 'package:c_metric/ui/shared/primary_button.dart';
import 'package:c_metric/ui/shared/status_badge.dart';
import 'package:flutter/material.dart';

class RecommendationDetailSheet extends StatefulWidget {
  final RecommendationItem item;

  const RecommendationDetailSheet({
    super.key,
    required this.item,
  });

  static Future<String?> show(
    BuildContext context, {
    required RecommendationItem item,
  }) {
    return showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: AppTheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => RecommendationDetailSheet(item: item),
    );
  }

  @override
  State<RecommendationDetailSheet> createState() =>
      _RecommendationDetailSheetState();
}

class _RecommendationDetailSheetState extends State<RecommendationDetailSheet> {
  late String _selectedStatus;

  @override
  void initState() {
    super.initState();
    _selectedStatus = widget.item.status == 'recommended'
        ? 'in_progress'
        : widget.item.status;
  }

  List<String> _actionStepsForScope(int scope) {
    switch (scope) {
      case 1:
        return const [
          'Lakukan pemeriksaan rutin efisiensi pembakaran mesin dan armada operasional.',
          'Catat konsumsi bahan bakar per unit setiap bulan untuk memantau penurunan pemakaian.',
          'Tetapkan target penghematan bahan bakar bersama tim operasional pabrik.',
        ];
      case 2:
        return const [
          'Identifikasi area dengan pemakaian listrik atau pendingin terbesar dari tagihan bulanan.',
          'Susun jadwal penerapan efisiensi energi atau peralihan sebagian daya ke energi terbarukan.',
          'Evaluasi perbandingan tagihan kWh sebelum dan sesudah penerapan setiap triwulan.',
        ];
      default:
        return const [
          'Petakan pemasok, jalur pengiriman, atau sumber limbah yang paling besar dampaknya.',
          'Koordinasikan program pengurangan limbah atau optimasi muatan dengan mitra terkait.',
          'Dokumentasikan perubahan volume aktivitas untuk memperbarui catatan tahun berikutnya.',
        ];
    }
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final steps = _actionStepsForScope(item.scope);

    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.9,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 10),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppTheme.border,
              borderRadius: BorderRadius.circular(999),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 8, 8),
            child: Row(
              children: [
                const Expanded(
                  child: Text(
                    'Detail Rencana Penurunan',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
          ),
          const Divider(),
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppTheme.pagePadding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      StatusBadge.priority(item.priority),
                      StatusBadge.recommendationStatus(item.status),
                      StatusBadge(
                        label: AppMessages.scopeLabel(item.scope),
                        textColor: AppTheme.textSecondary,
                        backgroundColor: AppTheme.background,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    item.title,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.textPrimary,
                      height: 1.3,
                    ),
                  ),
                  if (item.description.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(
                      item.description,
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppTheme.textSecondary,
                        height: 1.45,
                      ),
                    ),
                  ],
                  if (item.potentialReductionTon != null) ...[
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppTheme.primarySoft,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppTheme.primary),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.eco_rounded,
                            color: AppTheme.primary,
                            size: 22,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Potensi Penurunan Emisi',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: AppTheme.textSecondary,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  NumberFormatter.reductionTons(
                                    item.potentialReductionTon!,
                                  ),
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w800,
                                    color: AppTheme.primary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 18),
                  const Text(
                    'Langkah Penerapan yang Disarankan',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 10),
                  ...List.generate(steps.length, (index) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 24,
                            height: 24,
                            alignment: Alignment.center,
                            decoration: const BoxDecoration(
                              color: AppTheme.primarySoft,
                              shape: BoxShape.circle,
                            ),
                            child: Text(
                              '${index + 1}',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: AppTheme.primary,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              steps[index],
                              style: const TextStyle(
                                fontSize: 13,
                                color: AppTheme.textPrimary,
                                height: 1.4,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                  const SizedBox(height: 10),
                  const Text(
                    'Pilih Status Rencana',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  _StatusChoiceTile(
                    label: AppMessages.recommendationStatusLabel('in_progress'),
                    description:
                        'Rencana mulai diterapkan oleh tim operasional.',
                    isSelected: _selectedStatus == 'in_progress',
                    onTap: () => setState(() => _selectedStatus = 'in_progress'),
                  ),
                  const SizedBox(height: 8),
                  _StatusChoiceTile(
                    label: AppMessages.recommendationStatusLabel('evaluating'),
                    description:
                        'Sedang dikaji biaya dan jadwal pelaksanaannya.',
                    isSelected: _selectedStatus == 'evaluating',
                    onTap: () => setState(() => _selectedStatus = 'evaluating'),
                  ),
                  const SizedBox(height: 8),
                  _StatusChoiceTile(
                    label: AppMessages.recommendationStatusLabel('recommended'),
                    description: 'Simpan sebagai saran untuk dipertimbangkan.',
                    isSelected: _selectedStatus == 'recommended',
                    onTap: () => setState(() => _selectedStatus = 'recommended'),
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppTheme.neutralSoft,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.info_outline_rounded,
                          size: 16,
                          color: AppTheme.textSecondary,
                        ),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Status rencana ini disimpan sementara di perangkat Anda hingga sinkronisasi server tersedia.',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppTheme.textSecondary,
                              height: 1.35,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  PrimaryButton(
                    label: 'Simpan Status Rencana',
                    icon: Icons.check_rounded,
                    onPressed: () => Navigator.of(context).pop(_selectedStatus),
                  ),
                  const SizedBox(height: 8),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusChoiceTile extends StatelessWidget {
  final String label;
  final String description;
  final bool isSelected;
  final VoidCallback onTap;

  const _StatusChoiceTile({
    required this.label,
    required this.description,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.primarySoft : AppTheme.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? AppTheme.primary : AppTheme.border,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              isSelected
                  ? Icons.radio_button_checked_rounded
                  : Icons.radio_button_off_rounded,
              size: 20,
              color: isSelected ? AppTheme.primary : AppTheme.textSecondary,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color:
                          isSelected ? AppTheme.primary : AppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    description,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppTheme.textSecondary,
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