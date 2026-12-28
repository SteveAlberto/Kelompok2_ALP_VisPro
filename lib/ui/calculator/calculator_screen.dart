import 'package:c_metric/app/app_config.dart';
import 'package:c_metric/app/app_theme.dart';
import 'package:c_metric/dependencies.dart';
import 'package:c_metric/domain/models/category_summary.dart';
import 'package:c_metric/domain/rules/messages.dart';
import 'package:c_metric/ui/shared/app_snack_bar.dart';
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
  CategorySummaryResponse? _summary;
  bool _isLoading = true;
  int? _highlightedCategoryId;

  @override
  void initState() {
    super.initState();
    _loadSummary();
  }

  @override
  void didUpdateWidget(covariant CalculatorScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialCategoryId != null &&
        widget.initialCategoryId != oldWidget.initialCategoryId) {
      setState(() => _highlightedCategoryId = widget.initialCategoryId);
      widget.onInitialCategoryHandled();
    }
  }

  Future<void> _loadSummary() async {
    setState(() => _isLoading = true);
    final result = await widget.dependencies.emissionRepository
        .getCategorySummary(year: AppConfig.defaultYear);
    if (!mounted) {
      return;
    }
    if (result.isUnauthorized) {
      await widget.dependencies.sessionController.handleUnauthorized();
      return;
    }
    if (result.isFailure) {
      AppSnackBar.showError(context, result.message);
    }
    setState(() {
      _summary = result.data;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Kalkulator Emisi')),
      body: _isLoading
          ? const LoadingView(message: 'Memuat kategori emisi...')
          : RefreshIndicator(
              onRefresh: _loadSummary,
              child: ListView(
                padding: const EdgeInsets.all(AppTheme.pagePadding),
                children: [
                  if (_highlightedCategoryId != null) ...[
                    Card(
                      color: AppTheme.primarySoft,
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Text(
                          'Membuka kategori pilihan #$_highlightedCategoryId dari Dasbor.',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.primary,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  const Text(
                    'Kerangka tab Kalkulator siap dilengkapi pada branch FE 2.',
                    style: TextStyle(
                      fontSize: 13,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (_summary != null)
                    ...[1, 2, 3].map((scope) {
                      final progress = _summary!.progressForScope(scope);
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Card(
                          child: ListTile(
                            title: Text(
                              AppMessages.scopeLabel(scope),
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            subtitle: Text(
                              AppMessages.scopeSubtitle(scope),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 13),
                            ),
                            trailing: Text(
                              '${progress.done}/${progress.total}',
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: AppTheme.primary,
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                ],
              ),
            ),
    );
  }
}
