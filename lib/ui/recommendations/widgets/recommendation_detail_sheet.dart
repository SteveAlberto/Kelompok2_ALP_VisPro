import 'package:c_metric/app/app_theme.dart';
import 'package:c_metric/domain/models/recommendation.dart';
import 'package:c_metric/domain/rules/messages.dart';
import 'package:c_metric/ui/shared/number_formatter.dart';
import 'package:c_metric/ui/shared/primary_button.dart';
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
      backgroundColor: Colors.white,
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
  static const Color _border = Color(0xFFC2C6D4);
  static const Color _brandBlue = Color(0xFF004795);
  static const Color _softBlue = Color(0xFFEFF4FF);
  static const Color _chipBlue = Color(0xFFE6EEFF);
  static const Color _tealHeading = Color(0xFF3A6566);
  static const Color _textPrimary = Color(0xFF191C20);
  static const Color _textSecondary = Color(0xFF44474F);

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

  Widget _buildPriorityBadge(RecommendationItem item) {
    final Color bg;
    final Color fg;
    switch (item.priority) {
      case 'high':
        bg = const Color(0xFFFFDAD5);
        fg = const Color(0xFF410002);
      case 'medium':
        bg = const Color(0xFFFFDEA8);
        fg = const Color(0xFF311B00);
      default:
        bg = _chipBlue;
        fg = _textPrimary;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        'Scope ${item.scope} · ${AppMessages.priorityLabel(item.priority)}',
        style: TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w700,
          color: fg,
        ),
      ),
    );
  }

  Widget _buildStatusBadge(String status) {
    final Color bg;
    final Color fg;
    switch (status) {
      case 'in_progress':
        bg = const Color(0xFFC4F1CC);
        fg = const Color(0xFF002108);
      case 'evaluating':
        bg = _chipBlue;
        fg = _textSecondary;
      default:
        bg = const Color(0xFFBDEBEC);
        fg = const Color(0xFF002021);
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        AppMessages.recommendationStatusLabel(status),
        style: TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w700,
          color: fg,
        ),
      ),
    );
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
              color: _border,
              borderRadius: BorderRadius.circular(999),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
            child: Row(
              children: [
                const Expanded(
                  child: Text(
                    'Detail Rencana Penurunan',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: _tealHeading,
                    ),
                  ),
                ),
                InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: () => Navigator.of(context).pop(),
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: _border),
                    ),
                    child: const Icon(
                      Icons.close_rounded,
                      size: 18,
                      color: _textPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Divider(color: _border, height: 1),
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
                      _buildPriorityBadge(item),
                      _buildStatusBadge(item.status),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    item.title,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: _textPrimary,
                      height: 1.3,
                    ),
                  ),
                  if (item.description.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(
                      item.description,
                      style: const TextStyle(
                        fontSize: 14,
                        color: _textSecondary,
                        height: 1.45,
                      ),
                    ),
                  ],
                  if (item.potentialReductionTon != null) ...[
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: _softBlue,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: _border),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.trending_down_rounded,
                            color: _tealHeading,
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
                                    color: _textSecondary,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  NumberFormatter.reductionTons(
                                    item.potentialReductionTon!,
                                  ),
                                  style: const TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w800,
                                    color: _tealHeading,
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
                      color: _tealHeading,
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
                              color: _chipBlue,
                              shape: BoxShape.circle,
                            ),
                            child: Text(
                              '${index + 1}',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: _brandBlue,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              steps[index],
                              style: const TextStyle(
                                fontSize: 13.5,
                                color: _textPrimary,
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
                      color: _tealHeading,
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
                      color: _softBlue,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: _border),
                    ),
                    child: const Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.info_outline_rounded,
                          size: 16,
                          color: _brandBlue,
                        ),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Status rencana ini disimpan sementara di perangkat Anda hingga sinkronisasi server tersedia.',
                            style: TextStyle(
                              fontSize: 12,
                              color: _textSecondary,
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
                    color: _brandBlue,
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
  static const Color _border = Color(0xFFC2C6D4);
  static const Color _brandBlue = Color(0xFF004795);
  static const Color _softBlue = Color(0xFFEFF4FF);
  static const Color _textPrimary = Color(0xFF191C20);
  static const Color _textSecondary = Color(0xFF44474F);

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
      borderRadius: BorderRadius.circular(10),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isSelected ? _softBlue : Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isSelected ? _brandBlue : _border,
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
              color: isSelected ? _brandBlue : _textSecondary,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: isSelected ? _brandBlue : _textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    description,
                    style: const TextStyle(
                      fontSize: 12,
                      color: _textSecondary,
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
