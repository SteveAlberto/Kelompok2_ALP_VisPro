import 'package:c_metric/app/app_theme.dart';
import 'package:c_metric/domain/rules/messages.dart';
import 'package:c_metric/ui/profile/profile_view_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class ProfileFormSections extends StatelessWidget {
  final TextEditingController companyNameController;
  final TextEditingController nibController;
  final TextEditingController addressController;
  final TextEditingController postalCodeController;
  final TextEditingController industrialAreaController;
  final String? selectedSector;
  final String? selectedEnvironmentalDoc;
  final String? selectedProvince;
  final ValueChanged<String?> onSectorChanged;
  final ValueChanged<String> onEnvironmentalDocChanged;
  final ValueChanged<String?> onProvinceChanged;
  final VoidCallback onFieldChanged;
  final ProfileViewModel viewModel;
  final bool enabled;
  final String? errorMessage;
  final String? environmentalDocError;

  const ProfileFormSections({
    super.key,
    required this.companyNameController,
    required this.nibController,
    required this.addressController,
    required this.postalCodeController,
    required this.industrialAreaController,
    required this.selectedSector,
    required this.selectedEnvironmentalDoc,
    required this.selectedProvince,
    required this.onSectorChanged,
    required this.onEnvironmentalDocChanged,
    required this.onProvinceChanged,
    required this.onFieldChanged,
    required this.viewModel,
    required this.enabled,
    this.errorMessage,
    this.environmentalDocError,
  });

  List<String> _optionsWithCurrent(List<String> base, String? current) {
    final trimmed = (current ?? '').trim();
    if (trimmed.isEmpty || base.contains(trimmed)) {
      return base;
    }
    return [trimmed, ...base];
  }

  Widget _buildDocOption(String value, String subtitle) {
    final isSelected = selectedEnvironmentalDoc == value;
    final borderColor = isSelected ? AppTheme.primary : AppTheme.border;
    final background = isSelected ? AppTheme.primarySoft : AppTheme.surface;
    final textColor = isSelected ? AppTheme.primary : AppTheme.textPrimary;

    return Expanded(
      child: Material(
        color: background,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: enabled ? () => onEnvironmentalDocChanged(value) : null,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            constraints: const BoxConstraints(minHeight: 56),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: borderColor,
                width: isSelected ? 1.5 : 1,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      isSelected
                          ? Icons.radio_button_checked_rounded
                          : Icons.radio_button_unchecked_rounded,
                      size: 16,
                      color: isSelected
                          ? AppTheme.primary
                          : AppTheme.textSecondary,
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        value,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: textColor,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppTheme.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final sectorOptions =
        _optionsWithCurrent(AppMessages.industrySectors, selectedSector);
    final provinceOptions =
        _optionsWithCurrent(AppMessages.provinces, selectedProvince);
    final effectiveSector =
        (selectedSector ?? '').trim().isEmpty ? null : selectedSector!.trim();
    final effectiveProvince = (selectedProvince ?? '').trim().isEmpty
        ? null
        : selectedProvince!.trim();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (errorMessage != null) ...[
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: AppTheme.dangerSoft,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: AppTheme.danger.withValues(alpha: 0.3),
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.error_outline_rounded,
                  color: AppTheme.danger,
                  size: 18,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    errorMessage!,
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppTheme.danger,
                      fontWeight: FontWeight.w600,
                      height: 1.35,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
        ],
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Identitas & Alamat Perusahaan',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: companyNameController,
                  enabled: enabled,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                  validator: viewModel.validateCompanyName,
                  onChanged: (_) => onFieldChanged(),
                  decoration: const InputDecoration(
                    labelText: 'Nama Perusahaan',
                    hintText: 'Contoh: PT Maju Lestari',
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: effectiveSector,
                  isExpanded: true,
                  validator: viewModel.validateIndustrySector,
                  decoration: const InputDecoration(
                    labelText: 'Sektor Industri',
                  ),
                  items: sectorOptions
                      .map(
                        (sector) => DropdownMenuItem<String>(
                          value: sector,
                          child: Text(
                            sector,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: enabled ? onSectorChanged : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: nibController,
                  enabled: enabled,
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.next,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(13),
                  ],
                  validator: viewModel.validateNib,
                  onChanged: (_) => onFieldChanged(),
                  decoration: const InputDecoration(
                    labelText: 'Nomor Induk Berusaha (NIB)',
                    helperText: 'Tepat 13 digit angka',
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: addressController,
                  enabled: enabled,
                  maxLines: 2,
                  textCapitalization: TextCapitalization.sentences,
                  textInputAction: TextInputAction.next,
                  validator: viewModel.validateCompanyAddress,
                  onChanged: (_) => onFieldChanged(),
                  decoration: const InputDecoration(
                    labelText: 'Alamat Lengkap Perusahaan',
                    hintText: 'Jalan, kelurahan/kecamatan, kota/kabupaten',
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: postalCodeController,
                  enabled: enabled,
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.next,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(5),
                  ],
                  validator: viewModel.validatePostalCode,
                  onChanged: (_) => onFieldChanged(),
                  decoration: const InputDecoration(
                    labelText: 'Kode Pos',
                    helperText: 'Tepat 5 digit angka',
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Lokasi & Dokumen Lingkungan',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Dokumen Lingkungan',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    _buildDocOption('AMDAL', 'Dampak besar'),
                    const SizedBox(width: 10),
                    _buildDocOption('UKL-UPL', 'Upaya pengelolaan'),
                  ],
                ),
                if (environmentalDocError != null) ...[
                  const SizedBox(height: 6),
                  Text(
                    environmentalDocError!,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppTheme.danger,
                    ),
                  ),
                ],
                const SizedBox(height: 14),
                DropdownButtonFormField<String>(
                  initialValue: effectiveProvince,
                  isExpanded: true,
                  validator: viewModel.validateProvince,
                  decoration: const InputDecoration(
                    labelText: 'Provinsi',
                    helperText:
                        'Dipakai untuk menentukan faktor emisi listrik daerah.',
                    helperMaxLines: 2,
                  ),
                  items: provinceOptions
                      .map(
                        (province) => DropdownMenuItem<String>(
                          value: province,
                          child: Text(
                            province,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: enabled ? onProvinceChanged : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: industrialAreaController,
                  enabled: enabled,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.done,
                  validator: viewModel.validateIndustrialArea,
                  onChanged: (_) => onFieldChanged(),
                  decoration: const InputDecoration(
                    labelText: 'Kawasan Industri',
                    hintText: 'Contoh: Kawasan Industri Cikarang',
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
