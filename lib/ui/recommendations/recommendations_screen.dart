import 'package:c_metric/app/app_theme.dart';
import 'package:c_metric/dependencies.dart';
import 'package:c_metric/domain/models/recommendation.dart';
import 'package:c_metric/domain/rules/messages.dart';
import 'package:c_metric/ui/recommendations/recommendations_view_model.dart';
import 'package:c_metric/ui/recommendations/widgets/recommendation_card.dart';
import 'package:c_metric/ui/recommendations/widgets/recommendation_detail_sheet.dart';
import 'package:c_metric/ui/shared/app_snack_bar.dart';
import 'package:c_metric/ui/shared/empty_state.dart';
import 'package:c_metric/ui/shared/loading_view.dart';
import 'package:c_metric/ui/shared/page_header.dart';
import 'package:c_metric/ui/shared/primary_button.dart';
import 'package:flutter/material.dart';

class RecommendationsScreen extends StatefulWidget {
  final Dependencies dependencies;
  final int dataVersion;

  const RecommendationsScreen({
    super.key,
    required this.dependencies,
    this.dataVersion = 0,
  });

  @override
  State<RecommendationsScreen> createState() => _RecommendationsScreenState();
}

class _RecommendationsScreenState extends State<RecommendationsScreen> {
  static const Color _border = Color(0xFFC2C6D4);
  static const Color _brandBlue = Color(0xFF004795);
  static const Color _tealHeading = Color(0xFF3A6566);
  static const Color _textSecondary = Color(0xFF44474F);

  late final RecommendationsViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = RecommendationsViewModel(
      loadRecommendationsUseCase:
          widget.dependencies.loadRecommendationsUseCase,
    );
    _viewModel.addListener(_onViewModelChanged);
    _viewModel.loadRecommendations();
  }

  @override
  void didUpdateWidget(covariant RecommendationsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.dataVersion != oldWidget.dataVersion) {
      _viewModel.loadRecommendations(showLoading: false);
    }
  }

  @override
  void dispose() {
    _viewModel.removeListener(_onViewModelChanged);
    _viewModel.dispose();
    super.dispose();
  }

  void _onViewModelChanged() {
    if (!mounted) {
      return;
    }
    if (_viewModel.isUnauthorized) {
      widget.dependencies.sessionController.handleUnauthorized();
      return;
    }
    final error = _viewModel.errorMessage;
    if (error != null && error.isNotEmpty) {
      _viewModel.clearError();
      AppSnackBar.showError(context, error);
    }
  }

  Future<void> _openDetail(RecommendationItem item) async {
    final nextStatus = await RecommendationDetailSheet.show(
      context,
      item: item,
    );
    if (!mounted || nextStatus == null) {
      return;
    }
    await _viewModel.updateLocalStatus(item.recommendationId, nextStatus);
    if (!mounted) {
      return;
    }
    AppSnackBar.showSuccess(
      context,
      'Status rencana diubah menjadi ${AppMessages.recommendationStatusLabel(nextStatus)} di perangkat ini.',
    );
  }

  List<_ScopeFilterOption> _buildFilters() {
    return [
      _ScopeFilterOption(
        value: 'all',
        label: 'Semua (${_viewModel.totalAllCount})',
      ),
      const _ScopeFilterOption(value: '1', label: 'Emisi Langsung'),
      const _ScopeFilterOption(value: '2', label: 'Listrik & Uap'),
      const _ScopeFilterOption(value: '3', label: 'Aktivitas Lainnya'),
      _ScopeFilterOption(
        value: 'saved',
        label: 'Tersimpan (${_viewModel.savedPlanCount})',
        icon: Icons.bookmark_border_rounded,
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _viewModel,
      builder: (context, _) {
        final items = _viewModel.items;
        final filters = _buildFilters();

        return Scaffold(
          backgroundColor: AppTheme.background,
          body: Column(
            children: [
              PageHeader(
                title: 'Target & Rekomendasi',
                subtitle: 'Saran penurunan emisi terukur per tahun',
                trailing: PageYearPicker(
                  selectedYear: _viewModel.selectedYear,
                  years: _viewModel.availableYears,
                  onSelected: _viewModel.setYear,
                ),
              ),
              Expanded(
                child: _viewModel.isLoading
                    ? const LoadingView(
                        message: 'Memuat rekomendasi penurunan emisi...',
                      )
                    : RefreshIndicator(
                        color: _brandBlue,
                        onRefresh: () => _viewModel.loadRecommendations(
                          showLoading: false,
                        ),
                        child: ListView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.all(AppTheme.pagePadding),
                          children: [
                            const Text(
                              'Rekomendasi Aksi Penurunan Emisi',
                              style: TextStyle(
                                fontSize: 16.5,
                                fontWeight: FontWeight.w700,
                                color: _tealHeading,
                              ),
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              'Disusun berdasarkan kontribusi emisi terbesar pada Scope 1, 2, dan 3 perusahaan Anda.',
                              style: TextStyle(
                                fontSize: 13,
                                color: _textSecondary,
                                height: 1.4,
                              ),
                            ),
                            const SizedBox(height: 14),
                            SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: Container(
                                padding: const EdgeInsets.all(4),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(color: _border),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: filters.map((filter) {
                                    final isSelected =
                                        _viewModel.selectedScope ==
                                            filter.value;
                                    return Padding(
                                      padding: const EdgeInsets.only(right: 4),
                                      child: InkWell(
                                        borderRadius: BorderRadius.circular(6),
                                        onTap: () =>
                                            _viewModel.setScope(filter.value),
                                        child: AnimatedContainer(
                                          duration:
                                              const Duration(milliseconds: 160),
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 12,
                                            vertical: 8,
                                          ),
                                          decoration: BoxDecoration(
                                            color: isSelected
                                                ? _brandBlue
                                                : Colors.transparent,
                                            borderRadius:
                                                BorderRadius.circular(6),
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              if (filter.icon != null) ...[
                                                Icon(
                                                  filter.icon,
                                                  size: 15,
                                                  color: isSelected
                                                      ? Colors.white
                                                      : _textSecondary,
                                                ),
                                                const SizedBox(width: 5),
                                              ],
                                              Text(
                                                filter.label,
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  fontWeight: isSelected
                                                      ? FontWeight.w700
                                                      : FontWeight.w600,
                                                  color: isSelected
                                                      ? Colors.white
                                                      : _textSecondary,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    );
                                  }).toList(),
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),
                            if (items.isEmpty) ...[
                              if (_viewModel.selectedScope == 'all')
                                const EmptyState(
                                  icon: Icons.lightbulb_outline_rounded,
                                  title: 'Belum Ada Rekomendasi',
                                  message:
                                      'Belum ada rekomendasi. Isi data di Kalkulator terlebih dulu untuk melihat saran penurunan emisi.',
                                )
                              else if (_viewModel.selectedScope == 'saved') ...[
                                const EmptyState(
                                  icon: Icons.bookmark_border_rounded,
                                  title: 'Belum Ada Rencana Tersimpan',
                                  message:
                                      'Pilih salah satu saran di tab Semua lalu tekan Terapkan Rencana untuk menyimpannya di sini.',
                                ),
                                const SizedBox(height: 12),
                                PrimaryButton(
                                  label: 'Lihat Semua Saran',
                                  color: _brandBlue,
                                  onPressed: () => _viewModel.setScope('all'),
                                ),
                              ] else ...[
                                EmptyState(
                                  icon: Icons.filter_alt_outlined,
                                  title: 'Belum Ada Saran di Kelompok Ini',
                                  message:
                                      'Belum ada rekomendasi penurunan emisi untuk kelompok yang dipilih pada tahun ${_viewModel.selectedYear}.',
                                ),
                                const SizedBox(height: 12),
                                PrimaryButton(
                                  label: 'Tampilkan Semua',
                                  color: _brandBlue,
                                  onPressed: () => _viewModel.setScope('all'),
                                ),
                              ],
                            ]
                            else
                              ...items.map(
                                (item) => Padding(
                                  padding: const EdgeInsets.only(bottom: 12),
                                  child: RecommendationCard(
                                    item: item,
                                    isSavedLocally: _viewModel.isSavedLocally(
                                      item.recommendationId,
                                    ),
                                    onActionTap: () => _openDetail(item),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ScopeFilterOption {
  final String value;
  final String label;
  final IconData? icon;

  const _ScopeFilterOption({
    required this.value,
    required this.label,
    this.icon,
  });
}
