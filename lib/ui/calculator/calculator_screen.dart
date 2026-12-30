import 'package:c_metric/app/app_theme.dart';
import 'package:c_metric/dependencies.dart';
import 'package:c_metric/domain/models/category_summary.dart';
import 'package:c_metric/ui/calculator/calculator_view_model.dart';
import 'package:c_metric/ui/calculator/category_detail_screen.dart';
import 'package:c_metric/ui/calculator/widgets/category_card.dart';
import 'package:c_metric/ui/calculator/widgets/progress_card.dart';
import 'package:c_metric/ui/calculator/widgets/scope_tabs.dart';
import 'package:c_metric/ui/shared/app_snack_bar.dart';
import 'package:c_metric/ui/shared/empty_state.dart';
import 'package:c_metric/ui/shared/loading_view.dart';
import 'package:flutter/material.dart';

class CalculatorScreen extends StatefulWidget {
  final Dependencies dependencies;
  final int? initialCategoryId;
  final VoidCallback onInitialCategoryHandled;

  const CalculatorScreen({
    super.key,
    required this.dependencies,
    this.initialCategoryId,
    required this.onInitialCategoryHandled,
  });

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  late final CalculatorViewModel _viewModel;
  int? _pendingCategoryId;

  @override
  void initState() {
    super.initState();
    _pendingCategoryId = widget.initialCategoryId;
    _viewModel = CalculatorViewModel(
      emissionRepository: widget.dependencies.emissionRepository,
    );
    _viewModel.addListener(_onViewModelChanged);
    _viewModel.loadSummary();
  }

  @override
  void didUpdateWidget(covariant CalculatorScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialCategoryId != null &&
        widget.initialCategoryId != oldWidget.initialCategoryId) {
      _pendingCategoryId = widget.initialCategoryId;
      _tryOpenPendingCategory();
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
    _tryOpenPendingCategory();
  }

  void _tryOpenPendingCategory() {
    final targetId = _pendingCategoryId;
    if (targetId == null || _viewModel.isLoading || _viewModel.summary == null) {
      return;
    }
    final targetItem = _viewModel.findSummaryItem(targetId);
    _pendingCategoryId = null;
    widget.onInitialCategoryHandled();

    if (targetItem == null) {
      return;
    }
    _viewModel.setScope(targetItem.scope);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _openCategoryDetail(targetItem);
      }
    });
  }

  Future<void> _openCategoryDetail(CategorySummaryItem item) async {
    final changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => CategoryDetailScreen(
          dependencies: widget.dependencies,
          categoryId: item.categoryId,
          scope: item.scope,
          categoryName: item.name,
          year: _viewModel.selectedYear,
          supportsEstimate: _viewModel.supportsEstimateFor(item.categoryId),
          initialStatus: item.status,
          initialCo2eTon: item.co2eTon,
        ),
      ),
    );
    if (!mounted) {
      return;
    }
    if (changed == true) {
      await _viewModel.loadSummary(showLoading: false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _viewModel,
      builder: (context, _) {
        final categories = _viewModel.currentScopeCategories;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Kalkulator Emisi'),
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
          body: _viewModel.isLoading
              ? const LoadingView(message: 'Memuat kategori emisi...')
              : RefreshIndicator(
                  onRefresh: () => _viewModel.loadSummary(showLoading: false),
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(AppTheme.pagePadding),
                    children: [
                      if (_viewModel.summary == null)
                        EmptyState(
                          icon: Icons.cloud_off_rounded,
                          title: 'Data Kalkulator Belum Termuat',
                          message:
                              'Periksa koneksi internet lalu coba muat ulang untuk menampilkan 15 kategori emisi.',
                          actionLabel: 'Muat Ulang',
                          onAction: () => _viewModel.loadSummary(),
                        )
                      else ...[
                        ScopeTabs(
                          selectedScope: _viewModel.selectedScope,
                          progressForScope: _viewModel.progressForScope,
                          onScopeSelected: _viewModel.setScope,
                        ),
                        const SizedBox(height: 12),
                        ProgressCard(
                          scope: _viewModel.selectedScope,
                          year: _viewModel.selectedYear,
                          progress: _viewModel.currentScopeProgress,
                          scopeTotalCo2e: _viewModel.currentScopeTotalCo2e,
                          yearTotalCo2e: _viewModel.yearTotalCo2e,
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'Daftar Kategori Emisi',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 10),
                        ...categories.map(
                          (item) => Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: CategoryCard(
                              category: item,
                              supportsEstimate:
                                  _viewModel.supportsEstimateFor(
                                item.categoryId,
                              ),
                              onTap: () => _openCategoryDetail(item),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
        );
      },
    );
  }
}