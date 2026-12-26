import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

// قسم له عنوان، تضغط عليه ينطوي أو ينفتح
class CollapsibleSection extends StatefulWidget {
  // اسم ثابت نحفظ به الحالة (مو العنوان، لأنه يتغير مع اللغة والعدد)
  final String storageKey;
  final String title;
  final Widget child;
  final Widget? action; // زر اختياري جنب العنوان

  const CollapsibleSection({
    super.key,
    required this.storageKey,
    required this.title,
    required this.child,
    this.action,
  });

  static SharedPreferences? _prefs;

  // تنادى مرة وحدة في main() عشان القسم يطلع مسفوط من أول لحظة
  static Future<void> load() async {
    _prefs = await SharedPreferences.getInstance();
  }

  @override
  State<CollapsibleSection> createState() => _CollapsibleSectionState();
}

class _CollapsibleSectionState extends State<CollapsibleSection> {
  String get _key => 'collapsed|${widget.storageKey}';

  // نقرأ الحالة المحفوظة، وأول مرة يكون مفتوح
  late bool _open = !(CollapsibleSection._prefs?.getBool(_key) ?? false);

  void _toggle() {
    setState(() => _open = !_open);
    CollapsibleSection._prefs?.setBool(_key, !_open);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InkWell(
          onTap: _toggle,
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
