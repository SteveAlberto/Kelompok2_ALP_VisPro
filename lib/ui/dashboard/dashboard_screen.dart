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
import 'package:c_metric/ui/shared/page_header.dart';
import 'package:flutter/material.dart';

class DashboardScreen extends StatefulWidget {
  final Dependencies dependencies;
  final int dataVersion;
  final VoidCallback onOpenRecommendations;
  final void Function({int? categoryId}) onOpenCalculator;

  const DashboardScreen({
    super.key,
    required this.dependencies,
    this.dataVersion = 0,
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
      loadDashboardUseCase: widget.dependencies.loadDashboardUseCase,
      loadCategoriesUseCase: widget.dependencies.loadCategoriesUseCase,
      sessionController: widget.dependencies.sessionController,
    );
    _viewModel.loadDashboard();
  }

  @override
  void didUpdateWidget(covariant DashboardScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.dataVersion != oldWidget.dataVersion) {
      _viewModel.loadDashboard(showLoader: false);
    }
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  Widget _buildQuickActionStrip() {
    return Row(
      children: [
        Expanded(
          child: Container(
            height: 40,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppTheme.border),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.date_range_outlined,
                  size: 16,
                  color: AppTheme.primary,
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    'Periode: ${NumberFormatter.yearRange(_viewModel.selectedYear)}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 10),
        SizedBox(
          height: 40,
          child: ElevatedButton.icon(
            onPressed: () => widget.onOpenCalculator(),
            icon: const Icon(Icons.add_rounded, size: 17),
            label: const Text(
              'Hitung Emisi',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primary,
              foregroundColor: Colors.white,
              elevation: 0,
              minimumSize: const Size(0, 40),
              padding: const EdgeInsets.symmetric(horizontal: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([
        _viewModel,
        widget.dependencies.sessionController,
      ]),
      builder: (context, _) {
        final companyName =
            widget.dependencies.sessionController.session?.companyName ??
                'C-Metric';
        final dashboard = _viewModel.dashboard;

        Widget content;
        if (_viewModel.isLoading) {
          content = const LoadingView(message: 'Memuat ringkasan emisi...');
        } else if (dashboard == null && _viewModel.errorMessage != null) {
          content = RefreshIndicator(
            onRefresh: _viewModel.loadDashboard,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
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
        } else if (dashboard == null || !_viewModel.hasData) {
          content = RefreshIndicator(
            onRefresh: _viewModel.loadDashboard,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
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
        } else {
          content = RefreshIndicator(
            onRefresh: _viewModel.loadDashboard,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(AppTheme.pagePadding),
              children: [
                _buildQuickActionStrip(),
                const SizedBox(height: 14),
                TopSourcesListCard(
                  year: _viewModel.selectedYear,
                  sources: dashboard.topSources,
                  onOpenRecommendations: widget.onOpenRecommendations,
                ),
                const SizedBox(height: 14),
                MonthlyTrendChartCard(
                  points: _viewModel.monthlyTrend,
                  year: _viewModel.selectedYear,
                  selectedMonthIndex: _viewModel.selectedMonthIndex,
                  onSelectMonth: _viewModel.selectMonth,
                ),
                const SizedBox(height: 14),
                DashboardSummaryCards(
                  dashboard: dashboard,
                  selectedMonth: _viewModel.selectedMonthPoint,
                  selectedMonthChangePercent:
                      _viewModel.selectedMonthChangePercent,
                  completedCategoriesCount:
                      _viewModel.completedCategoriesCount,
                  totalCategoriesCount: _viewModel.totalCategoriesCount,
                  onOpenCalculator: () => widget.onOpenCalculator(),
                ),
                const SizedBox(height: 14),
                InputHistoryListCard(
                  year: _viewModel.selectedYear,
                  items: _viewModel.historyItems,
                  onOpenCategory: (categoryId) =>
                      widget.onOpenCalculator(categoryId: categoryId),
                  onOpenCalculator: () => widget.onOpenCalculator(),
                ),
              ],
            ),
          );
        }

        return Scaffold(
          backgroundColor: AppTheme.background,
          body: Column(
            children: [
              PageHeader(
                title: 'Dasbor Emisi Karbon',
                subtitle: companyName,
                trailing: PageYearPicker(
                  selectedYear: _viewModel.selectedYear,
                  years: DashboardViewModel.availableYears,
                  onSelected: _viewModel.selectYear,
                ),
              ),
              Expanded(child: content),
            ],
          ),
        );
      },
    );
  }
}
