"""Public privacy policy page (linked from the app and App Store Connect)."""
from flask import Blueprint, jsonify

legal_bp = Blueprint("legal", __name__)

PAGE = """<!doctype html>
<html lang="ar">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Qimmah - Privacy Policy</title>
<style>body{font-family:sans-serif;max-width:700px;margin:auto;padding:16px;line-height:1.7}</style>
</head>
<body>
<section lang="ar" dir="rtl">
<h1>سياسة الخصوصية لتطبيق قمّة</h1>
<p>آخر تحديث: 28 ديسمبر 2026</p>
<h2>البيانات التي نجمعها</h2>
<p>الاسم والبريد الإلكتروني وكلمة المرور (تُحفظ مشفّرة بالتجزئة)، والتقييمات والبلاغات، والمسارات المفضلة والمكتملة، وصورة الحساب إذا اخترتها، وصور التقييمات. وتظهر صورة حسابك واسمك وتقييماتك للآخرين.</p>
<h2>الموقع</h2>
<p>يُستخدم موقعك أثناء استخدام التطبيق لعرض مكانك على الخريطة ومعرفة هل أنت على المسار. لا نرسل موقعك الحالي إلى خوادمنا. أما المصرح لهم بإضافة المسارات، فعند تسجيلهم مساراً (ويستمر التسجيل والشاشة مقفلة) ثم نشره، تُرفع نقاط المسار وتُحفظ وتظهر للجميع. يمكنك إيقاف الإذن من إعدادات الجهاز.</p>
<h2>استخدام البيانات</h2>
<p>لتشغيل حسابك، وإرسال رمز التحقق، وعرض تقييماتك باسمك للآخرين، ومراجعة البلاغات. لا نبيع بياناتك ولا نستخدمها للإعلانات أو التتبع.</p>
<h2>خدمات خارجية</h2>
<p>Railway (استضافة الخادم)، Aiven (قاعدة البيانات)، Resend (إرسال البريد)، Cloudinary (صور المسارات والتقييمات والحسابات)، Google Firebase Cloud Messaging (الإشعارات، ونحفظ رمز جهازك لإرسالها)، OpenStreetMap (صور الخريطة، ويصلها عنوان IP والمنطقة المعروضة، وقد تكون قريبة من موقعك).</p>
<h2>نقل البيانات وأمانها</h2>
<p>تُخزَّن بياناتك وتُعالَج لدى مزوّدي الخدمات المذكورين أعلاه، وقد تكون خوادمهم خارج المملكة العربية السعودية. وتنتقل البيانات بين التطبيق وخوادمنا عبر اتصال مشفّر (HTTPS)، وتُحفظ كلمات المرور بصيغة مجزّأة وليست نصًا واضحًا.</p>
<h2>الأطفال</h2>
<p>التطبيق غير موجّه للأطفال دون 13 سنة، ولا نجمع بياناتهم عن قصد. إذا علمنا أننا جمعنا بيانات طفل دون هذا العمر فسنحذفها. وإذا كنت تعتقد أن طفلك زوّدنا ببياناته فراسلنا لنحذفها.</p>
<h2>الاحتفاظ والحذف</h2>
<p>نحتفظ ببياناتك ما دام حسابك قائماً. يمكنك حذف الحساب من داخل التطبيق (الملف الشخصي ثم حذف الحساب)، فتُحذف بياناتك وتقييماتك ومساراتك المحفوظة. ولسحب موافقتك أو طلب الحذف راسلنا.</p>
<h2>حقوقك</h2>
<p>يحق لك طلب الاطلاع على بياناتك أو تصحيحها أو حذفها أو سحب موافقتك على معالجتها، وذلك بمراسلتنا على البريد أدناه.</p>
<h2 id="delete-account">طلب حذف الحساب بدون فتح التطبيق</h2>
<p>إذا لم تعد قادرًا على الدخول للتطبيق، راسلنا على <a href="mailto:qimmah.info@gmail.com">qimmah.info@gmail.com</a> من البريد المسجّل في حسابك بعنوان "طلب حذف حساب"، وسنحذف حسابك وبياناتك (الاسم والبريد والتقييمات والمسارات المحفوظة) خلال 30 يومًا.</p>
<h2>المحتوى المسيء</h2>
<p>لا نسمح بالمحتوى المسيء. يمكنك الإبلاغ عن أي تقييم أو حظر صاحبه، ونراجع البلاغات وقد نحذف المحتوى أو نوقف الحساب.</p>
<h2>التغييرات على هذه السياسة</h2>
<p>قد نحدّث هذه السياسة، وسنغيّر تاريخ "آخر تحديث" أعلاها عند ذلك.</p>
<h2>تواصل معنا</h2>
<p><a href="mailto:qimmah.info@gmail.com">qimmah.info@gmail.com</a></p>
</section>
<hr>
<section lang="en" dir="ltr">
<h1>Qimmah Privacy Policy</h1>
<p>Last updated: 28 December 2026</p>
<h2>Data we collect</h2>
<p>Your name, email address and password (stored only as a hash), your reviews and reports, your favorite and completed trails, your profile picture if you choose one, and review photos. Your profile picture, name and reviews are visible to others.</p>
<h2>Location</h2>
<p>Your location is used while you use the app to show where you are on the map and whether you are on the trail. We do not send your live location to our servers. If you are allowed to add trails, a route you record (recording continues with the screen locked) is uploaded, stored and shown to everyone when you publish it. You can turn the permission off in your device settings.</p>
<h2>How we use data</h2>
<p>To run your account, send verification codes, show your reviews with your name to others, and review reports. We do not sell your data or use it for advertising or tracking.</p>
<h2>Third-party services</h2>
<p>Railway (server hosting), Aiven (database), Resend (email delivery), Cloudinary (trail, review and profile images), Google Firebase Cloud Messaging (notifications; we store your device token to send them), OpenStreetMap (map tiles; it receives your IP address and the map area shown, which may be near your location).</p>
<h2>Data transfer and security</h2>
<p>Your data is stored and processed by the third-party services listed above, whose servers may be located outside Saudi Arabia. Data is sent between the app and our servers over an encrypted connection (HTTPS), and passwords are stored as hashes, not in plain text.</p>
<h2>Children</h2>
<p>The app is not directed to children under 13, and we do not knowingly collect their data. If we learn that we have collected data from a child under 13, we will delete it. If you believe your child has given us their data, contact us and we will remove it.</p>
<h2>Retention and deletion</h2>
<p>We keep your data while your account exists. You can delete your account in the app (Profile, then Delete account), which removes your data, reviews and saved trails. To withdraw consent or request deletion, email us.</p>
<h2>Your rights</h2>
<p>You may request access to, correction of, or deletion of your data, or withdraw your consent to its processing, by emailing us at the address below.</p>
<h2 id="delete-account-en">Requesting account deletion without opening the app</h2>
<p>If you can no longer access the app, email <a href="mailto:qimmah.info@gmail.com">qimmah.info@gmail.com</a> from the address registered to your account with the subject "Account deletion request", and we will delete your account and data (name, email, reviews and saved trails) within 30 days.</p>
<h2>Objectionable content</h2>
<p>Abusive content is not allowed. You can report any review or block its author; we review reports and may remove content or suspend accounts.</p>
<h2>Changes to this policy</h2>
<p>We may update this policy and will change the "Last updated" date above when we do.</p>
<h2>Contact us</h2>
<p><a href="mailto:qimmah.info@gmail.com">qimmah.info@gmail.com</a></p>
</section>
</body>
</html>
"""  # noqa: E501


@legal_bp.get("/privacy")
def privacy():
    return PAGE


@legal_bp.get("/.well-known/apple-app-site-association")
def apple_app_site_association():
    """Lets iOS link saved passwords (iCloud Keychain) to the Qimmah app."""
    return jsonify({"webcredentials": {"apps": ["CZ676T8F9F.com.Dhay-Qimmah"]}})