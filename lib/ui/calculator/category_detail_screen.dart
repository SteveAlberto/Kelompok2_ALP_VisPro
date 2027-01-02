import 'package:c_metric/app/app_theme.dart';
import 'package:c_metric/dependencies.dart';
import 'package:c_metric/domain/models/emission_item.dart';
import 'package:c_metric/domain/rules/messages.dart';
import 'package:c_metric/ui/calculator/calculator_view_model.dart';
import 'package:c_metric/ui/calculator/item_form_sheet.dart';
import 'package:c_metric/ui/calculator/widgets/calculator_style.dart';
import 'package:c_metric/ui/calculator/widgets/item_card.dart';
import 'package:c_metric/ui/shared/app_snack_bar.dart';
import 'package:c_metric/ui/shared/empty_state.dart';
import 'package:c_metric/ui/shared/loading_view.dart';
import 'package:c_metric/ui/shared/number_formatter.dart';
import 'package:c_metric/ui/shared/primary_button.dart';
import 'package:flutter/material.dart';

class CategoryDetailScreen extends StatefulWidget {
  final Dependencies dependencies;
  final int categoryId;
  final int scope;
  final String categoryName;
  final int year;
  final bool supportsEstimate;
  final String initialStatus;
  final double initialCo2eTon;

  const CategoryDetailScreen({
    super.key,
    required this.dependencies,
    required this.categoryId,
    required this.scope,
    required this.categoryName,
    required this.year,
    required this.supportsEstimate,
    required this.initialStatus,
    required this.initialCo2eTon,
  });

  @override
  State<CategoryDetailScreen> createState() => _CategoryDetailScreenState();
}

class _CategoryDetailScreenState extends State<CategoryDetailScreen> {
  late final CategoryDetailViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = CategoryDetailViewModel(
      loadCategoriesUseCase: widget.dependencies.loadCategoriesUseCase,
      loadFactorsUseCase: widget.dependencies.loadFactorsUseCase,
      deleteItemUseCase: widget.dependencies.deleteItemUseCase,
      setCategoryStatusUseCase: widget.dependencies.setCategoryStatusUseCase,
      categoryId: widget.categoryId,
      scope: widget.scope,
      categoryName: widget.categoryName,
      year: widget.year,
      supportsEstimate: widget.supportsEstimate,
      initialStatus: widget.initialStatus,
      initialCo2eTon: widget.initialCo2eTon,
    );
    _viewModel.addListener(_onViewModelChanged);
    _viewModel.loadDetail();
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

  Future<void> _openForm({EmissionItem? existingItem}) async {
    final result = await ItemFormSheet.show(
      context,
      dependencies: widget.dependencies,
      categoryId: widget.categoryId,
      scope: widget.scope,
      categoryName: widget.categoryName,
      year: widget.year,
      supportsEstimate: widget.supportsEstimate,
      initialFactors: _viewModel.factors,
      existingItem: existingItem,
    );
    if (!mounted || result == null) {
      return;
    }
    _viewModel.applyMutation(result, isEdit: existingItem != null);
    AppSnackBar.showSuccess(
      context,
      existingItem != null
          ? 'Perubahan data berhasil disimpan.'
          : 'Data emisi berhasil ditambahkan.',
    );
  }

  Future<void> _confirmDelete(EmissionItem item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus Data Emisi?'),
        content: Text(
          'Data "${item.name}" akan dihapus dari kategori ini. Tindakan ini tidak dapat dibatalkan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: TextButton.styleFrom(foregroundColor: CalculatorPalette.danger),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) {
      return;
    }

    final result = await _viewModel.deleteItem(item.itemId);
    if (!mounted) {
      return;
    }
    if (result.isUnauthorized) {
      await widget.dependencies.sessionController.handleUnauthorized();
      return;
    }
    if (result.isFailure) {
      AppSnackBar.showError(context, result.message);
      return;
    }
    AppSnackBar.showSuccess(context, 'Data emisi berhasil dihapus.');
  }

  Future<void> _handleNotRelevantToggle(bool? value) async {
    final nextValue = value ?? false;
    final result = await _viewModel.toggleNotRelevant(nextValue);
    if (!mounted) {
      return;
    }
    if (result.isUnauthorized) {
      await widget.dependencies.sessionController.handleUnauthorized();
      return;
    }
    if (result.isFailure) {
      if (!nextValue) {
        AppSnackBar.showInfo(context, result.message);
      } else {
        AppSnackBar.showError(context, result.message);
      }
      return;
    }
    AppSnackBar.showSuccess(
      context,
      'Kategori ditandai tidak dipakai untuk tahun ${widget.year}.',
    );
  }

  Future<void> _saveAsRecorded() async {
    final result = await _viewModel.saveAsRecorded();
    if (!mounted) {
      return;
    }
    if (result.isUnauthorized) {
      await widget.dependencies.sessionController.handleUnauthorized();
      return;
    }
    if (result.isFailure) {
      AppSnackBar.showError(context, result.message);
      return;
    }
    AppSnackBar.showSuccess(context, 'Kategori berhasil disimpan dan selesai.');
    Navigator.of(context).pop(true);
  }

  Widget _buildStatusPill(String status) {
    final Color bg;
    final Color fg;
    switch (status) {
      case 'recorded':
        bg = CalculatorPalette.successBg;
        fg = CalculatorPalette.successText;
      case 'draft':
        bg = CalculatorPalette.warningBg;
        fg = CalculatorPalette.warningText;
      default:
        bg = CalculatorPalette.chipBlue;
        fg = CalculatorPalette.textSecondary;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        AppMessages.categoryStatusLabel(status),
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
    final step = CategoryIconMedallion.stepInScope(widget.categoryId);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          Navigator.of(context).pop(_viewModel.hasChanges);
        }
      },
      child: ListenableBuilder(
        listenable: _viewModel,
        builder: (context, _) {
          return Scaffold(
            backgroundColor: CalculatorPalette.pageBg,
            appBar: AppBar(
              backgroundColor: CalculatorPalette.surface,
              foregroundColor: CalculatorPalette.textPrimary,
              surfaceTintColor: Colors.transparent,
              shape: const Border(
                bottom: BorderSide(color: CalculatorPalette.border),
              ),
              title: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.categoryName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: CalculatorPalette.tealHeading,
                    ),
                  ),
                  Text(
                    'Scope ${widget.scope} · ${AppMessages.scopeLabel(widget.scope)} · ${widget.year}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w500,
                      color: CalculatorPalette.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            body: _viewModel.isLoading
                ? const LoadingView(message: 'Memuat data kategori...')
                : RefreshIndicator(
                    color: CalculatorPalette.brandBlue,
                    onRefresh: () => _viewModel.loadDetail(showLoading: false),
                    child: ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.all(AppTheme.pagePadding),
                      children: [
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: CalculatorPalette.surface,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: CalculatorPalette.border),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  CategoryIconMedallion(
                                    categoryId: widget.categoryId,
                                    size: 50,
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          widget.categoryName,
                                          style: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w800,
                                            color: CalculatorPalette.textPrimary,
                                            height: 1.25,
                                          ),
                                        ),
                                        const SizedBox(height: 6),
                                        Wrap(
                                          spacing: 6,
                                          runSpacing: 6,
                                          children: [
                                            _buildStatusPill(_viewModel.status),
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                horizontal: 8,
                                                vertical: 4,
                                              ),
                                              decoration: BoxDecoration(
                                                color:
                                                    CalculatorPalette.softBlue,
                                                borderRadius:
                                                    BorderRadius.circular(6),
                                                border: Border.all(
                                                  color:
                                                      CalculatorPalette.border,
                                                ),
                                              ),
                                              child: Text(
                                                'Langkah $step / 5',
                                                style: const TextStyle(
                                                  fontSize: 11,
                                                  fontWeight: FontWeight.w600,
                                                  color: CalculatorPalette
                                                      .textSecondary,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Text(
                                CategoryIconMedallion.descriptionForCategory(
                                  widget.categoryId,
                                ),
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  color: CalculatorPalette.textSecondary,
                                  height: 1.4,
                                ),
                              ),
                              const SizedBox(height: 12),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 12,
                                ),
                                decoration: BoxDecoration(
                                  color: CalculatorPalette.softBlue,
                                  borderRadius: BorderRadius.circular(10),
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
                                          const Text(
                                            'Total Emisi Kategori',
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: CalculatorPalette
                                                  .textSecondary,
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            NumberFormatter.tonsCo2e(
                                              _viewModel.totalCo2eTon,
                                            ),
                                            style: const TextStyle(
                                              fontSize: 19,
                                              fontWeight: FontWeight.w800,
                                              color: CalculatorPalette.ecoGreen,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 6,
                                      ),
                                      decoration: BoxDecoration(
                                        color: CalculatorPalette.surface,
                                        borderRadius: BorderRadius.circular(8),
                                        border: Border.all(
                                          color: CalculatorPalette.border,
                                        ),
                                      ),
                                      child: Text(
                                        '${_viewModel.items.length} data',
                                        style: const TextStyle(
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w700,
                                          color: CalculatorPalette.textPrimary,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        Container(
                          decoration: BoxDecoration(
                            color: CalculatorPalette.surface,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: CalculatorPalette.border),
                          ),
                          child: CheckboxListTile(
                            value: _viewModel.isNotRelevant,
                            onChanged: _viewModel.isSavingStatus
                                ? null
                                : _handleNotRelevantToggle,
                            activeColor: CalculatorPalette.brandBlue,
                            controlAffinity: ListTileControlAffinity.leading,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 4,
                            ),
                            title: const Text(
                              'Kategori ini tidak dipakai perusahaan',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: CalculatorPalette.textPrimary,
                              ),
                            ),
                            subtitle: Text(
                              'Aktifkan jika tidak ada aktivitas ini di tahun ${widget.year}.',
                              style: const TextStyle(
                                fontSize: 12,
                                color: CalculatorPalette.textSecondary,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                'Daftar ${widget.categoryName} Tercatat',
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 15.5,
                                  fontWeight: FontWeight.w700,
                                  color: CalculatorPalette.tealHeading,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            ElevatedButton.icon(
                              onPressed: () => _openForm(),
                              icon: const Icon(Icons.add_rounded, size: 18),
                              label: const Text('Tambah Data'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: CalculatorPalette.brandBlue,
                                foregroundColor: Colors.white,
                                elevation: 0,
                                minimumSize: const Size(0, 40),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 8,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                textStyle: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        if (_viewModel.items.isEmpty)
                          EmptyState(
                            icon: _viewModel.isNotRelevant
                                ? Icons.block_outlined
                                : Icons.post_add_rounded,
                            title: _viewModel.isNotRelevant
                                ? 'Kategori Ditandai Tidak Dipakai'
                                : 'Belum Ada Data Tercatat',
                            message: _viewModel.isNotRelevant
                                ? 'Kategori ini sudah dihitung selesai sebagai tidak dipakai. Jika nanti ada aktivitas, tambahkan data baru di sini.'
                                : 'Tambahkan minimal 1 data aktivitas perusahaan untuk mulai menghitung emisi pada kategori ini.',
                            actionLabel: '+ Tambah Data',
                            onAction: () => _openForm(),
                          )
                        else ...[
                          if (_viewModel.status == 'recorded') ...[
                            Container(
                              padding: const EdgeInsets.all(12),
                              margin: const EdgeInsets.only(bottom: 10),
                              decoration: BoxDecoration(
                                color: CalculatorPalette.softBlue,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: CalculatorPalette.border,
                                ),
                              ),
                              child: const Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Icon(
                                    Icons.check_circle_outline_rounded,
                                    size: 18,
                                    color: CalculatorPalette.ecoGreen,
                                  ),
                                  SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      'Kategori ini sudah tercatat selesai. Menambah atau mengubah data akan mengubah statusnya kembali ke Masih Draf.',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: CalculatorPalette.textSecondary,
                                        height: 1.35,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                          ..._viewModel.items.map(
                            (item) => Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: ItemCard(
                                item: item,
                                isDeleting:
                                    _viewModel.deletingItemId == item.itemId,
                                onEdit: () => _openForm(existingItem: item),
                                onDelete: () => _confirmDelete(item),
                              ),
                            ),
                          ),
                        ],
                        const SizedBox(height: 16),
                      ],
                    ),
                  ),
            bottomNavigationBar: SafeArea(
              child: Container(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                decoration: const BoxDecoration(
                  color: CalculatorPalette.surface,
                  border: Border(
                    top: BorderSide(color: CalculatorPalette.border),
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (_viewModel.items.isEmpty && !_viewModel.isNotRelevant)
                      const Padding(
                        padding: EdgeInsets.only(bottom: 8),
                        child: Text(
                          'Tambahkan minimal 1 data atau tandai kategori tidak dipakai.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 12,
                            color: CalculatorPalette.textSecondary,
                          ),
                        ),
                      ),
                    PrimaryButton(
                      label: 'Simpan & Selesai',
                      color: CalculatorPalette.brandBlue,
                      icon: Icons.check_rounded,
                      isLoading: _viewModel.isSavingStatus,
                      onPressed:
                          _viewModel.canSaveRecorded ? _saveAsRecorded : null,
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
