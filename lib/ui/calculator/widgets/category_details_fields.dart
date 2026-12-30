import 'package:c_metric/app/app_theme.dart';
import 'package:c_metric/domain/rules/messages.dart';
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
        const _SectionLabel(title: 'Rincian Kendaraan Operasional'),
        const SizedBox(height: 10),
        _LabeledDropdown<String>(
          label: 'Jenis Kendaraan',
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
              child: TextFormField(
                controller: unitCountController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Jumlah Unit',
                  hintText: 'Contoh: 12',
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _LabeledDropdown<String>(
                label: 'Kepemilikan',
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
            ),
          ],
        ),
        if (isEstimate) ...[
          const SizedBox(height: 12),
          TextFormField(
            controller: distanceKmController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            onChanged: (_) => onEstimateInputChanged(),
            decoration: const InputDecoration(
              labelText: 'Jarak Tempuh Total (km) *',
              hintText: 'Contoh: 25000',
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
        const _SectionLabel(title: 'Rincian Barang & Jasa'),
        const SizedBox(height: 10),
        TextFormField(
          controller: itemGroupController,
          decoration: const InputDecoration(
            labelText: 'Kelompok Barang / Jasa',
            hintText: 'Contoh: Bahan baku, kemasan',
          ),
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: supplierNameController,
          decoration: const InputDecoration(
            labelText: 'Nama Pemasok (Opsional)',
            hintText: 'Contoh: PT Sumber Material',
          ),
        ),
        if (isEstimate) ...[
          const SizedBox(height: 12),
          TextFormField(
            controller: spendIdrController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            onChanged: (_) => onEstimateInputChanged(),
            decoration: const InputDecoration(
              labelText: 'Nilai Pembelian (Rp) *',
              hintText: 'Contoh: 500000000',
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
        const _SectionLabel(title: 'Rincian Transportasi & Distribusi'),
        const SizedBox(height: 10),
        _LabeledDropdown<String>(
          label: 'Moda Transportasi',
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
              child: TextFormField(
                controller: loadTonController,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                onChanged: (_) => onEstimateInputChanged(),
                decoration: InputDecoration(
                  labelText: isEstimate ? 'Berat Muatan *' : 'Berat Muatan',
                  hintText: 'Contoh: 500',
                  suffixText: 'ton',
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: TextFormField(
                controller: distanceKmController,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                onChanged: (_) => onEstimateInputChanged(),
                decoration: InputDecoration(
                  labelText: isEstimate ? 'Jarak Tempuh *' : 'Jarak Tempuh',
                  hintText: 'Contoh: 3000',
                  suffixText: 'km',
                ),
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
              color: AppTheme.textSecondary,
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

class _SectionLabel extends StatelessWidget {
  final String title;

  const _SectionLabel({required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w700,
        color: AppTheme.textPrimary,
      ),
    );
  }
}

class _LabeledDropdown<T> extends StatelessWidget {
  final String label;
  final T value;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?> onChanged;

  const _LabeledDropdown({
    required this.label,
    required this.value,
    required this.items,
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
