import 'package:c_metric/app/app_theme.dart';
import 'package:c_metric/dependencies.dart';
import 'package:c_metric/domain/models/category_summary.dart';
import 'package:c_metric/domain/rules/messages.dart';
import 'package:c_metric/ui/calculator/calculator_view_model.dart';
import 'package:c_metric/ui/calculator/category_detail_screen.dart';
import 'package:c_metric/ui/calculator/widgets/calculator_style.dart';
import 'package:c_metric/ui/calculator/widgets/category_card.dart';
import 'package:c_metric/ui/calculator/widgets/progress_card.dart';
import 'package:c_metric/ui/calculator/widgets/scope_tabs.dart';
import 'package:c_metric/ui/shared/app_snack_bar.dart';
import 'package:c_metric/ui/shared/empty_state.dart';
import 'package:c_metric/ui/shared/loading_view.dart';
import 'package:c_metric/ui/shared/number_formatter.dart';
import 'package:c_metric/ui/shared/primary_button.dart';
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
  int? _lastOpenedCategoryId;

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
    setState(() => _lastOpenedCategoryId = item.categoryId);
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

  Future<void> _showScopeSummarySheet() async {
    final scope = _viewModel.selectedScope;
    final categories = _viewModel.currentScopeCategories;
    final scopeTotal = _viewModel.currentScopeTotalCo2e;
    final progress = _viewModel.currentScopeProgress;
    final remaining = (progress.total - progress.done).clamp(0, progress.total);

    final selectedToEdit = await showModalBottomSheet<CategorySummaryItem>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: CalculatorPalette.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(sheetContext).size.height * 0.85,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 10),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: CalculatorPalette.border,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Ringkasan Scope $scope',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: CalculatorPalette.tealHeading,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Periode ${NumberFormatter.yearRange(_viewModel.selectedYear)} · ${AppMessages.scopeLabel(scope)}',
                            style: const TextStyle(
                              fontSize: 12.5,
                              color: CalculatorPalette.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    InkWell(
                      borderRadius: BorderRadius.circular(8),
                      onTap: () => Navigator.of(sheetContext).pop(),
                      child: Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: CalculatorPalette.border),
                        ),
                        child: const Icon(Icons.close_rounded, size: 18),
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(color: CalculatorPalette.border, height: 1),
              Flexible(
                child: ListView.separated(
                  shrinkWrap: true,
                  padding: const EdgeInsets.all(16),
                  itemCount: categories.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final cat = categories[index];
                    return Container(
                      decoration: BoxDecoration(
                        color: CalculatorPalette.surface,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: CalculatorPalette.border),
                      ),
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 4,
                        ),
                        leading: CategoryIconMedallion(
                          categoryId: cat.categoryId,
                          size: 38,
                        ),
                        title: Text(
                          cat.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: CalculatorPalette.textPrimary,
                          ),
                        ),
                        subtitle: Text(
                          '${AppMessages.categoryStatusLabel(cat.status)} · ${NumberFormatter.tonsCo2e(cat.co2eTon)}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12,
                            color: CalculatorPalette.textSecondary,
                          ),
                        ),
                        trailing: TextButton(
                          onPressed: () => Navigator.of(sheetContext).pop(cat),
                          style: TextButton.styleFrom(
                            foregroundColor: CalculatorPalette.brandBlue,
                            minimumSize: const Size(0, 36),
                          ),
                          child: const Text(
                            'Ubah',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              decoration: TextDecoration.underline,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: const BoxDecoration(
                  color: CalculatorPalette.surface,
                  border: Border(
                    top: BorderSide(color: CalculatorPalette.border),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Total Scope $scope: ${NumberFormatter.tonsCo2e(scopeTotal)}',
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                  color: CalculatorPalette.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                remaining > 0
                                    ? '$remaining kategori belum selesai dan dihitung 0 ton CO₂e.'
                                    : 'Seluruh kategori pada Scope $scope sudah selesai.',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: CalculatorPalette.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: () => Navigator.of(sheetContext).pop(),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: CalculatorPalette.brandBlue,
                        foregroundColor: Colors.white,
                        minimumSize: const Size(
                          double.infinity,
                          AppTheme.minButtonHeight,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: const Text('Tutup Ringkasan'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );

    if (selectedToEdit != null && mounted) {
      await _openCategoryDetail(selectedToEdit);
    }
  }

  Widget _buildCategoryGrid(List<CategorySummaryItem> categories) {
    final rows = <Widget>[];
    for (var i = 0; i < categories.length; i += 2) {
      final first = categories[i];
      final hasSecond = i + 1 < categories.length;

      if (hasSecond) {
        final second = categories[i + 1];
        rows.add(
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: CategoryCard(
                  category: first,
                  supportsEstimate:
                      _viewModel.supportsEstimateFor(first.categoryId),
                  isHighlighted: _lastOpenedCategoryId == first.categoryId,
                  onTap: () => _openCategoryDetail(first),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: CategoryCard(
                  category: second,
                  supportsEstimate:
                      _viewModel.supportsEstimateFor(second.categoryId),
                  isHighlighted: _lastOpenedCategoryId == second.categoryId,
                  onTap: () => _openCategoryDetail(second),
                ),
              ),
            ],
          ),
        );
      } else {
        rows.add(
          CategoryCard(
            category: first,
            supportsEstimate: _viewModel.supportsEstimateFor(first.categoryId),
            isHighlighted: _lastOpenedCategoryId == first.categoryId,
            onTap: () => _openCategoryDetail(first),
          ),
        );
      }

      if (i + 2 < categories.length) {
        rows.add(const SizedBox(height: 10));
      }
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: rows,
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _viewModel,
      builder: (context, _) {
        final categories = _viewModel.currentScopeCategories;
        final scope = _viewModel.selectedScope;

        return Scaffold(
          backgroundColor: CalculatorPalette.pageBg,
          body: Column(
            children: [
              const CalculatorPageBanner(
                title: 'Kalkulator Emisi',
                subtitle: 'Hitung dan catat jejak karbon operasional per periode',
              ),
              Expanded(
                child: _viewModel.isLoading
                    ? const LoadingView(message: 'Memuat kategori emisi...')
                    : RefreshIndicator(
                        color: CalculatorPalette.brandBlue,
                        onRefresh: () =>
                            _viewModel.loadSummary(showLoading: false),
                        child: ListView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.all(AppTheme.pagePadding),
                          children: [
                            Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: CalculatorPalette.surface,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: CalculatorPalette.border,
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Periode Perhitungan',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                      color: CalculatorPalette.tealHeading,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  const Text(
                                    'Pilih tahun laporan sebelum mengisi atau meninjau data emisi.',
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: CalculatorPalette.textSecondary,
                                      height: 1.35,
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  Row(
                                    children: [
                                      PopupMenuButton<int>(
                                        initialValue: _viewModel.selectedYear,
                                        onSelected: _viewModel.setYear,
                                        itemBuilder: (context) => _viewModel
                                            .availableYears
                                            .map(
                                              (year) => PopupMenuItem<int>(
                                                value: year,
                                                child: Row(
                                                  children: [
                                                    Expanded(
                                                      child: Text('Tahun $year'),
                                                    ),
                                                    if (year ==
                                                        _viewModel.selectedYear)
                                                      const Icon(
                                                        Icons.check_rounded,
                                                        size: 18,
                                                        color: CalculatorPalette
                                                            .brandBlue,
                                                      ),
                                                  ],
                                                ),
                                              ),
                                            )
                                            .toList(),
                                        child: Container(
                                          height: 40,
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 12,
                                          ),
                                          decoration: BoxDecoration(
                                            color: CalculatorPalette.surface,
                                            borderRadius:
                                                BorderRadius.circular(8),
                                            border: Border.all(
                                              color: CalculatorPalette.border,
                                            ),
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Text(
                                                '${_viewModel.selectedYear}',
                                                style: const TextStyle(
                                                  fontSize: 13.5,
                                                  fontWeight: FontWeight.w600,
                                                  color: CalculatorPalette
                                                      .textPrimary,
                                                ),
                                              ),
                                              const SizedBox(width: 6),
                                              const Icon(
                                                Icons
                                                    .keyboard_arrow_down_rounded,
                                                size: 18,
                                                color: CalculatorPalette
                                                    .textSecondary,
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Container(
                                          height: 40,
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 12,
                                          ),
                                          alignment: Alignment.centerLeft,
                                          decoration: BoxDecoration(
                                            color: CalculatorPalette.chipBlue,
                                            borderRadius:
                                                BorderRadius.circular(8),
                                          ),
                                          child: Text(
                                            'Periode: ${NumberFormatter.yearRange(_viewModel.selectedYear)}',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontSize: 13,
                                              fontWeight: FontWeight.w700,
                                              color:
                                                  CalculatorPalette.textPrimary,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 16),
                            if (_viewModel.summary == null) ...[
                              const EmptyState(
                                icon: Icons.cloud_off_rounded,
                                title: 'Data Kalkulator Belum Termuat',
                                message:
                                    'Periksa koneksi internet lalu coba muat ulang untuk menampilkan 15 kategori emisi.',
                              ),
                              const SizedBox(height: 12),
                              PrimaryButton(
                                label: 'Muat Ulang',
                                color: CalculatorPalette.brandBlue,
                                onPressed: () => _viewModel.loadSummary(),
                              ),
                            ]
                            else ...[
                              ScopeTabs(
                                selectedScope: scope,
                                progressForScope: _viewModel.progressForScope,
                                onScopeSelected: _viewModel.setScope,
                              ),
                              const SizedBox(height: 16),
                              ProgressCard(
                                scope: scope,
                                year: _viewModel.selectedYear,
                                progress: _viewModel.currentScopeProgress,
                                scopeTotalCo2e:
                                    _viewModel.currentScopeTotalCo2e,
                                yearTotalCo2e: _viewModel.yearTotalCo2e,
                              ),
                              const SizedBox(height: 16),
                              _buildCategoryGrid(categories),
                              const SizedBox(height: 16),
                              Container(
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: CalculatorPalette.surface,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: CalculatorPalette.border,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'Total tercatat Scope $scope',
                                            style: const TextStyle(
                                              fontSize: 12,
                                              color: CalculatorPalette
                                                  .textSecondary,
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            NumberFormatter.tonsCo2e(
                                              _viewModel.currentScopeTotalCo2e,
                                            ),
                                            style: const TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.w800,
                                              color:
                                                  CalculatorPalette.textPrimary,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    OutlinedButton(
                                      onPressed: _showScopeSummarySheet,
                                      style: OutlinedButton.styleFrom(
                                        foregroundColor:
                                            CalculatorPalette.textPrimary,
                                        side: const BorderSide(
                                          color: CalculatorPalette.border,
                                        ),
                                        minimumSize: const Size(0, 42),
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 14,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(8),
                                        ),
                                      ),
                                      child: Text(
                                        'Ringkasan Scope $scope',
                                        style: const TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 12),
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
