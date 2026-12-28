import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';

import '../../../core/storage/image_cache.dart';
import '../../../core/locale/locale_viewmodel.dart';
import '../../../core/theme/app_colors.dart';
import '../../../l10n/l10n.dart';
import '../../trails/data/trails_repository.dart';
import '../../trails/models/trail.dart';
import '../form/trail_form_rules.dart';
import '../route/route_math.dart';
import '../route/route_store.dart';
import '../route/route_sync_service.dart';
import '../route/views/route_section.dart';
import '../viewmodels/admin_viewmodel.dart';
import 'widgets/admin_helpers.dart';
import 'widgets/region_picker.dart';

// صفحة إضافة مسار جديد (أو تعديل مسار موجود لو انرسل لها trail)
class AddTrailScreen extends StatefulWidget {
  // null = إضافة، غير كذا = تعديل
  final Trail? trail;

  const AddTrailScreen({super.key, this.trail});

  @override
  State<AddTrailScreen> createState() => _AddTrailScreenState();
}

class _AddTrailScreenState extends State<AddTrailScreen> {
  final _nameArController = TextEditingController();
  final _nameEnController = TextEditingController();
  final _distanceController = TextEditingController();
  final _durationController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _descriptionEnController = TextEditingController();
  final _mapController = TextEditingController();
  final _addedByController = TextEditingController(); // اختياري

  // مفتاح لكل حقل عشان ننزل لأول حقل ناقص
  final Map<String, GlobalKey> _keys = {
    for (final field in _fields) field: GlobalKey(),
  };

  // ترتيب الحقول في الصفحة
  static const _fields = [
    'nameAr',
    'nameEn',
    'region',
    'difficulty',
    'route',
    'map',
    'distance',
    'duration',
    'description',
    'descriptionEn',
    'images',
  ];

  // ما نطلع الأخطاء إلا بعد أول محاولة نشر
  bool _submitted = false;

  // في التعديل: هل وصلت تفاصيل المسار كاملة (صور ونبذة وخط)؟
  bool _detailsLoaded = false;
  bool _imagesRemoved = false;

  final _picker = ImagePicker();

  // صور المسار الحالية (روابط من السيرفر) — تظهر في التعديل بس
  final List<String> _existingImages = [];

  // الصور الجديدة اللي اخترتيها (بيانات بايتات عشان تشتغل على الجوال والويب)
  final List<Uint8List> _images = [];

  // المنطقة المختارة (null = ما اختارت شي للحين)
  String? _region;

  // الصعوبة المختارة (لازم تنختار)
  String? _difficulty;

  // خط المسار
  List<LatLng> _route = [];
  String _routeSource = 'manual';
  bool _routeChanged = false; // ما نرسله إلا لو اعتمدت مسار جديد

  // هل نرسل للسيرفر الحين؟ (عشان نعطل الزر ونطلع دائرة تحميل)
  bool _isSaving = false;

  // قائمة المناطق (عدليها لو تبين)
  static const List<String> _regions = [
    'الرياض',
    'مكة المكرمة',
    'المدينة المنورة',
    'القصيم',
    'الشرقية',
    'عسير',
    'تبوك',
    'حائل',
    'الحدود الشمالية',
    'جازان',
    'نجران',
    'الباحة',
    'الجوف',
  ];

  // اسم المنطقة المعروض (القيمة اللي تنرسل للسيرفر تبقى بالعربي)
  String _regionLabel(BuildContext context, String value) {
    final l10n = context.l10n;
    switch (value) {
      case 'الرياض':
        return l10n.adminRegionRiyadh;
      case 'مكة المكرمة':
        return l10n.adminRegionMakkah;
      case 'المدينة المنورة':
        return l10n.adminRegionMadinah;
      case 'القصيم':
        return l10n.adminRegionQassim;
      case 'الشرقية':
        return l10n.adminRegionEastern;
      case 'عسير':
        return l10n.adminRegionAsir;
      case 'تبوك':
        return l10n.adminRegionTabuk;
      case 'حائل':
        return l10n.adminRegionHail;
      case 'الحدود الشمالية':
        return l10n.adminRegionNorthernBorders;
      case 'جازان':
        return l10n.adminRegionJazan;
      case 'نجران':
        return l10n.adminRegionNajran;
      case 'الباحة':
        return l10n.adminRegionBaha;
      case 'الجوف':
        return l10n.adminRegionJawf;
      default:
        return value;
    }
  }

  // هل نحن في وضع التعديل؟
  bool get _isEdit => widget.trail != null;

  @override
  void initState() {
    super.initState();

    // لو تعديل: نعبي الحقول ببيانات المسار
    // (نستخدم النسخة العربية مباشرة، حتى لو التطبيق بالإنجليزي)
    final trail = widget.trail;
    if (trail != null) {
      _nameArController.text = trail.nameAr;
      // السيرفر يرجّع الاسم العربي مكان الإنجليزي إذا ما فيه
      if (trail.nameEn != trail.nameAr) _nameEnController.text = trail.nameEn;
      _region = trail.regionAr;
      _difficulty = trail.difficulty;
      _distanceController.text = trail.distanceText;
      _durationController.text = trail.durationAr;
      _descriptionController.text = trail.descriptionAr;
      // السيرفر يرجّع العربي مكان الإنجليزي إذا ما فيه
      if (trail.descriptionEn != trail.descriptionAr) {
        _descriptionEnController.text = trail.descriptionEn;
      }
      _mapController.text = trail.mapUrl ?? '';
      _addedByController.text = trail.addedBy ?? '';
      _existingImages.addAll(trail.images);
      _loadDetails(trail.id);
    }
  }

  // القائمة ما فيها كل شي، فنجيب الصور والنبذة وخط المسار من التفاصيل
  Future<void> _loadDetails(int id) async {
    try {
      final full = await context.read<TrailsRepository>().getTrail(id);
      if (!mounted) return;
      setState(() {
        _detailsLoaded = true;
        if (!_routeChanged) _route = full.routePoints;
        if (!_imagesRemoved) {
          _existingImages
            ..clear()
            ..addAll(full.images);
        }
        if (_descriptionController.text.isEmpty) {
          _descriptionController.text = full.descriptionAr;
        }
        if (_descriptionEnController.text.isEmpty &&
            full.descriptionEn != full.descriptionAr) {
          _descriptionEnController.text = full.descriptionEn;
        }
        if (_mapController.text.isEmpty) {
          _mapController.text = full.mapUrl ?? '';
        }
      });
    } catch (_) {
      // بدون نت: نعدّل الحقول اللي عندنا، والباقي يبقى مثل ما هو
    }
  }

  // اعتمد المسار: نعبي خانة المسافة تلقائياً (المدة المتوقعة ما تتغير)
  void _onRouteApproved(List<LatLng> points, String source) {
    if (points.length < 2) return;
    setState(() {
      _route = points;
      _routeSource = source;
      _routeChanged = true;
      _distanceController.text = routeKm(points).toStringAsFixed(2);
    });
  }

  @override
  void dispose() {
    _nameArController.dispose();
    _nameEnController.dispose();
    _distanceController.dispose();
    _durationController.dispose();
    _descriptionController.dispose();
    _descriptionEnController.dispose();
    _mapController.dispose();
    _addedByController.dispose();
    super.dispose();
  }

  // اختيار صور من الاستوديو
  Future<void> _pickImages() async {
    final files = await _picker.pickMultiImage();
    if (files.isEmpty) return;
    final bytesList = await Future.wait(files.map((f) => f.readAsBytes()));
    if (!mounted) return;
    setState(() => _images.addAll(bytesList));
  }

  // كل الأخطاء الحالية: اسم الحقل ← الرسالة
  Map<String, String> _validate() {
    final l10n = context.l10n;
    final required = l10n.adminFieldRequired;
    final nameAr = _nameArController.text.trim();
    final nameEn = _nameEnController.text.trim();
    final map = extractUrl(_mapController.text);
    final distance = _parseDistance();
    // في التعديل بدون نت ما نقدر نتأكد من الصور والنبذة والخط
    final unknown = _isEdit && !_detailsLoaded;

    return {
      if (!unknown && _images.isEmpty && _existingImages.isEmpty)
        'images': l10n.adminPhotoRequired,
      if (nameAr.isEmpty)
        'nameAr': required
      else if (!hasArabic(nameAr))
        'nameAr': l10n.adminNameArInvalid,
      if (nameEn.isEmpty)
        'nameEn': required
      else if (hasArabic(nameEn))
        'nameEn': l10n.adminNameEnInvalid,
      if (_region == null || _region!.isEmpty) 'region': required,
      if (_difficulty == null) 'difficulty': required,
      if (!unknown && _route.length < 2) 'route': l10n.adminRouteRequired,
      if (map.isEmpty)
        'map': required
      else if (!isGoogleMapsUrl(map))
        'map': l10n.adminMapLinkInvalid,
      if (distance == null || distance <= 0 || distance >= 1000)
        'distance': l10n.adminDistanceInvalid,
      if (_durationController.text.trim().isEmpty) 'duration': required,
      if (!unknown && _descriptionController.text.trim().isEmpty)
        'description': required,
      if (!unknown && _descriptionEnController.text.trim().isEmpty)
        'descriptionEn': required
      else if (hasArabic(_descriptionEnController.text))
        'descriptionEn': l10n.descriptionEnInvalid,
    };
  }

  // replaceAll عشان لو انكتبت الفاصلة "،" أو "," بدل النقطة
  double? _parseDistance() => double.tryParse(
        _distanceController.text.trim().replaceAll(RegExp('[,،٫]'), '.'),
      );

  // نعيد رسم الأخطاء وهو يكتب (بعد أول محاولة)
  void _onChanged(String _) {
    if (_submitted) setState(() {});
  }

  Future<void> _pickRegion() async {
    FocusScope.of(context).unfocus();
    // المناطق الأساسية + أي منطقة جديدة انضافت مع مسار سابق
    final regions = <String>{
      ..._regions,
      ...context.read<AdminViewModel>().trails.map((t) => t.regionAr),
      if (_region != null) _region!,
    }.where((r) => r.isNotEmpty).toList();

    final value = await showRegionPicker(
      context,
      regions: regions,
      selected: _region,
      label: (r) => _regionLabel(context, r),
    );
    if (value != null && mounted) setState(() => _region = value);
  }

  Future<void> _pasteMapLink() async {
    final clipboard = await Clipboard.getData(Clipboard.kTextPlain);
    final text = clipboard?.text;
    if (text == null || !mounted) return;
    setState(() => _mapController.text = extractUrl(text));
  }

  // نشر مسار جديد، أو حفظ تعديلات مسار موجود
  Future<void> _onPublish() async {
    final l10n = context.l10n;

    // كل الحقول إجبارية: لو فيه ناقص ننزل لأول واحد
    final errors = _validate();
    setState(() => _submitted = true);
    if (errors.isNotEmpty) {
      showAdminToast(context, l10n.adminFixErrors);
      final target = _keys[_fields.firstWhere(errors.containsKey)]!;
      Scrollable.ensureVisible(
        target.currentContext!,
        duration: const Duration(milliseconds: 350),
        alignment: 0.1,
      );
      return;
    }

    final description = _descriptionController.text.trim();
    final descriptionEn = _descriptionEnController.text.trim();

    // البيانات اللي نرسلها (بأسماء الحقول اللي يتوقعها السيرفر)
    final data = <String, dynamic>{
      'name': _nameArController.text.trim(),
      'name_en': _nameEnController.text.trim(),
      'region': _region,
      'difficulty': _difficulty,
      'distance': _parseDistance(),
      'estimated_duration': _durationController.text.trim(),
      'map_url': extractUrl(_mapController.text),
      // فاضي = بدون اسم
      'added_by': _addedByController.text.trim(),
      // النبذة ما نرسلها فاضية، عشان ما نمسح النبذة القديمة في التعديل
      if (description.isNotEmpty) 'description': description,
      if (descriptionEn.isNotEmpty) 'description_en': descriptionEn,
      // الصور اللي بقيت بعد الحذف
      if (_imagesRemoved) 'images': List<String>.of(_existingImages),
    };

    setState(() => _isSaving = true);

    final vm = context.read<AdminViewModel>();
    final sync = context.read<RouteSyncService>();
    final route = _routeChanged ? routeGeoJson(_route, _routeSource) : null;
    final ok = _isEdit
        ? await vm.updateTrail(
            widget.trail!,
            data,
            images: _images,
            route: route,
          )
        : await vm.addTrail({
            ...data,
            if (route != null) 'route_coordinates': route,
          }, images: _images);

    // ما فيه نت؟ نحفظه بالجهاز وينرفع لحاله (الصور ما تنحفظ)
    var queued = false;
    // الطابور يرفع بحساب الأدمن، فما نستخدمه للهايكر
    if (!ok &&
        !vm.hikerMode &&
        route != null &&
        isTemporaryError(vm.lastError!)) {
      await sync.enqueue(
        PendingUpload(
          id: DateTime.now().microsecondsSinceEpoch.toString(),
          trailId: widget.trail?.id,
          data: data,
          route: route,
        ),
      );
      queued = true;
    }
    if ((ok || queued) && route != null) await sync.store.clearDraft();

    if (!mounted) return;
    setState(() => _isSaving = false);

    if (queued) {
      showAdminToast(
        context,
        _images.isEmpty ? l10n.routeQueued : l10n.routeQueuedNoImages,
      );
      Navigator.pop(context);
    } else if (ok) {
      showAdminToast(
        context,
        _isEdit
            ? l10n.changesSaved
            : vm.hikerMode
                ? l10n.trailSentForReview
                : l10n.adminTrailPublished,
      );
      Navigator.pop(context);
    } else {
      showAdminToast(context, l10n.adminSaveTrailFailed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final errors = _submitted ? _validate() : const <String, String>{};

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        centerTitle: true,
        toolbarHeight: 72,
        leadingWidth: 64,
        // زر الرجوع (يمين في العربي)
        leading: Padding(
          padding: const EdgeInsetsDirectional.only(start: 16),
          child: Center(
            child: _CircleButton(
              icon: Icons.chevron_left,
              onTap: () => Navigator.pop(context),
            ),
          ),
        ),
        // الشعار مع اسم الصفحة
        title: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset('assets/images/logo_mountains.png', height: 16),
            Directionality(
              textDirection: TextDirection.ltr,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    context.l10n.adminBrandLatin,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary,
                    ),
                  ),
                  Container(
                    width: 1.5,
                    height: 16,
                    margin: const EdgeInsets.symmetric(horizontal: 8),
                    color: AppColors.primary,
                  ),
                  Text(
                    context.l10n.adminBrandArabic,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
            ),
            Text(
              _isEdit
                  ? context.l10n.adminEditTrailTitle
                  : context.l10n.adminAddTrailTitle,
              style: const TextStyle(fontSize: 11, color: AppColors.grey),
            ),
          ],
        ),
        // زر اللغة (يسار في العربي)
        actions: [
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 16),
            child: Center(
              child: InkWell(
                onTap: () => context.read<LocaleViewModel>().toggle(),
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 9,
                  ),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surface,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Directionality(
                    textDirection: TextDirection.ltr,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          context.watch<LocaleViewModel>().isEnglish
                              ? 'AR'
                              : 'EN',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(width: 6),
                        const Icon(Icons.language, size: 18),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      // SingleChildScrollView (مو ListView) عشان نقدر ننزل لأي حقل ناقص
      body: SingleChildScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        child: Column(
          children: [
            _Section(
              icon: Icons.info_outline,
              title: l10n.adminSectionBasics,
              children: [
                _Field(
                  key: _keys['nameAr'],
                  label: l10n.adminTrailNameAr,
                  child: TextField(
                    controller: _nameArController,
                    textInputAction: TextInputAction.next,
                    onChanged: _onChanged,
                    decoration: _decoration(
                      hint: l10n.adminTrailNameArHint,
                      error: errors['nameAr'],
                    ),
                  ),
                ),
                _Field(
                  key: _keys['nameEn'],
                  label: l10n.adminTrailNameEn,
                  child: TextField(
                    controller: _nameEnController,
                    textDirection: TextDirection.ltr,
                    textInputAction: TextInputAction.next,
                    textCapitalization: TextCapitalization.words,
                    onChanged: _onChanged,
                    decoration: _decoration(
                      hint: 'Wadi Lajab Trail',
                      error: errors['nameEn'],
                    ),
                  ),
                ),
                _Field(
                  key: _keys['region'],
                  label: l10n.region,
                  child: InkWell(
                    onTap: _pickRegion,
                    borderRadius: BorderRadius.circular(14),
                    child: InputDecorator(
                      isEmpty: false,
                      decoration: _decoration(
                        error: errors['region'],
                        suffix: const Icon(Icons.expand_more),
                      ),
                      child: Text(
                        _region == null
                            ? l10n.adminSelectRegionHint
                            : _regionLabel(context, _region!),
                        style: _region == null
                            ? const TextStyle(color: Colors.grey)
                            : null,
                      ),
                    ),
                  ),
                ),
                _Field(
                  key: _keys['difficulty'],
                  label: l10n.difficulty,
                  error: errors['difficulty'],
                  child: Row(
                    children: [
                      for (final option in [
                        ('easy', l10n.difficultyEasy, Colors.green),
                        ('moderate', l10n.difficultyModerate, Colors.blue),
                        ('hard', l10n.difficultyHard, Colors.deepOrange),
                      ]) ...[
                        if (option.$1 != 'easy') const SizedBox(width: 8),
                        Expanded(
                          child: _DifficultyOption(
                            label: option.$2,
                            color: option.$3,
                            selected: _difficulty == option.$1,
                            onTap: () =>
                                setState(() => _difficulty = option.$1),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
            _Section(
              icon: Icons.map_outlined,
              title: l10n.adminSectionLocation,
              children: [
                _Field(
                  key: _keys['route'],
                  label: l10n.routeSectionTitle,
                  error: errors['route'],
                  child: RouteSection(
                    points: _route,
                    source: _routeSource,
                    onApproved: _onRouteApproved,
                  ),
                ),
                _Field(
                  key: _keys['map'],
                  label: l10n.adminMapLink,
                  child: TextField(
                    controller: _mapController,
                    textDirection: TextDirection.ltr,
                    keyboardType: TextInputType.url,
                    autocorrect: false,
                    onChanged: _onChanged,
                    decoration: _decoration(
                      hint: 'https://maps.app.goo.gl/...',
                      helper: l10n.adminMapLinkHelp,
                      error: errors['map'],
                      suffix: IconButton(
                        icon: const Icon(Icons.content_paste),
                        tooltip: l10n.adminPaste,
                        onPressed: _pasteMapLink,
                      ),
                    ),
                  ),
                ),
                // المسافة والمدة جنب بعض
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: _Field(
                        key: _keys['distance'],
                        label: l10n.adminDistanceKm,
                        child: TextField(
                          controller: _distanceController,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          onChanged: _onChanged,
                          decoration: _decoration(
                            hint: '6',
                            error: errors['distance'],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _Field(
                        key: _keys['duration'],
                        label: l10n.adminDurationHours,
                        child: TextField(
                          controller: _durationController,
                          onChanged: _onChanged,
                          decoration: _decoration(
                            hint: '2–3',
                            error: errors['duration'],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            _Section(
              icon: Icons.notes,
              title: l10n.adminSectionAbout,
              children: [
                _Field(
                  label: l10n.adminAddedBy,
                  optional: true,
                  child: TextField(
                    controller: _addedByController,
                    maxLength: 40,
                    textCapitalization: TextCapitalization.words,
                    decoration: _decoration(
                      hint: 'Sara',
                      helper: l10n.adminAddedByHelp,
                    ).copyWith(counterText: ''),
                  ),
                ),
                _Field(
                  key: _keys['description'],
                  label: l10n.adminTrailAbout,
                  child: TextField(
                    controller: _descriptionController,
                    minLines: 4,
                    maxLines: 8,
                    onChanged: _onChanged,
                    decoration: _decoration(
                      hint: l10n.adminTrailAboutHint,
                      error: errors['description'],
                    ),
                  ),
                ),
                _Field(
                  key: _keys['descriptionEn'],
                  label: l10n.descriptionEnLabel,
                  child: TextField(
                    controller: _descriptionEnController,
                    textDirection: TextDirection.ltr,
                    minLines: 4,
                    maxLines: 8,
                    onChanged: _onChanged,
                    decoration: _decoration(
                      hint: 'A short description of the trail...',
                      error: errors['descriptionEn'],
                    ),
                  ),
                ),
              ],
            ),
            // الصور بعد النبذة
            _Section(
              icon: Icons.photo_library_outlined,
              title: l10n.adminSectionPhotos,
              children: [
                _Field(
                  key: _keys['images'],
                  label: l10n.adminTrailImages,
                  error: errors['images'],
                  child: SizedBox(
                    height: 84,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: [
                        _AddImageButton(onTap: _pickImages),
                        // الصور الحالية (من السيرفر)
                        for (int i = 0; i < _existingImages.length; i++)
                          _ImageThumb(
                            image: CachedNetworkImageProvider(
                              _existingImages[i],
                              cacheManager: AppImageCache.instance,
                            ),
                            onRemove: () => setState(() {
                              _existingImages.removeAt(i);
                              _imagesRemoved = true;
                            }),
                          ),
                        // الصور الجديدة (من الاستوديو)
                        for (int i = 0; i < _images.length; i++)
                          _ImageThumb(
                            image: MemoryImage(_images[i]),
                            onRemove: () => setState(() => _images.removeAt(i)),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      // الأزرار ثابتة تحت
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                flex: 2,
                child: ElevatedButton(
                  // أثناء الحفظ نعطل الزر عشان ما ينضغط مرتين
                  onPressed: _isSaving ? null : _onPublish,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: _isSaving
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Text(
                          _isEdit
                              ? context.l10n.saveChanges
                              : context.l10n.adminPublishTrail,
                        ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: Text(context.l10n.adminCancel),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// زر دائري صغير (للرجوع)
class _CircleButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _CircleButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      customBorder: const CircleBorder(),
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Theme.of(context).colorScheme.surface,
          border: Border.all(color: AppColors.border),
        ),
        child: Icon(icon, size: 22),
      ),
    );
  }
}

// زر إضافة صورة
class _AddImageButton extends StatelessWidget {
  final VoidCallback onTap;

  const _AddImageButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: 8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          width: 84,
          height: 84,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.image_outlined, color: AppColors.primary),
              const SizedBox(height: 4),
              Text(
                context.l10n.adminAddImage,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// صورة مصغرة مع زر حذف (×): تقبل صورة من الإنترنت أو من الجهاز
class _ImageThumb extends StatelessWidget {
  final ImageProvider image;
  final VoidCallback onRemove;

  const _ImageThumb({required this.image, required this.onRemove});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: 8),
      child: SizedBox(
        width: 84,
        height: 84,
        child: Stack(
          fit: StackFit.expand,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: Image(
                image: image,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  color: AppColors.primaryLight,
                  child: const Icon(Icons.terrain, color: AppColors.disabled),
                ),
              ),
            ),
            Positioned(
              top: 4,
              left: 4,
              child: InkWell(
                onTap: onRemove,
                customBorder: const CircleBorder(),
                child: Container(
                  width: 22,
                  height: 22,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.black54,
                  ),
                  child: const Icon(Icons.close, size: 14, color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// زر اختيار الصعوبة (نقطة ملونة + نص)
class _DifficultyOption extends StatelessWidget {
  final String label;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  const _DifficultyOption({
    required this.label,
    required this.color,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: selected ? color.withValues(alpha: 0.12) : Colors.transparent,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? color : AppColors.border,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontWeight: selected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// شكل الحقول: نفس ثيم التطبيق + حدود حمراء وقت الخطأ
InputDecoration _decoration({
  String? hint,
  String? helper,
  String? error,
  Widget? suffix,
}) {
  OutlineInputBorder border(double width) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: adminDanger, width: width),
      );
  return InputDecoration(
    hintText: hint,
    helperText: helper,
    helperMaxLines: 2,
    errorText: error,
    errorMaxLines: 2,
    errorStyle: const TextStyle(color: adminDanger),
    errorBorder: border(1),
    focusedErrorBorder: border(1.5),
    suffixIcon: suffix,
  );
}

// كرت يجمع الحقول المتشابهة
class _Section extends StatelessWidget {
  final IconData icon;
  final String title;
  final List<Widget> children;

  const _Section({
    required this.icon,
    required this.title,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 2),
      decoration: BoxDecoration(
        color: dark ? const Color(0xFF232E28) : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: dark ? const Color(0xFF2E3A34) : AppColors.border,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 16,
                backgroundColor: AppColors.primaryLight,
                child: Icon(icon, size: 18, color: AppColors.primary),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ...children,
        ],
      ),
    );
  }
}

// عنوان الحقل (مع نجمة "إجباري") + الحقل + رسالة الخطأ للي ما هو TextField
class _Field extends StatelessWidget {
  final String label;
  final Widget child;
  final String? error;
  final bool optional; // بدون نجمة

  const _Field({
    super.key,
    required this.label,
    required this.child,
    this.error,
    this.optional = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text.rich(
            TextSpan(
              text: label,
              children: [
                if (!optional)
                  const TextSpan(
                    text: ' *',
                    style: TextStyle(color: adminDanger),
                  ),
              ],
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          child,
          if (error != null)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                error!,
                style: const TextStyle(fontSize: 12, color: adminDanger),
              ),
            ),
        ],
      ),
    );
  }
}
