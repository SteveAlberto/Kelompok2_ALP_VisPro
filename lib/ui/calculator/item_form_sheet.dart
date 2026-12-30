import 'package:c_metric/app/app_theme.dart';
import 'package:c_metric/dependencies.dart';
import 'package:c_metric/domain/models/emission_factor.dart';
import 'package:c_metric/domain/models/emission_item.dart';
import 'package:c_metric/domain/rules/messages.dart';
import 'package:c_metric/ui/calculator/calculator_view_model.dart';
import 'package:c_metric/ui/calculator/widgets/category_details_fields.dart';
import 'package:c_metric/ui/calculator/widgets/estimate_preview_card.dart';
import 'package:c_metric/ui/shared/loading_view.dart';
import 'package:c_metric/ui/shared/number_formatter.dart';
import 'package:c_metric/ui/shared/primary_button.dart';
import 'package:flutter/material.dart';

class ItemFormSheet extends StatefulWidget {
  final Dependencies dependencies;
  final int categoryId;
  final String categoryName;
  final int year;
  final bool supportsEstimate;
  final List<EmissionFactor> initialFactors;
  final EmissionItem? existingItem;

  const ItemFormSheet({
    super.key,
    required this.dependencies,
    required this.categoryId,
    required this.categoryName,
    required this.year,
    required this.supportsEstimate,
    this.initialFactors = const [],
    this.existingItem,
  });

  static Future<ItemMutationResult?> show(
    BuildContext context, {
    required Dependencies dependencies,
    required int categoryId,
    required String categoryName,
    required int year,
    required bool supportsEstimate,
    List<EmissionFactor> initialFactors = const [],
    EmissionItem? existingItem,
  }) {
    return showModalBottomSheet<ItemMutationResult>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: AppTheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => ItemFormSheet(
        dependencies: dependencies,
        categoryId: categoryId,
        categoryName: categoryName,
        year: year,
        supportsEstimate: supportsEstimate,
        initialFactors: initialFactors,
        existingItem: existingItem,
      ),
    );
  }

  @override
  State<ItemFormSheet> createState() => _ItemFormSheetState();
}

class _ItemFormSheetState extends State<ItemFormSheet> {
  static const List<String> _monthNames = [
    'Januari',
    'Februari',
    'Maret',
    'April',
    'Mei',
    'Juni',
    'Juli',
    'Agustus',
    'September',
    'Oktober',
    'November',
    'Desember',
  ];

  late final ItemFormViewModel _viewModel;
  late final TextEditingController _nameController;
  late final TextEditingController _quantityController;
  late final TextEditingController _dataSourceController;
  late final TextEditingController _unitCountController;
  late final TextEditingController _distanceKmController;
  late final TextEditingController _itemGroupController;
  late final TextEditingController _supplierNameController;
  late final TextEditingController _spendIdrController;
  late final TextEditingController _loadTonController;

  late String _calculationMethod;
  int? _selectedFactorId;
  late int _periodYear;
  late int _startMonth;
  late int _endMonth;
  late String _vehicleType;
  late String _ownership;
  late String _transportMode;
  String? _formError;

  bool get _isEdit => widget.existingItem != null;

  @override
  void initState() {
    super.initState();
    _viewModel = ItemFormViewModel(
      emissionRepository: widget.dependencies.emissionRepository,
      categoryId: widget.categoryId,
      supportsEstimate: widget.supportsEstimate,
      initialFactors: widget.initialFactors,
    );

    final item = widget.existingItem;
    final details = item?.details ?? const <String, dynamic>{};

    _nameController = TextEditingController(text: item?.name ?? '');
    _quantityController = TextEditingController(
      text: item != null ? _formatEditableNumber(item.quantity) : '',
    );
    _dataSourceController = TextEditingController(text: item?.dataSource ?? '');
    _unitCountController = TextEditingController(
      text: _stringFromDetail(details['unit_count']),
    );
    _distanceKmController = TextEditingController(
      text: _stringFromDetail(details['distance_km']),
    );
    _itemGroupController = TextEditingController(
      text: (details['item_group'] as String?) ?? '',
    );
    _supplierNameController = TextEditingController(
      text: (details['supplier_name'] as String?) ?? '',
    );
    _spendIdrController = TextEditingController(
      text: _stringFromDetail(details['spend_idr']),
    );
    _loadTonController = TextEditingController(
      text: _stringFromDetail(details['load_ton']),
    );

    if (item != null) {
      _calculationMethod =
          widget.supportsEstimate && item.calculationMethod == 'estimate'
              ? 'estimate'
              : 'actual';
      _selectedFactorId = item.factorId;
      _periodYear = _extractYear(item.periodStart, fallback: widget.year);
      _startMonth = _extractMonth(item.periodStart, fallback: 1);
      _endMonth = _extractMonth(item.periodEnd, fallback: 12);
    } else {
      _calculationMethod = 'actual';
      _selectedFactorId = widget.initialFactors.isNotEmpty
          ? widget.initialFactors.first.factorId
          : null;
      _periodYear = widget.year;
      _startMonth = 1;
      _endMonth = 12;
    }

    _vehicleType =
        (details['vehicle_type'] as String?)?.trim().isNotEmpty == true
            ? details['vehicle_type'] as String
            : AppMessages.vehicleTypes.first;
    _ownership = (details['ownership'] as String?)?.trim().isNotEmpty == true
        ? details['ownership'] as String
        : 'milik_sendiri';
    _transportMode =
        (details['transport_mode'] as String?)?.trim().isNotEmpty == true
            ? details['transport_mode'] as String
            : 'truk';

    _initFactors();
  }

  Future<void> _initFactors() async {
    await _viewModel.loadFactors();
    if (!mounted) {
      return;
    }
    if (_viewModel.factors.isNotEmpty) {
      final hasSelected = _selectedFactorId != null &&
          _viewModel.factors.any((f) => f.factorId == _selectedFactorId);
      if (!hasSelected) {
        setState(() {
          _selectedFactorId = _viewModel.factors.first.factorId;
        });
      }
    }
    _triggerEstimate(immediate: _isEdit);
  }

  @override
  void dispose() {
    _viewModel.dispose();
    _nameController.dispose();
    _quantityController.dispose();
    _dataSourceController.dispose();
    _unitCountController.dispose();
    _distanceKmController.dispose();
    _itemGroupController.dispose();
    _supplierNameController.dispose();
    _spendIdrController.dispose();
    _loadTonController.dispose();
    super.dispose();
  }

  String _formatEditableNumber(double value) {
    if (value == value.roundToDouble()) {
      return value.toInt().toString();
    }
    return value.toString();
  }

  String _stringFromDetail(dynamic raw) {
    if (raw == null) {
      return '';
    }
    if (raw is num) {
      return _formatEditableNumber(raw.toDouble());
    }
    return raw.toString();
  }

  int _extractYear(String yearMonth, {required int fallback}) {
    final parts = yearMonth.split('-');
    if (parts.isEmpty) {
      return fallback;
    }
    return int.tryParse(parts[0]) ?? fallback;
  }

  int _extractMonth(String yearMonth, {required int fallback}) {
    final parts = yearMonth.split('-');
    if (parts.length < 2) {
      return fallback;
    }
    final parsed = int.tryParse(parts[1]);
    if (parsed == null || parsed < 1 || parsed > 12) {
      return fallback;
    }
    return parsed;
  }

  double? _parseNumber(String raw) {
    final cleaned = raw.trim().replaceAll(' ', '');
    if (cleaned.isEmpty) {
      return null;
    }
    if (cleaned.contains(',') && cleaned.contains('.')) {
      final normalized = cleaned.replaceAll('.', '').replaceAll(',', '.');
      return double.tryParse(normalized);
    }
    if (cleaned.contains(',')) {
      return double.tryParse(cleaned.replaceAll(',', '.'));
    }
    return double.tryParse(cleaned);
  }

  Map<String, dynamic> _buildDetails() {
    if (widget.categoryId == 1) {
      final map = <String, dynamic>{
        'vehicle_type': _vehicleType,
        'ownership': _ownership,
      };
      final unitCount = int.tryParse(_unitCountController.text.trim());
      if (unitCount != null && unitCount > 0) {
        map['unit_count'] = unitCount;
      }
      if (_calculationMethod == 'estimate') {
        final distance = _parseNumber(_distanceKmController.text);
        if (distance != null && distance > 0) {
          map['distance_km'] = distance;
        }
      }
      return map;
    }

    if (widget.categoryId == 11) {
      final map = <String, dynamic>{};
      final group = _itemGroupController.text.trim();
      final supplier = _supplierNameController.text.trim();
      if (group.isNotEmpty) {
        map['item_group'] = group;
      }
      if (supplier.isNotEmpty) {
        map['supplier_name'] = supplier;
      }
      if (_calculationMethod == 'estimate') {
        final spend = _parseNumber(_spendIdrController.text);
        if (spend != null && spend > 0) {
          map['spend_idr'] = spend;
        }
      }
      return map;
    }

    if (widget.categoryId == 12) {
      final map = <String, dynamic>{
        'transport_mode': _transportMode,
      };
      final loadTon = _parseNumber(_loadTonController.text);
      final distance = _parseNumber(_distanceKmController.text);
      if (loadTon != null && loadTon > 0) {
        map['load_ton'] = loadTon;
      }
      if (distance != null && distance > 0) {
        map['distance_km'] = distance;
      }
      return map;
    }

    return const {};
  }

  void _triggerEstimate({bool immediate = false}) {
    final quantity = _calculationMethod == 'actual'
        ? _parseNumber(_quantityController.text)
        : 0.0;
    _viewModel.scheduleEstimate(
      calculationMethod: _calculationMethod,
      factorId: _selectedFactorId,
      quantity: quantity,
      details: _buildDetails(),
      immediate: immediate,
    );
  }

  String get _periodStart =>
      '$_periodYear-${_startMonth.toString().padLeft(2, '0')}';

  String get _periodEnd =>
      '$_periodYear-${_endMonth.toString().padLeft(2, '0')}';

  bool get _isPeriodValid => _endMonth >= _startMonth;

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    setState(() => _formError = null);

    final name = _nameController.text.trim();
    if (name.isEmpty) {
      setState(() => _formError = 'Masukkan nama item atau kelompok dulu ya.');
      return;
    }

    final factorId = _selectedFactorId;
    if (factorId == null) {
      setState(
        () => _formError = 'Pilih jenis sumber atau faktor emisi terlebih dulu.',
      );
      return;
    }

    if (!_isPeriodValid) {
      setState(
        () => _formError =
            'Bulan selesai tidak boleh sebelum bulan mulai dalam tahun yang sama.',
      );
      return;
    }

    double quantity = 0;
    final details = _buildDetails();

    if (_calculationMethod == 'actual') {
      final parsedQty = _parseNumber(_quantityController.text);
      if (parsedQty == null || parsedQty <= 0) {
        setState(
          () => _formError = 'Jumlah aktivitas harus berupa angka lebih dari 0.',
        );
        return;
      }
      quantity = parsedQty;
    } else {
      if (widget.categoryId == 1) {
        final dist = (details['distance_km'] as num?)?.toDouble();
        if (dist == null || dist <= 0) {
          setState(
            () => _formError =
                'Masukkan jarak tempuh total lebih dari 0 untuk perkiraan otomatis.',
          );
          return;
        }
      } else if (widget.categoryId == 11) {
        final spend = (details['spend_idr'] as num?)?.toDouble();
        if (spend == null || spend <= 0) {
          setState(
            () => _formError =
                'Masukkan nilai pembelian lebih dari 0 untuk perkiraan otomatis.',
          );
          return;
        }
      } else if (widget.categoryId == 12) {
        final load = (details['load_ton'] as num?)?.toDouble();
        final dist = (details['distance_km'] as num?)?.toDouble();
        if (load == null || load <= 0 || dist == null || dist <= 0) {
          setState(
            () => _formError =
                'Masukkan berat muatan dan jarak tempuh lebih dari 0 untuk perkiraan otomatis.',
          );
          return;
        }
      }
    }

    final result = await _viewModel.submit(
      existingItemId: widget.existingItem?.itemId,
      name: name,
      calculationMethod: _calculationMethod,
      factorId: factorId,
      quantity: quantity,
      periodStart: _periodStart,
      periodEnd: _periodEnd,
      dataSource: _dataSourceController.text.trim(),
      details: details,
    );

    if (!mounted) {
      return;
    }

    if (result.isUnauthorized) {
      Navigator.of(context).pop();
      await widget.dependencies.sessionController.handleUnauthorized();
      return;
    }

    if (result.isFailure || result.data == null) {
      setState(() => _formError = result.message);
      return;
    }

    Navigator.of(context).pop(result.data);
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.92,
        ),
        child: ListenableBuilder(
          listenable: _viewModel,
          builder: (context, _) {
            final selectedFactor = _viewModel.findFactor(_selectedFactorId);

            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 10),
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppTheme.border,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 8, 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _isEdit ? 'Ubah Data Emisi' : 'Tambah Data Emisi',
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                color: AppTheme.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              widget.categoryName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 13,
                                color: AppTheme.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: _viewModel.isSubmitting
                            ? null
                            : () => Navigator.of(context).pop(),
                        icon: const Icon(Icons.close_rounded),
                      ),
                    ],
                  ),
                ),
                const Divider(),
                Flexible(
                  child: _viewModel.isLoadingFactors
                      ? const Padding(
                          padding: EdgeInsets.symmetric(vertical: 32),
                          child: LoadingView(
                            message: 'Memuat pilihan sumber emisi...',
                          ),
                        )
                      : SingleChildScrollView(
                          padding: const EdgeInsets.all(AppTheme.pagePadding),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              if (_isEdit) ...[
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 10,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppTheme.neutralSoft,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Row(
                                    children: [
                                      const Icon(
                                        Icons.lock_outline_rounded,
                                        size: 16,
                                        color: AppTheme.textSecondary,
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          'Kategori terkunci: ${widget.categoryName}',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                            color: AppTheme.textSecondary,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 14),
                              ],
                              if (_formError != null) ...[
                                Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: AppTheme.dangerSoft,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(color: AppTheme.danger),
                                  ),
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Icon(
                                        Icons.error_outline_rounded,
                                        color: AppTheme.danger,
                                        size: 18,
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          _formError!,
                                          style: const TextStyle(
                                            fontSize: 13,
                                            color: AppTheme.textPrimary,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 14),
                              ],
                              TextFormField(
                                controller: _nameController,
                                textInputAction: TextInputAction.next,
                                decoration: const InputDecoration(
                                  labelText: 'Nama Item / Kelompok *',
                                  hintText: 'Contoh: Armada Operasional Pabrik',
                                ),
                              ),
                              const SizedBox(height: 14),
                              if (_viewModel.factors.isEmpty)
                                Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: AppTheme.warningSoft,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    _viewModel.factorsError ??
                                        'Pilihan faktor emisi belum tersedia.',
                                    style: const TextStyle(
                                      fontSize: 13,
                                      color: AppTheme.textPrimary,
                                    ),
                                  ),
                                )
                              else ...[
                                InputDecorator(
                                  decoration: const InputDecoration(
                                    labelText:
                                        'Jenis Sumber / Faktor Emisi *',
                                    contentPadding: EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 4,
                                    ),
                                  ),
                                  child: DropdownButtonHideUnderline(
                                    child: DropdownButton<int>(
                                      value: _viewModel.factors.any(
                                        (f) => f.factorId == _selectedFactorId,
                                      )
                                          ? _selectedFactorId
                                          : null,
                                      isExpanded: true,
                                      items: _viewModel.factors
                                          .map(
                                            (factor) => DropdownMenuItem<int>(
                                              value: factor.factorId,
                                              child: Text(
                                                '${factor.name} (${factor.unit})',
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                          )
                                          .toList(),
                                      onChanged: (value) {
                                        if (value != null &&
                                            value != _selectedFactorId) {
                                          setState(
                                            () => _selectedFactorId = value,
                                          );
                                          _triggerEstimate();
                                        }
                                      },
                                    ),
                                  ),
                                ),
                                if (selectedFactor != null) ...[
                                  const SizedBox(height: 6),
                                  Text(
                                    'Faktor emisi: ${NumberFormatter.factor(selectedFactor.factor, selectedFactor.unit)} · Sumber: ${selectedFactor.source}',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: AppTheme.textSecondary,
                                      height: 1.35,
                                    ),
                                  ),
                                ],
                              ],
                              const SizedBox(height: 16),
                              const Text(
                                'Metode Perhitungan',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: AppTheme.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 8),
                              _MethodOptionTile(
                                title: AppMessages.calculationMethodLabel(
                                  'actual',
                                ),
                                subtitle:
                                    'Masukkan jumlah pemakaian langsung sesuai catatan atau tagihan.',
                                isSelected: _calculationMethod == 'actual',
                                onTap: () {
                                  if (_calculationMethod != 'actual') {
                                    setState(
                                      () => _calculationMethod = 'actual',
                                    );
                                    _triggerEstimate();
                                  }
                                },
                              ),
                              if (widget.supportsEstimate) ...[
                                const SizedBox(height: 8),
                                _MethodOptionTile(
                                  title: AppMessages.calculationMethodLabel(
                                    'estimate',
                                  ),
                                  subtitle:
                                      'Hitung perkiraan otomatis dari rincian jarak, belanja, atau muatan.',
                                  isSelected: _calculationMethod == 'estimate',
                                  onTap: () {
                                    if (_calculationMethod != 'estimate') {
                                      setState(
                                        () => _calculationMethod = 'estimate',
                                      );
                                      _triggerEstimate();
                                    }
                                  },
                                ),
                              ],
                              if (_calculationMethod == 'actual') ...[
                                const SizedBox(height: 14),
                                TextFormField(
                                  controller: _quantityController,
                                  keyboardType:
                                      const TextInputType.numberWithOptions(
                                    decimal: true,
                                  ),
                                  onChanged: (_) => _triggerEstimate(),
                                  decoration: InputDecoration(
                                    labelText: 'Jumlah Aktivitas *',
                                    hintText: 'Contoh: 1200',
                                    suffixText: selectedFactor?.unit ?? '',
                                  ),
                                ),
                              ],
                              if (widget.categoryId == 1 ||
                                  widget.categoryId == 11 ||
                                  widget.categoryId == 12) ...[
                                const SizedBox(height: 16),
                                CategoryDetailsFields(
                                  categoryId: widget.categoryId,
                                  isEstimate: _calculationMethod == 'estimate',
                                  vehicleType: _vehicleType,
                                  onVehicleTypeChanged: (val) {
                                    setState(() => _vehicleType = val);
                                    _triggerEstimate();
                                  },
                                  unitCountController: _unitCountController,
                                  ownership: _ownership,
                                  onOwnershipChanged: (val) {
                                    setState(() => _ownership = val);
                                  },
                                  distanceKmController: _distanceKmController,
                                  itemGroupController: _itemGroupController,
                                  supplierNameController:
                                      _supplierNameController,
                                  spendIdrController: _spendIdrController,
                                  transportMode: _transportMode,
                                  onTransportModeChanged: (val) {
                                    setState(() => _transportMode = val);
                                    _triggerEstimate();
                                  },
                                  loadTonController: _loadTonController,
                                  onEstimateInputChanged: _triggerEstimate,
                                ),
                              ],
                              const SizedBox(height: 16),
                              EstimatePreviewCard(
                                isEstimating: _viewModel.isEstimating,
                                result: _viewModel.estimateResult,
                                hint: _viewModel.estimateHint,
                                error: _viewModel.estimateError,
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'Periode Data (Tahun $_periodYear)',
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: AppTheme.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  Expanded(
                                    child: _MonthPickerField(
                                      label: 'Bulan Mulai',
                                      selectedMonth: _startMonth,
                                      monthNames: _monthNames,
                                      onChanged: (value) {
                                        if (value != null) {
                                          setState(() => _startMonth = value);
                                        }
                                      },
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: _MonthPickerField(
                                      label: 'Bulan Selesai',
                                      selectedMonth: _endMonth,
                                      monthNames: _monthNames,
                                      onChanged: (value) {
                                        if (value != null) {
                                          setState(() => _endMonth = value);
                                        }
                                      },
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              if (!_isPeriodValid)
                                const Text(
                                  'Bulan selesai tidak boleh sebelum bulan mulai di tahun yang sama.',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: AppTheme.danger,
                                    fontWeight: FontWeight.w600,
                                  ),
                                )
                              else
                                Text(
                                  'Periode terpilih: ${NumberFormatter.periodRange(_periodStart, _periodEnd)}',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppTheme.textSecondary,
                                  ),
                                ),
                              const SizedBox(height: 14),
                              TextFormField(
                                controller: _dataSourceController,
                                decoration: const InputDecoration(
                                  labelText: 'Sumber Bukti Data (Opsional)',
                                  hintText:
                                      'Contoh: Tagihan PLN, faktur pembelian, surat jalan',
                                ),
                              ),
                              const SizedBox(height: 20),
                              PrimaryButton(
                                label: _isEdit
                                    ? 'Simpan Perubahan'
                                    : '+ Tambah ke Daftar',
                                isLoading: _viewModel.isSubmitting,
                                onPressed: _viewModel.factors.isEmpty
                                    ? null
                                    : _submit,
                              ),
                              const SizedBox(height: 8),
                            ],
                          ),
                        ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _MethodOptionTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool isSelected;
  final VoidCallback onTap;

  const _MethodOptionTile({
    required this.title,
    required this.subtitle,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.primarySoft : AppTheme.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? AppTheme.primary : AppTheme.border,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              isSelected
                  ? Icons.radio_button_checked_rounded
                  : Icons.radio_button_off_rounded,
              size: 20,
              color: isSelected ? AppTheme.primary : AppTheme.textSecondary,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color:
                          isSelected ? AppTheme.primary : AppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppTheme.textSecondary,
                      height: 1.3,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MonthPickerField extends StatelessWidget {
  final String label;
  final int selectedMonth;
  final List<String> monthNames;
  final ValueChanged<int?> onChanged;

  const _MonthPickerField({
    required this.label,
    required this.selectedMonth,
    required this.monthNames,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return InputDecorator(
      decoration: InputDecoration(
        labelText: label,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 4,
        ),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<int>(
          value: selectedMonth,
          isExpanded: true,
          items: List<DropdownMenuItem<int>>.generate(
            12,
            (index) => DropdownMenuItem<int>(
              value: index + 1,
              child: Text(
                monthNames[index],
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
          onChanged: onChanged,
        ),
      ),
    );
  }
}