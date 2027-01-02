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

  InputDecoration _fieldDecoration({
    String? hintText,
    String? helperText,
  }) {
    return InputDecoration(
      hintText: hintText,
      helperText: helperText,
      helperMaxLines: 2,
      hintStyle: const TextStyle(color: Color(0xFF6B7280), fontSize: 14),
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Color(0xFFC2C6D4)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Color(0xFFC2C6D4)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Color(0xFF004795), width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Color(0xFFDC2626)),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Color(0xFFDC2626), width: 1.5),
      ),
    );
  }

  Widget _fieldLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: Color(0xFF191C20),
        ),
      ),
    );
  }

  Widget _buildDocOption(String value, String subtitle) {
    final isSelected = selectedEnvironmentalDoc == value;
    final borderColor =
        isSelected ? const Color(0xFF004795) : const Color(0xFFC2C6D4);
    final background = isSelected ? Colors.white : const Color(0xFFF8F9FF);
    final textColor =
        isSelected ? const Color(0xFF004795) : const Color(0xFF191C20);

    return Expanded(
      child: Material(
        color: background,
        borderRadius: BorderRadius.circular(8),
        child: InkWell(
          onTap: enabled ? () => onEnvironmentalDocChanged(value) : null,
          borderRadius: BorderRadius.circular(8),
          child: Container(
            constraints: const BoxConstraints(minHeight: 52),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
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
                          ? const Color(0xFF004795)
                          : const Color(0xFF44474F),
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        value,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13,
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
                    color: Color(0xFF44474F),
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
              color: const Color(0xFFFEE2E2),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: const Color(0xFFDC2626).withValues(alpha: 0.3),
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.error_outline_rounded,
                  color: Color(0xFFDC2626),
                  size: 18,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    errorMessage!,
                    style: const TextStyle(
                      fontSize: 13,
                      color: Color(0xFFDC2626),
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
        _fieldLabel('Nama perusahaan'),
        TextFormField(
          controller: companyNameController,
          enabled: enabled,
          textCapitalization: TextCapitalization.words,
          textInputAction: TextInputAction.next,
          validator: viewModel.validateCompanyName,
          onChanged: (_) => onFieldChanged(),
          decoration: _fieldDecoration(hintText: 'Contoh: PT Nusantara'),
        ),
        const SizedBox(height: 14),
        _fieldLabel('Sektor industri'),
        DropdownButtonFormField<String>(
          initialValue: effectiveSector,
          isExpanded: true,
          validator: viewModel.validateIndustrySector,
          decoration: _fieldDecoration(hintText: 'Pilih sektor industri'),
          items: sectorOptions
              .map(
                (sector) => DropdownMenuItem<String>(
                  value: sector,
                  child: Text(sector, overflow: TextOverflow.ellipsis),
                ),
              )
              .toList(),
          onChanged: enabled ? onSectorChanged : null,
        ),
        const SizedBox(height: 14),
        _fieldLabel('NIB (Nomor Induk Berusaha)'),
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
          decoration: _fieldDecoration(
            hintText: '13 digit angka',
            helperText: 'Tepat 13 digit angka',
          ),
        ),
        const SizedBox(height: 14),
        _fieldLabel('Provinsi'),
        DropdownButtonFormField<String>(
          initialValue: effectiveProvince,
          isExpanded: true,
          validator: viewModel.validateProvince,
          decoration: _fieldDecoration(
            hintText: 'Pilih provinsi',
            helperText: 'Dipakai untuk menentukan faktor emisi listrik daerah.',
          ),
          items: provinceOptions
              .map(
                (province) => DropdownMenuItem<String>(
                  value: province,
                  child: Text(province, overflow: TextOverflow.ellipsis),
                ),
              )
              .toList(),
          onChanged: enabled ? onProvinceChanged : null,
        ),
        const SizedBox(height: 14),
        _fieldLabel('Kawasan industri (opsional)'),
        TextFormField(
          controller: industrialAreaController,
          enabled: enabled,
          textCapitalization: TextCapitalization.words,
          textInputAction: TextInputAction.next,
          validator: viewModel.validateIndustrialArea,
          onChanged: (_) => onFieldChanged(),
          decoration: _fieldDecoration(
            hintText: 'Kawasan Industri Jababeka, Cikarang',
          ),
        ),
        const SizedBox(height: 14),
        _fieldLabel('Kode pos'),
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
          decoration: _fieldDecoration(
            hintText: '17530',
            helperText: 'Tepat 5 digit angka',
          ),
        ),
        const SizedBox(height: 14),
        _fieldLabel('Alamat perusahaan'),
        TextFormField(
          controller: addressController,
          enabled: enabled,
          maxLines: 2,
          textCapitalization: TextCapitalization.sentences,
          textInputAction: TextInputAction.done,
          validator: viewModel.validateCompanyAddress,
          onChanged: (_) => onFieldChanged(),
          decoration: _fieldDecoration(
            hintText: 'Jl. Jababeka Raya Blok F No. 18, Cikarang Utara',
          ),
        ),
        const SizedBox(height: 16),
        _fieldLabel('Dokumen lingkungan (AMDAL / UKL-UPL)'),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFFEFF4FF),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: const Color(0xFFC2C6D4)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: const Color(0xFFC2C6D4)),
                    ),
                    child: const Icon(
                      Icons.description_outlined,
                      color: Color(0xFF191C20),
                      size: 18,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Jenis Dokumen Lingkungan',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF191C20),
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'Pilih izin lingkungan yang dimiliki perusahaan',
                          style: TextStyle(
                            fontSize: 12,
                            color: Color(0xFF44474F),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  _buildDocOption('AMDAL', 'Dampak besar'),
                  const SizedBox(width: 10),
                  _buildDocOption('UKL-UPL', 'Upaya pengelolaan'),
                ],
              ),
            ],
          ),
        ),
        if (environmentalDocError != null) ...[
          const SizedBox(height: 6),
          Text(
            environmentalDocError!,
            style: const TextStyle(
              fontSize: 12,
              color: Color(0xFFDC2626),
            ),
          ),
        ],
      ],
    );
  }
}
