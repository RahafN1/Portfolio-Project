import 'package:flutter/material.dart';

// قسم له عنوان، تضغط عليه ينطوي أو ينفتح
class CollapsibleSection extends StatefulWidget {
  final String title;
  final Widget child;
  final Widget? action; // زر اختياري جنب العنوان

  const CollapsibleSection({
    super.key,
    required this.title,
    required this.child,
    this.action,
  });

  @override
  State<CollapsibleSection> createState() => _CollapsibleSectionState();
}

class _CollapsibleSectionState extends State<CollapsibleSection> {
  bool _open = true;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InkWell(
          onTap: () => setState(() => _open = !_open),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    widget.title,
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
                if (widget.action != null) widget.action!,
                Icon(_open ? Icons.expand_less : Icons.expand_more),
              ],
            ),
          ),
        ),
        AnimatedSize(
          duration: const Duration(milliseconds: 200),
          alignment: Alignment.topCenter,
          child: SizedBox(
            width: double.infinity,
            child: _open ? widget.child : null,
          ),
        ),
      ],
    );
  }
}
