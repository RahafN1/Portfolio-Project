// قائمة اختيار المنطقة: بحث، وإذا المنطقة مو موجودة تنضاف
import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../l10n/l10n.dart';

Future<String?> showRegionPicker(
  BuildContext context, {
  required List<String> regions,
  required String Function(String value) label,
  String? selected,
}) => showModalBottomSheet<String>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  useSafeArea: true,
  builder: (_) =>
      _RegionSheet(regions: regions, label: label, selected: selected),
);

class _RegionSheet extends StatefulWidget {
  final List<String> regions;
  final String Function(String value) label;
  final String? selected;

  const _RegionSheet({
    required this.regions,
    required this.label,
    required this.selected,
  });

  @override
  State<_RegionSheet> createState() => _RegionSheetState();
}

class _RegionSheetState extends State<_RegionSheet> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final query = _query.trim();
    final lower = query.toLowerCase();
    bool matches(String text) => text.toLowerCase().contains(lower);
    bool same(String text) => text.toLowerCase() == lower;

    final shown = widget.regions
        .where((r) => matches(r) || matches(widget.label(r)))
        .toList();
    final isNew =
        query.isNotEmpty &&
        !widget.regions.any((r) => same(r) || same(widget.label(r)));

    return Padding(
      // نرفع القائمة فوق الكيبورد
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SizedBox(
        height: MediaQuery.of(context).size.height * 0.6,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: TextField(
                maxLength: 50,
                textInputAction: TextInputAction.done,
                onChanged: (value) => setState(() => _query = value),
                onSubmitted: (_) {
                  if (isNew) Navigator.pop(context, query);
                },
                decoration: InputDecoration(
                  hintText: context.l10n.adminRegionSearchHint,
                  prefixIcon: const Icon(Icons.search),
                  counterText: '',
                ),
              ),
            ),
            Expanded(
              child: ListView(
                children: [
                  if (isNew)
                    ListTile(
                      leading: const Icon(
                        Icons.add_circle,
                        color: AppColors.primary,
                      ),
                      title: Text(
                        context.l10n.adminRegionAddNew(query),
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      onTap: () => Navigator.pop(context, query),
                    ),
                  for (final region in shown)
                    ListTile(
                      leading: const Icon(Icons.location_on_outlined),
                      title: Text(widget.label(region)),
                      trailing: region == widget.selected
                          ? const Icon(Icons.check, color: AppColors.primary)
                          : null,
                      onTap: () => Navigator.pop(context, region),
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
