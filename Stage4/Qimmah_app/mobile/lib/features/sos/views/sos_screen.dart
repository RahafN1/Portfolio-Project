import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/services/location_service.dart';
import '../../../l10n/l10n.dart';
import '../data/emergency_contact_store.dart';
import '../utils/sos_helpers.dart';
import 'emergency_contact_sheet.dart';

class SosScreen extends StatefulWidget {
  final String trailName;
  final String regionAr; // نحدد منها رقم الإسعاف

  const SosScreen({super.key, required this.trailName, required this.regionAr});

  @override
  State<SosScreen> createState() => _SosScreenState();
}

class _SosScreenState extends State<SosScreen> {
  final _store = EmergencyContactStore();
  EmergencyContact? _contact;
  Position? _position;
  bool _locating = true;

  @override
  void initState() {
    super.initState();
    _loadContact();
    _loadLocation();
  }

  Future<void> _loadContact() async {
    final contact = await _store.load();
    if (mounted) setState(() => _contact = contact);
  }

  Future<void> _loadLocation() async {
    // 1) آخر موقع معروف يطلع فوراً
    try {
      final last = await Geolocator.getLastKnownPosition();
      if (mounted && last != null) setState(() => _position = last);
    } catch (_) {}

    // 2) بعدين نحدثه بالموقع الدقيق
    Position? current;
    try {
      current = await LocationService().getCurrentLocation();
    } catch (_) {}
    if (!mounted) return;
    setState(() {
      _position = current ?? _position;
      _locating = false;
    });
  }

  String? get _time {
    final time = _position?.timestamp.toLocal();
    if (time == null) return null;
    return TimeOfDay.fromDateTime(time).format(context);
  }

  Future<void> _open(Uri uri) async {
    var opened = false;
    try {
      opened = await launchUrl(uri);
    } catch (_) {}
    if (!opened && mounted) _toast(context.l10n.sosActionFailed);
  }

  void _toast(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  void _sendLocation(String phone) {
    final body = sosMessage(
      trailName: widget.trailName,
      lat: _position?.latitude,
      lng: _position?.longitude,
      accuracyMeters: _position?.accuracy,
      time: _position?.timestamp.toLocal(),
      english: L10n.isEnglish,
    );
    _open(smsUri(phone, body));
  }

  Future<void> _editContact() async {
    final changed =
        await showEmergencyContactSheet(context, contact: _contact);
    if (changed) await _loadContact();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final number = ambulanceNumber(widget.regionAr);
    final position = _position;
    final contact = _contact;
    final coordinates = position == null
        ? null
        : '${position.latitude.toStringAsFixed(5)}, '
            '${position.longitude.toStringAsFixed(5)}';

    return Scaffold(
      appBar: AppBar(title: Text(l10n.sosTitle)),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          if (_locating) ...[
            Text(l10n.sosLocating, textAlign: TextAlign.center),
            const SizedBox(height: 8),
            const LinearProgressIndicator(),
          ],
          if (coordinates != null) ...[
            const SizedBox(height: 16),
            Text(
              coordinates,
              textDirection: TextDirection.ltr,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
            ),
            Text(
              l10n.sosAccuracy(position!.accuracy.round()),
              textAlign: TextAlign.center,
            ),
            Text(l10n.sosLocationAt(_time!), textAlign: TextAlign.center),
            TextButton.icon(
              onPressed: () {
                Clipboard.setData(ClipboardData(text: coordinates));
                _toast(l10n.sosCopied);
              },
              icon: const Icon(Icons.copy),
              label: Text(l10n.sosCopy),
            ),
          ] else if (!_locating)
            Text(l10n.sosNoLocation, textAlign: TextAlign.center),
          const SizedBox(height: 24),
          FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFA6382A),
              foregroundColor: Colors.white,
              minimumSize: const Size.fromHeight(64),
            ),
            onPressed: () => _open(callUri(number)),
            icon: const Icon(Icons.local_hospital),
            label: Text(l10n.sosCallAmbulance(number)),
          ),
          const SizedBox(height: 12),
          if (contact == null)
            OutlinedButton.icon(
              onPressed: _editContact,
              icon: const Icon(Icons.person_add),
              label: Text(l10n.sosAddContact),
            )
          else ...[
            FilledButton.icon(
              onPressed: () => _sendLocation(contact.phone),
              icon: const Icon(Icons.sms),
              label: Text(l10n.sosSendLocation),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () => _open(callUri(contact.phone)),
              icon: const Icon(Icons.call),
              label: Text(l10n.sosCallFamily),
            ),
            TextButton(
              onPressed: _editContact,
              child: Text('${l10n.sosEditContact} (${contact.name})'),
            ),
          ],
          const SizedBox(height: 24),
          Text(
            l10n.sosNetworkNote,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 12),
          ),
        ],
      ),
    );
  }
}
