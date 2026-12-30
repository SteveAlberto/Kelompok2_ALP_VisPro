import 'package:c_metric/app/app_theme.dart';
import 'package:c_metric/dependencies.dart';
import 'package:c_metric/ui/dashboard/dashboard_view_model.dart';
import 'package:c_metric/ui/dashboard/widgets/input_history_list.dart';
import 'package:c_metric/ui/dashboard/widgets/monthly_trend_chart.dart';
import 'package:c_metric/ui/dashboard/widgets/summary_cards.dart';
import 'package:c_metric/ui/dashboard/widgets/top_sources_list.dart';
import 'package:c_metric/ui/shared/empty_state.dart';
import 'package:c_metric/ui/shared/loading_view.dart';
import 'package:c_metric/ui/shared/number_formatter.dart';
import 'package:flutter/material.dart';

class DashboardScreen extends StatefulWidget {
  final Dependencies dependencies;
  final VoidCallback onOpenRecommendations;
  final void Function({int? categoryId}) onOpenCalculator;

  const DashboardScreen({
    super.key,
    required this.dependencies,
    required this.onOpenRecommendations,
    required this.onOpenCalculator,
  });

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  late final DashboardViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = DashboardViewModel(
      dashboardRepository: widget.dependencies.dashboardRepository,
      emissionRepository: widget.dependencies.emissionRepository,
      sessionController: widget.dependencies.sessionController,
    );
    _viewModel.loadDashboard();
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final companyName =
        widget.dependencies.sessionController.session?.companyName ??
            'C-Metric';

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              companyName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const Text(
              'Dasbor Emisi Karbon',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: AppTheme.textSecondary,
              ),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: ListenableBuilder(
              listenable: _viewModel,
              builder: (context, _) {
                return PopupMenuButton<int>(
                  initialValue: _viewModel.selectedYear,
                  onSelected: _viewModel.selectYear,
                  itemBuilder: (context) => DashboardViewModel.availableYears
                      .map(
                        (year) => PopupMenuItem<int>(
                          value: year,
                          child: Text(NumberFormatter.yearRange(year)),
                        ),
                      )
                      .toList(),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.surface,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: AppTheme.border),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          NumberFormatter.yearRange(_viewModel.selectedYear),
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                        const SizedBox(width: 2),
                        const Icon(
                          Icons.keyboard_arrow_down_rounded,
                          size: 16,
                          color: AppTheme.textSecondary,
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: _viewModel,
        builder: (context, _) {
          if (_viewModel.isLoading) {
            return const LoadingView(message: 'Memuat ringkasan emisi...');
          }

          final dashboard = _viewModel.dashboard;
          if (dashboard == null && _viewModel.errorMessage != null) {
            return RefreshIndicator(
              onRefresh: _viewModel.loadDashboard,
              child: ListView(
                padding: const EdgeInsets.all(AppTheme.pagePadding),
                children: [
                  EmptyState(
                    icon: Icons.cloud_off_rounded,
                    title: 'Dasbor Belum Bisa Dimuat',
                    message: _viewModel.errorMessage!,
                    actionLabel: 'Muat Ulang',
                    onAction: _viewModel.loadDashboard,
                  ),
                ],
              ),
            );
          }

          if (dashboard == null || !_viewModel.hasData) {
            return RefreshIndicator(
              onRefresh: _viewModel.loadDashboard,
              child: ListView(
                padding: const EdgeInsets.all(AppTheme.pagePadding),
                children: [
                  EmptyState(
                    icon: Icons.bar_chart_rounded,
                    title: 'Belum Ada Data Emisi',
                    message:
                        'Mulai catat aktivitas perusahaan di Kalkulator untuk melihat ringkasan, grafik tren bulanan, dan rekomendasi penurunan.',
                    actionLabel: 'Mulai Isi Kalkulator',
                    onAction: () => widget.onOpenCalculator(),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: _viewModel.loadDashboard,
            child: ListView(
              padding: const EdgeInsets.all(AppTheme.pagePadding),
              children: [
                DashboardSummaryCards(
                  dashboard: dashboard,
                  completedCategoriesCount: _viewModel.completedCategoriesCount,
                  totalCategoriesCount: _viewModel.totalCategoriesCount,
                ),
                const SizedBox(height: 14),
                MonthlyTrendChartCard(
                  points: _viewModel.monthlyTrend,
                  year: _viewModel.selectedYear,
                  mode: _viewModel.trendMode,
                  onModeChanged: _viewModel.setTrendMode,
                ),
                const SizedBox(height: 14),
                TopSourcesListCard(
                  sources: dashboard.topSources,
                  onOpenRecommendations: widget.onOpenRecommendations,
                ),
                const SizedBox(height: 14),
                InputHistoryListCard(
                  items: _viewModel.historyItems,
                  onOpenCategory: (categoryId) =>
                      widget.onOpenCalculator(categoryId: categoryId),
                  onOpenCalculator: () => widget.onOpenCalculator(),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
