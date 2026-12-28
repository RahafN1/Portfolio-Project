import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/services/location_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../l10n/l10n.dart';
import '../data/emergency_contact_store.dart';
import '../utils/sos_helpers.dart';
import 'emergency_contact_sheet.dart';
import 'widgets/sos_button.dart';

class SosScreen extends StatefulWidget {
  final String? trailName;

  const SosScreen({super.key, this.trailName});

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

  String _message() => sosMessage(
      trailName: widget.trailName,
      lat: _position?.latitude,
      lng: _position?.longitude,
      accuracyMeters: _position?.accuracy,
      time: _position?.timestamp.toLocal(),
        english: L10n.isEnglish,
      );

  void _sendLocation(String phone) => _open(smsUri(phone, _message()));

  // قائمة المشاركة (واتساب وغيره). context الزر لازم للآيباد
  Future<void> _share(BuildContext buttonContext) async {
    final box = buttonContext.findRenderObject() as RenderBox?;
    try {
      await SharePlus.instance.share(
        ShareParams(
          text: _message(),
          sharePositionOrigin:
              box == null ? null : box.localToGlobal(Offset.zero) & box.size,
        ),
      );
    } catch (_) {
      if (mounted) _toast(context.l10n.sosActionFailed);
    }
  }

  Future<void> _editContact() async {
    final changed =
        await showEmergencyContactSheet(context, contact: _contact);
    if (changed) await _loadContact();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final position = _position;
    final contact = _contact;
    final trailName = widget.trailName;
    final coordinates = position == null
        ? null
        : '${position.latitude.toStringAsFixed(5)}, '
            '${position.longitude.toStringAsFixed(5)}';
    const bigButton = Size.fromHeight(56);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.sosTitle)),
      // الإلغاء ثابت تحت ويبان دايماً
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
          child: OutlinedButton(
            style: OutlinedButton.styleFrom(minimumSize: bigButton),
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.sosCancel),
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // أهم زر أول شي، ومكانه ما يتحرك لما يوصل الموقع
          FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: SosButton.color,
              foregroundColor: Colors.white,
              minimumSize: const Size.fromHeight(88),
              textStyle:
                  const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            onPressed: () => _open(callUri(ambulanceNumber)),
            icon: const Icon(Icons.call, size: 28),
            label: Text(l10n.sosCallAmbulance(ambulanceNumber)),
          ),
          const SizedBox(height: 12),
          Builder(
            builder: (buttonContext) => FilledButton.icon(
              style: FilledButton.styleFrom(minimumSize: bigButton),
              onPressed: () => contact == null
                  ? _share(buttonContext)
                  : _sendLocation(contact.phone),
              icon: const Icon(Icons.share_location),
              label: Text(
                contact == null ? l10n.sosShareLocation : l10n.sosSendLocation,
              ),
            ),
          ),
          const SizedBox(height: 20),
          // الموقع الحالي واسم المسار
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  if (trailName != null) ...[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.hiking, size: 20),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            trailName,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                  ],
                  if (_locating) ...[
                    Text(l10n.sosLocating, textAlign: TextAlign.center),
                    const SizedBox(height: 8),
                    const LinearProgressIndicator(),
                  ],
                  if (coordinates != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      coordinates,
                      textDirection: TextDirection.ltr,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      l10n.sosAccuracy(position!.accuracy.round()),
                      style: TextStyle(color: AppColors.muted(context)),
                    ),
                    Text(
                      l10n.sosLocationAt(_time!),
                      style: TextStyle(color: AppColors.muted(context)),
                    ),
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
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          if (contact == null)
            TextButton.icon(
              onPressed: _editContact,
              icon: const Icon(Icons.person_add),
              label: Text(l10n.sosAddContact),
            )
          else ...[
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(minimumSize: bigButton),
              onPressed: () => _open(callUri(contact.phone)),
              icon: const Icon(Icons.call),
              label: Text(l10n.sosCallFamily),
            ),
            Builder(
              builder: (buttonContext) => TextButton(
                onPressed: () => _share(buttonContext),
                child: Text(l10n.sosShareOther),
              ),
            ),
            TextButton(
              onPressed: _editContact,
              child: Text('${l10n.sosEditContact} (${contact.name})'),
            ),
          ],
          const SizedBox(height: 16),
          Text(
            l10n.sosNetworkNote,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12, color: AppColors.muted(context)),
          ),
        ],
      ),
    );
  }
}
