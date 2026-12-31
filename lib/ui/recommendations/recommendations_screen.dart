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
import 'package:c_metric/ui/shared/number_formatter.dart';
import 'package:flutter/material.dart';

class RecommendationsScreen extends StatefulWidget {
  final Dependencies dependencies;

  const RecommendationsScreen({
    super.key,
    required this.dependencies,
  });

  @override
  State<RecommendationsScreen> createState() => _RecommendationsScreenState();
}

class _RecommendationsScreenState extends State<RecommendationsScreen> {
  static const List<_ScopeFilterOption> _filters = [
    _ScopeFilterOption(value: 'all', label: 'Semua'),
    _ScopeFilterOption(value: '1', label: 'Emisi Langsung'),
    _ScopeFilterOption(value: '2', label: 'Listrik & Uap'),
    _ScopeFilterOption(value: '3', label: 'Aktivitas Lainnya'),
  ];

  late final RecommendationsViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = RecommendationsViewModel(
      dashboardRepository: widget.dependencies.dashboardRepository,
    );
    _viewModel.addListener(_onViewModelChanged);
    _viewModel.loadRecommendations();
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

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _viewModel,
      builder: (context, _) {
        final items = _viewModel.items;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Rencana & Rekomendasi'),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: PopupMenuButton<int>(
                  initialValue: _viewModel.selectedYear,
                  onSelected: _viewModel.setYear,
                  itemBuilder: (context) => _viewModel.availableYears
                      .map(
                        (year) => PopupMenuItem<int>(
                          value: year,
                          child: Row(
                            children: [
                              Expanded(child: Text('Tahun $year')),
                              if (year == _viewModel.selectedYear)
                                const Icon(
                                  Icons.check_rounded,
                                  size: 18,
                                  color: AppTheme.primary,
                                ),
                            ],
                          ),
                        ),
                      )
                      .toList(),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.surface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppTheme.border),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.calendar_today_outlined,
                          size: 15,
                          color: AppTheme.primary,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '${_viewModel.selectedYear}',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                        const SizedBox(width: 2),
                        const Icon(
                          Icons.keyboard_arrow_down_rounded,
                          size: 18,
                          color: AppTheme.textSecondary,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          body: Column(
            children: [
              SizedBox(
                height: 52,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppTheme.pagePadding,
                    vertical: 6,
                  ),
                  itemCount: _filters.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final filter = _filters[index];
                    final isSelected = _viewModel.selectedScope == filter.value;
                    return InkWell(
                      borderRadius: BorderRadius.circular(999),
                      onTap: () => _viewModel.setScope(filter.value),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 160),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppTheme.primary
                              : AppTheme.surface,
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: isSelected
                                ? AppTheme.primary
                                : AppTheme.border,
                          ),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          filter.label,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: isSelected
                                ? Colors.white
                                : AppTheme.textSecondary,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              Expanded(
                child: _viewModel.isLoading
                    ? const LoadingView(
                        message: 'Memuat rekomendasi penurunan emisi...',
                      )
                    : RefreshIndicator(
                        onRefresh: () => _viewModel.loadRecommendations(
                          showLoading: false,
                        ),
                        child: ListView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.all(AppTheme.pagePadding),
                          children: [
                            if (items.isEmpty)
                              _viewModel.selectedScope == 'all'
                                  ? const EmptyState(
                                      icon: Icons.lightbulb_outline_rounded,
                                      title: 'Belum Ada Rekomendasi',
                                      message:
                                          'Belum ada rekomendasi. Isi data di Kalkulator terlebih dulu untuk melihat saran penurunan emisi.',
                                    )
                                  : EmptyState(
                                      icon: Icons.filter_alt_outlined,
                                      title: 'Belum Ada Saran di Kelompok Ini',
                                      message:
                                          'Belum ada rekomendasi penurunan emisi untuk kelompok yang dipilih pada tahun ${_viewModel.selectedYear}.',
                                      actionLabel: 'Tampilkan Semua',
                                      onAction: () =>
                                          _viewModel.setScope('all'),
                                    )
                            else ...[
                              Card(
                                color: AppTheme.surface,
                                child: Padding(
                                  padding: const EdgeInsets.all(14),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              '${items.length} Saran Tersedia · ${_viewModel.activePlanCount} Rencana Aktif',
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                fontSize: 13,
                                                fontWeight: FontWeight.w700,
                                                color: AppTheme.textPrimary,
                                              ),
                                            ),
                                            if (_viewModel
                                                .hasAnyPotentialReduction) ...[
                                              const SizedBox(height: 4),
                                              Text(
                                                'Total potensi: ${NumberFormatter.reductionTons(_viewModel.totalPotentialReductionTon)}',
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: const TextStyle(
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.w600,
                                                  color: AppTheme.primary,
                                                ),
                                              ),
                                            ],
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(height: 12),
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

  const _ScopeFilterOption({
    required this.value,
    required this.label,
  });
}