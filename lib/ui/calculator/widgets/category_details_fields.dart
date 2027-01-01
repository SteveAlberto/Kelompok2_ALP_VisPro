import 'package:c_metric/domain/rules/messages.dart';
import 'package:c_metric/ui/calculator/widgets/calculator_style.dart';
import 'package:flutter/material.dart';

class CategoryDetailsFields extends StatelessWidget {
  final int categoryId;
  final bool isEstimate;
  final String vehicleType;
  final ValueChanged<String> onVehicleTypeChanged;
  final TextEditingController unitCountController;
  final String ownership;
  final ValueChanged<String> onOwnershipChanged;
  final TextEditingController distanceKmController;
  final TextEditingController itemGroupController;
  final TextEditingController supplierNameController;
  final TextEditingController spendIdrController;
  final String transportMode;
  final ValueChanged<String> onTransportModeChanged;
  final TextEditingController loadTonController;
  final VoidCallback onEstimateInputChanged;

  static const Map<String, String> ownershipLabels = {
    'milik_sendiri': 'Milik Sendiri',
    'sewa': 'Sewa / Leasing',
    'kontrak_operasional': 'Kontrak Operasional',
  };

  static const Map<String, String> transportModeLabels = {
    'truk': 'Truk',
    'kapal': 'Kapal Kargo',
    'kereta': 'Kereta Barang',
    'pesawat': 'Pesawat Kargo',
    'mobil_box': 'Mobil Box',
  };

  const CategoryDetailsFields({
    super.key,
    required this.categoryId,
    required this.isEstimate,
    required this.vehicleType,
    required this.onVehicleTypeChanged,
    required this.unitCountController,
    required this.ownership,
    required this.onOwnershipChanged,
    required this.distanceKmController,
    required this.itemGroupController,
    required this.supplierNameController,
    required this.spendIdrController,
    required this.transportMode,
    required this.onTransportModeChanged,
    required this.loadTonController,
    required this.onEstimateInputChanged,
  });

  @override
  Widget build(BuildContext context) {
    if (categoryId == 1) {
      return _buildVehicleFields();
    }
    if (categoryId == 11) {
      return _buildPurchasedGoodsFields();
    }
    if (categoryId == 12) {
      return _buildTransportFields();
    }
    return const SizedBox.shrink();
  }

  InputDecoration _fieldDecoration({
    required String hint,
    String? prefixText,
    String? suffixText,
  }) {
    return InputDecoration(
      hintText: hint,
      prefixText: prefixText,
      suffixText: suffixText,
      filled: true,
      fillColor: CalculatorPalette.surface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: CalculatorPalette.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: CalculatorPalette.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(
          color: CalculatorPalette.brandBlue,
          width: 1.5,
        ),
      ),
    );
  }

  Widget _buildVehicleFields() {
    final vehicleItems = List<String>.from(AppMessages.vehicleTypes);
    if (!vehicleItems.contains(vehicleType) && vehicleType.isNotEmpty) {
      vehicleItems.add(vehicleType);
    }

    final ownershipEntries = Map<String, String>.from(ownershipLabels);
    if (!ownershipEntries.containsKey(ownership) && ownership.isNotEmpty) {
      ownershipEntries[ownership] = _humanizeValue(ownership);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _FieldLabel('Jenis kendaraan'),
        const SizedBox(height: 6),
        _FigmaDropdown<String>(
          value: vehicleType,
          items: vehicleItems
              .map(
                (code) => DropdownMenuItem<String>(
                  value: code,
                  child: Text(
                    AppMessages.vehicleTypeLabel(code),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              )
              .toList(),
          onChanged: (value) {
            if (value != null) {
              onVehicleTypeChanged(value);
            }
          },
        ),
        const SizedBox(height: 12),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _FieldLabel('Jumlah unit'),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: unitCountController,
                    keyboardType: TextInputType.number,
                    decoration: _fieldDecoration(hint: 'Contoh: 2'),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _FieldLabel('Kepemilikan'),
                  const SizedBox(height: 6),
                  _FigmaDropdown<String>(
                    value: ownership,
                    items: ownershipEntries.entries
                        .map(
                          (entry) => DropdownMenuItem<String>(
                            value: entry.key,
                            child: Text(
                              entry.value,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      if (value != null) {
                        onOwnershipChanged(value);
                      }
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
        if (isEstimate) ...[
          const SizedBox(height: 12),
          const _FieldLabel('Jarak tempuh total *'),
          const SizedBox(height: 6),
          TextFormField(
            controller: distanceKmController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            onChanged: (_) => onEstimateInputChanged(),
            decoration: _fieldDecoration(
              hint: 'Contoh: 25000',
              suffixText: 'km',
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildPurchasedGoodsFields() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _FieldLabel('Kelompok barang / jasa'),
        const SizedBox(height: 6),
        TextFormField(
          controller: itemGroupController,
          decoration: _fieldDecoration(hint: 'Contoh: Bahan baku, kemasan'),
        ),
        const SizedBox(height: 12),
        const _FieldLabel('Nama pemasok (opsional)'),
        const SizedBox(height: 6),
        TextFormField(
          controller: supplierNameController,
          decoration: _fieldDecoration(hint: 'Contoh: PT Sumber Material'),
        ),
        if (isEstimate) ...[
          const SizedBox(height: 12),
          const _FieldLabel('Nilai pembelian *'),
          const SizedBox(height: 6),
          TextFormField(
            controller: spendIdrController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            onChanged: (_) => onEstimateInputChanged(),
            decoration: _fieldDecoration(
              hint: 'Contoh: 500000000',
              prefixText: 'Rp ',
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildTransportFields() {
    final modeEntries = Map<String, String>.from(transportModeLabels);
    if (!modeEntries.containsKey(transportMode) && transportMode.isNotEmpty) {
      modeEntries[transportMode] = _humanizeValue(transportMode);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _FieldLabel('Moda transportasi'),
        const SizedBox(height: 6),
        _FigmaDropdown<String>(
          value: transportMode,
          items: modeEntries.entries
              .map(
                (entry) => DropdownMenuItem<String>(
                  value: entry.key,
                  child: Text(
                    entry.value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              )
              .toList(),
          onChanged: (value) {
            if (value != null) {
              onTransportModeChanged(value);
            }
          },
        ),
        const SizedBox(height: 12),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _FieldLabel(isEstimate ? 'Berat muatan *' : 'Berat muatan'),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: loadTonController,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    onChanged: (_) => onEstimateInputChanged(),
                    decoration: _fieldDecoration(
                      hint: 'Contoh: 500',
                      suffixText: 'ton',
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _FieldLabel(isEstimate ? 'Jarak tempuh *' : 'Jarak tempuh'),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: distanceKmController,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    onChanged: (_) => onEstimateInputChanged(),
                    decoration: _fieldDecoration(
                      hint: 'Contoh: 3000',
                      suffixText: 'km',
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        if (isEstimate) ...[
          const SizedBox(height: 6),
          const Text(
            'Aktivitas dihitung otomatis dari berat muatan × jarak tempuh (ton-km).',
            style: TextStyle(
              fontSize: 12,
              color: CalculatorPalette.textSecondary,
            ),
          ),
        ],
      ],
    );
  }

  String _humanizeValue(String value) {
    final words = value
        .split('_')
        .where((part) => part.isNotEmpty)
        .map((part) => '${part[0].toUpperCase()}${part.substring(1)}')
        .toList();
    return words.isEmpty ? value : words.join(' ');
  }
}

class _FieldLabel extends StatelessWidget {
  final String text;

  const _FieldLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 13.5,
        fontWeight: FontWeight.w600,
        color: CalculatorPalette.textPrimary,
      ),
    );
  }
}

class _FigmaDropdown<T> extends StatelessWidget {
  final T value;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?> onChanged;

  const _FigmaDropdown({
    required this.value,
    required this.items,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return InputDecorator(
      decoration: InputDecoration(
        filled: true,
        fillColor: CalculatorPalette.surface,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: CalculatorPalette.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: CalculatorPalette.border),
        ),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          value: value,
          isExpanded: true,
          items: items,
          onChanged: onChanged,
        ),
      ),
    );
  }
}
