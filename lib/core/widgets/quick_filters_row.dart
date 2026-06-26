import 'package:flutter/material.dart';
import 'package:my_madec/core/l10n/l10n_extensions.dart';
import 'filter_bottom_sheet.dart';

class QuickFiltersRow extends StatelessWidget {
  const QuickFiltersRow({
    super.key,
    this.brands = const [],
    this.types = const [],
    this.selectedType,
    this.selectedBrand,
    this.onTypeChanged,
    this.onBrandChanged,
  });

  final List<String> brands;
  final List<String> types;
  final String? selectedType;
  final String? selectedBrand;
  final ValueChanged<String?>? onTypeChanged;
  final ValueChanged<String?>? onBrandChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _FilterPill(
              title: context.s.get('common_type'),
              dropdownItems: types,
              selectedValue: selectedType,
              onSelected: onTypeChanged,
            ),
            const SizedBox(width: 16),
            _FilterPill(
              title: context.s.get('common_brand'),
              dropdownItems: brands,
              selectedValue: selectedBrand,
              onSelected: onBrandChanged,
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterPill extends StatelessWidget {
  const _FilterPill({
    required this.title,
    this.dropdownItems,
    this.selectedValue,
    this.onSelected,
  });

  final String title;
  final List<String>? dropdownItems;
  final String? selectedValue;
  final ValueChanged<String?>? onSelected;

  @override
  Widget build(BuildContext context) {
    final hasDropdown = dropdownItems != null && dropdownItems!.isNotEmpty;
    final isSelected = selectedValue != null;
    final displayText = selectedValue ?? title;

    final pill = Container(
      height: 32,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: isSelected ? const Color(0xFF00578F) : const Color(0xFFE2EAEE),
        borderRadius: BorderRadius.circular(37),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            displayText,
            style: TextStyle(
              color: isSelected ? Colors.white : const Color(0xFF00578F),
              fontSize: 12,
              fontFamily: 'Inter',
              fontWeight: FontWeight.w500,
              height: 1.33,
              letterSpacing: 0.12,
            ),
          ),
          if (hasDropdown) ...[
            const SizedBox(width: 8),
            if (isSelected)
              Container(
                width: 16,
                height: 16,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(30),
                ),
                child: const Icon(
                  Icons.close,
                  size: 12,
                  color: Color(0xFF00578F),
                ),
              )
            else
              const Icon(
                Icons.keyboard_arrow_down,
                size: 14,
                color: Color(0xFF00578F),
              ),
          ],
        ],
      ),
    );

    if (!hasDropdown) return pill;

    return GestureDetector(
      onTap: () {
        if (isSelected) {
          onSelected?.call(null);
          return;
        }
        showModalBottomSheet<String?>(
          context: context,
          isScrollControlled: true,
          backgroundColor: Colors.transparent,
          builder: (context) => FilterBottomSheet(
            title: title,
            items: dropdownItems!,
            initialValue: selectedValue,
          ),
        ).then((value) {
          if (value != null) {
            onSelected?.call(value);
          }
        });
      },
      child: pill,
    );
  }
}
