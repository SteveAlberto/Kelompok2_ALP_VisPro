import 'package:c_metric/app/app_config.dart';
import 'package:c_metric/app/app_theme.dart';
import 'package:c_metric/dependencies.dart';
import 'package:c_metric/domain/models/category_summary.dart';
import 'package:c_metric/domain/models/dashboard_data.dart';
import 'package:c_metric/domain/rules/messages.dart';
import 'package:c_metric/ui/shared/app_snack_bar.dart';
import 'package:c_metric/ui/shared/empty_state.dart';
import 'package:c_metric/ui/shared/loading_view.dart';
import 'package:c_metric/ui/shared/number_formatter.dart';
import 'package:c_metric/ui/shared/primary_button.dart';
import 'package:c_metric/ui/shared/status_badge.dart';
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
  DashboardData? _dashboard;
  CategorySummaryResponse? _summary;
  bool _isLoading = true;
  final int _selectedYear = AppConfig.defaultYear;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    final dashboardResult = await widget.dependencies.dashboardRepository
        .getDashboard(year: _selectedYear);
    final summaryResult = await widget.dependencies.emissionRepository
        .getCategorySummary(year: _selectedYear);

    if (!mounted) {
      return;
    }

    if (dashboardResult.isUnauthorized || summaryResult.isUnauthorized) {
      await widget.dependencies.sessionController.handleUnauthorized();
      return;
    }

    if (dashboardResult.isFailure) {
      AppSnackBar.showError(context, dashboardResult.message);
    } else if (summaryResult.isFailure) {
      AppSnackBar.showError(context, summaryResult.message);
    }

    setState(() {
      _dashboard = dashboardResult.data;
      _summary = summaryResult.data;
      _isLoading = false;
    });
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
            Text(
              NumberFormatter.yearRange(_selectedYear),
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: AppTheme.textSecondary,
              ),
            ),
          ],
        ),
      ),
      body: _isLoading
          ? const LoadingView(message: 'Memuat ringkasan emisi...')
          : RefreshIndicator(
              onRefresh: _loadData,
              child: ListView(
                padding: const EdgeInsets.all(AppTheme.pagePadding),
                children: [
                  if (_dashboard == null || _dashboard!.totalCo2eTon <= 0)
                    EmptyState(
                      icon: Icons.bar_chart_rounded,
                      title: 'Belum Ada Data Emisi',
                      message:
                          'Mulai catat aktivitas perusahaan di Kalkulator untuk melihat ringkasan dan grafik emisi.',
                      actionLabel: 'Mulai Isi Kalkulator',
                      onAction: () => widget.onOpenCalculator(),
                    )
                  else ...[
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Total Emisi Tahun Berjalan',
                              style: TextStyle(
                                fontSize: 13,
                                color: AppTheme.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              NumberFormatter.tonsCo2e(
                                _dashboard!.totalCo2eTon,
                              ),
                              style: const TextStyle(
                                fontSize: 26,
                                fontWeight: FontWeight.w800,
                                color: AppTheme.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 8),
                            if (_dashboard!.changeVsPreviousYearPercent != null)
                              StatusBadge(
                                label:
                                    '${NumberFormatter.percent(_dashboard!.changeVsPreviousYearPercent!, showSign: true)} vs tahun lalu',
                                textColor:
                                    _dashboard!.changeVsPreviousYearPercent! <= 0
                                        ? AppTheme.primary
                                        : AppTheme.danger,
                                backgroundColor:
                                    _dashboard!.changeVsPreviousYearPercent! <= 0
                                        ? AppTheme.primarySoft
                                        : AppTheme.dangerSoft,
                              )
                            else
                              const Text(
                                'Belum ada pembanding tahun lalu',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppTheme.textSecondary,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    ..._dashboard!.scopes.map(
                      (scope) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Card(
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
                                        AppMessages.scopeLabel(scope.scope),
                                        style: const TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w700,
                                          color: AppTheme.textPrimary,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        NumberFormatter.percent(
                                          scope.sharePercent,
                                        ),
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: AppTheme.textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Text(
                                  NumberFormatter.tonsCo2e(scope.co2eTon),
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: AppTheme.primary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    PrimaryButton(
                      label: 'Lihat Fokus Penurunan',
                      icon: Icons.lightbulb_outline_rounded,
                      onPressed: widget.onOpenRecommendations,
                    ),
                    if (_summary != null &&
                        _summary!.historyCategories.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      const Text(
                        'Riwayat Input & Laporan Emisi',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 10),
                      ..._summary!.historyCategories.map(
                        (item) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Card(
                            child: ListTile(
                              title: Text(
                                item.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              subtitle: Padding(
                                padding: const EdgeInsets.only(top: 6),
                                child: Wrap(
                                  spacing: 8,
                                  runSpacing: 6,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  children: [
                                    StatusBadge.categoryStatus(item.status),
                                    Text(
                                      NumberFormatter.tonsCo2e(item.co2eTon),
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: AppTheme.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              trailing: TextButton(
                                onPressed: () => widget.onOpenCalculator(
                                  categoryId: item.categoryId,
                                ),
                                child: Text(
                                  item.status == 'recorded'
                                      ? 'Lihat'
                                      : 'Lengkapi',
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ],
              ),
            ),
    );
  }
}
