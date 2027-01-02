import 'package:c_metric/dependencies.dart';
import 'package:c_metric/ui/dashboard/dashboard_view_model.dart';
import 'package:c_metric/ui/dashboard/widgets/input_history_list.dart';
import 'package:c_metric/ui/dashboard/widgets/monthly_trend_chart.dart';
import 'package:c_metric/ui/dashboard/widgets/summary_cards.dart';
import 'package:c_metric/ui/dashboard/widgets/top_sources_list.dart';
import 'package:c_metric/ui/shared/empty_state.dart';
import 'package:c_metric/ui/shared/loading_view.dart';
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
      loadDashboardUseCase: widget.dependencies.loadDashboardUseCase,
      loadCategoriesUseCase: widget.dependencies.loadCategoriesUseCase,
      sessionController: widget.dependencies.sessionController,
    );
    _viewModel.loadDashboard();
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  Widget _buildHeader(String companyName) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Dasbor Emisi Karbon',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w700,
            color: Color(0xFF00561C),
            letterSpacing: -0.35,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Ringkasan jejak karbon operasional $companyName — Tahun ${_viewModel.selectedYear}.',
          style: const TextStyle(
            fontSize: 13,
            color: Color(0xFF44474F),
            height: 1.4,
          ),
        ),
        const SizedBox(height: 14),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            PopupMenuButton<int>(
              initialValue: _viewModel.selectedYear,
              onSelected: _viewModel.selectYear,
              itemBuilder: (context) => DashboardViewModel.availableYears
                  .map(
                    (year) => PopupMenuItem<int>(
                      value: year,
                      child: Text('Tahun: $year'),
                    ),
                  )
                  .toList(),
              child: Container(
                height: 40,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFFC2C6D4)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Tahun: ${_viewModel.selectedYear}',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF191C20),
                      ),
                    ),
                    const SizedBox(width: 6),
                    const Icon(
                      Icons.keyboard_arrow_down_rounded,
                      size: 18,
                      color: Color(0xFF44474F),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(
              height: 40,
              child: ElevatedButton.icon(
                onPressed: () => widget.onOpenCalculator(),
                icon: const Icon(Icons.add_rounded, size: 17),
                label: const Text(
                  'Hitung Emisi Baru',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF004795),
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
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FF),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: Listenable.merge([
            _viewModel,
            widget.dependencies.sessionController,
          ]),
          builder: (context, _) {
            final companyName =
                widget.dependencies.sessionController.session?.companyName ??
                    'C-Metric';
            if (_viewModel.isLoading) {
              return const LoadingView(message: 'Memuat ringkasan emisi...');
            }

            final dashboard = _viewModel.dashboard;
            if (dashboard == null && _viewModel.errorMessage != null) {
              return RefreshIndicator(
                onRefresh: _viewModel.loadDashboard,
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    _buildHeader(companyName),
                    const SizedBox(height: 16),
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
                  padding: const EdgeInsets.all(16),
                  children: [
                    _buildHeader(companyName),
                    const SizedBox(height: 16),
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
                padding: const EdgeInsets.all(16),
                children: [
                  _buildHeader(companyName),
                  const SizedBox(height: 16),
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
          },
        ),
      ),
    );
  }
}
