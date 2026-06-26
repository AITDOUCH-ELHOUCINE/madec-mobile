import 'package:flutter/material.dart';
import 'package:my_madec/core/l10n/l10n_extensions.dart';

class FilterBottomSheet extends StatefulWidget {
  const FilterBottomSheet({
    super.key,
    required this.title,
    required this.items,
    this.initialValue,
  });

  final String title;
  final List<String> items;
  final String? initialValue;

  @override
  State<FilterBottomSheet> createState() => _FilterBottomSheetState();
}

class _FilterBottomSheetState extends State<FilterBottomSheet> {
  String? _selectedItem;

  @override
  void initState() {
    super.initState();
    _selectedItem = widget.initialValue;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(maxHeight: 506),
      padding: const EdgeInsets.only(top: 40, left: 24, right: 24, bottom: 24),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Align(
            alignment: Alignment.topRight,
            child: GestureDetector(
              onTap: () => Navigator.pop(context),
              child: const Icon(Icons.close, color: Color(0xFF2E3036), size: 20),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            context.s.get('common_filter_sort_by', params: {'title': widget.title.toLowerCase()}),
            style: const TextStyle(
              color: Color(0xFF1F2024),
              fontSize: 20,
              fontFamily: 'Inter',
              fontWeight: FontWeight.w600,
              letterSpacing: 0.10,
            ),
          ),
          const SizedBox(height: 32),
          Expanded(
            child: ListView.separated(
              shrinkWrap: true,
              itemCount: widget.items.length,
              separatorBuilder: (context, index) => const SizedBox(height: 24),
              itemBuilder: (context, index) {
                final item = widget.items[index];
                final isSelected = _selectedItem == item;

                return GestureDetector(
                  onTap: () => setState(() => _selectedItem = item),
                  behavior: HitTestBehavior.opaque,
                  child: Row(
                    children: [
                      Container(
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(
                            color: isSelected
                                ? const Color(0xFF00578F)
                                : const Color(0xFFC4C4C4),
                            width: 2,
                          ),
                          color: isSelected
                              ? const Color(0xFF00578F)
                              : Colors.transparent,
                        ),
                        child: isSelected
                            ? const Icon(Icons.check, size: 16, color: Colors.white)
                            : null,
                      ),
                      const SizedBox(width: 16),
                      Text(
                        item,
                        style: TextStyle(
                          color: isSelected ? const Color(0xFF00578F) : Colors.black,
                          fontSize: 16,
                          fontFamily: 'Inter',
                          fontWeight:
                              isSelected ? FontWeight.w700 : FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 32),
          GestureDetector(
            onTap: () => Navigator.pop(context, _selectedItem),
            child: Container(
              width: double.infinity,
              height: 56,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              decoration: ShapeDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF00578F), Color(0xFF40BEEE)],
                  transform: GradientRotation(2.49582),
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: Center(
                child: Text(
                  context.s.get('common_show_result'),
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontFamily: 'Inter',
                    fontWeight: FontWeight.w600,
                    height: 1.50,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
