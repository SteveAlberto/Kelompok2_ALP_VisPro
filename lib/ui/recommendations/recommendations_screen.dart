import 'package:c_metric/app/app_config.dart';
import 'package:c_metric/app/app_theme.dart';
import 'package:c_metric/dependencies.dart';
import 'package:c_metric/domain/models/recommendation.dart';
import 'package:c_metric/ui/shared/app_snack_bar.dart';
import 'package:c_metric/ui/shared/empty_state.dart';
import 'package:c_metric/ui/shared/loading_view.dart';
import 'package:c_metric/ui/shared/number_formatter.dart';
import 'package:c_metric/ui/shared/status_badge.dart';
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
  RecommendationListResponse? _response;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadRecommendations();
  }

  Future<void> _loadRecommendations() async {
    setState(() => _isLoading = true);
    final result = await widget.dependencies.dashboardRepository
        .getRecommendations(year: AppConfig.defaultYear);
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
      _response = result.data;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final items = _response?.recommendations ?? const [];

    return Scaffold(
      appBar: AppBar(title: const Text('Rencana & Rekomendasi')),
      body: _isLoading
          ? const LoadingView(message: 'Memuat rekomendasi...')
          : RefreshIndicator(
              onRefresh: _loadRecommendations,
              child: ListView(
                padding: const EdgeInsets.all(AppTheme.pagePadding),
                children: [
                  if (items.isEmpty)
                    const EmptyState(
                      icon: Icons.lightbulb_outline_rounded,
                      title: 'Belum Ada Rekomendasi',
                      message:
                          'Isi data di Kalkulator terlebih dulu untuk melihat saran penurunan emisi.',
                    )
                  else ...[
                    const Text(
                      'Kerangka tab Rencana siap dilengkapi pada branch FE 2.',
                      style: TextStyle(
                        fontSize: 13,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ...items.map(
                      (item) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Card(
                          child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 6,
                                  children: [
                                    StatusBadge.priority(item.priority),
                                    StatusBadge.recommendationStatus(
                                      item.status,
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  item.title,
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                    color: AppTheme.textPrimary,
                                  ),
                                ),
                                if (item.potentialReductionTon != null) ...[
                                  const SizedBox(height: 6),
                                  Text(
                                    NumberFormatter.reductionTons(
                                      item.potentialReductionTon!,
                                    ),
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: AppTheme.primary,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
    );
  }
}
