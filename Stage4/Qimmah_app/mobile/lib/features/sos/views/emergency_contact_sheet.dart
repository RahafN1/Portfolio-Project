import 'package:flutter/material.dart';

import '../../../l10n/l10n.dart';
import '../data/emergency_contact_store.dart';

// نافذة إضافة أو تعديل جهة الاتصال. ترجّع true لو تغير شي
Future<bool> showEmergencyContactSheet(
  BuildContext context, {
  EmergencyContact? contact,
}) async {
  final changed = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    builder: (_) => _ContactSheet(contact: contact),
  );
  return changed ?? false;
}

class _ContactSheet extends StatefulWidget {
  final EmergencyContact? contact;

  const _ContactSheet({this.contact});

  @override
  State<_ContactSheet> createState() => _ContactSheetState();
}

class _ContactSheetState extends State<_ContactSheet> {
  final _store = EmergencyContactStore();
  late final _name = TextEditingController(text: widget.contact?.name);
  late final _phone = TextEditingController(text: widget.contact?.phone);
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  // نحول الأرقام العربية ونشيل المسافات والشرطات
  String _cleanPhone(String input) {
    const arabic = '٠١٢٣٤٥٦٧٨٩';
    var result = input.replaceAll(RegExp(r'[\s\-()]'), '');
    for (var i = 0; i < arabic.length; i++) {
      result = result.replaceAll(arabic[i], '$i');
    }
    return result;
  }

  Future<void> _save() async {
    final phone = _cleanPhone(_phone.text);
    if (!RegExp(r'^\+?[0-9]{7,15}$').hasMatch(phone)) {
      setState(() => _error = context.l10n.sosPhoneRequired);
      return;
    }
    await _store.save(EmergencyContact(name: _name.text, phone: phone));
    if (mounted) Navigator.pop(context, true);
  }

  Future<void> _delete() async {
    await _store.clear();
    if (mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        20,
        20,
        20,
        20 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            widget.contact == null ? l10n.sosAddContact : l10n.sosEditContact,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _name,
            decoration: InputDecoration(labelText: l10n.sosContactName),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _phone,
            keyboardType: TextInputType.phone,
            decoration: InputDecoration(
              labelText: l10n.sosContactPhone,
              errorText: _error,
            ),
          ),
          const SizedBox(height: 16),
          FilledButton(onPressed: _save, child: Text(l10n.sosSave)),
          if (widget.contact != null)
            TextButton(onPressed: _delete, child: Text(l10n.sosDelete)),
        ],
      ),
    );
  }
}
