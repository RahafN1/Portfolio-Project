import resend
from flask import current_app

from app.errors import APIError

# الشعار يخدمه السيرفر من app/static (الإيميل يحتاج رابط كامل للصورة)
LOGO_URL = ("https://portfolio-project-production-d5d7.up.railway.app"
            "/static/email_logo.png")

# جداول وستايل داخل العنصر: هذا اللي تدعمه برامج الإيميل
OTP_TEMPLATE = """\
<!DOCTYPE html>
<html lang="ar" dir="rtl">
<head><meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1"></head>
<body style="margin:0;padding:0;background-color:#F6F5F1;">
<div style="display:none;max-height:0;overflow:hidden;">رمزك {code}، صالح لمدة 10 دقائق</div>
<table role="presentation" width="100%" cellpadding="0" cellspacing="0" dir="rtl"
       style="background-color:#F6F5F1;font-family:Tahoma,Arial,sans-serif;">
<tr><td align="center" style="padding:32px 16px;">
  <table role="presentation" width="100%" cellpadding="0" cellspacing="0"
         style="max-width:440px;background-color:#FFFFFF;border:1px solid #DDDDDA;border-radius:20px;">
    <tr><td align="center" style="padding:32px 24px 0;">
      <img src="{logo}" width="112" alt="" style="display:block;border:0;">
      <div style="font-size:30px;font-weight:bold;color:#1F5233;padding-top:8px;">قمة</div>
    </td></tr>
    <tr><td align="center" style="padding:24px 24px 0;">
      <div style="font-size:19px;font-weight:bold;color:#2B2B2B;">رمز التحقق</div>
      <div style="font-size:14px;line-height:24px;color:#555555;padding-top:8px;">
        أدخل الرمز التالي في التطبيق عشان تكمل</div>
    </td></tr>
    <tr><td align="center" style="padding:20px 24px;">
      <div dir="ltr" style="display:inline-block;background-color:#E3EDE6;border-radius:16px;
           padding:16px 20px 16px 28px;font-size:36px;font-weight:bold;letter-spacing:8px;
           color:#1F5233;">{code}</div>
      <div style="font-size:13px;color:#C97B47;padding-top:14px;">صالح لمدة 10 دقائق</div>
    </td></tr>
    <tr><td align="center" style="padding:16px 24px 28px;border-top:1px solid #EEEEEB;">
      <div style="font-size:12px;line-height:20px;color:#777777;">
        ما طلبت هذا الرمز؟ تجاهل الرسالة، ولا تشاركه مع أحد.</div>
    </td></tr>
  </table>
</td></tr>
</table>
</body>
</html>
"""


def send_otp_email(email, code):
    """Send the 6-digit verification code with Resend.

    Without RESEND_API_KEY (local development) the code is printed
    in the API logs instead, so you can test without sending emails.
    """
    api_key = current_app.config.get("RESEND_API_KEY")
    if not api_key:
        print(f"[DEV] OTP for {email}: {code}", flush=True)
        return

    resend.api_key = api_key
    try:
        resend.Emails.send({
            "from": current_app.config["MAIL_FROM"],
            "to": [email],
            "subject": "رمز التحقق - قمة",
            "html": OTP_TEMPLATE.replace("{code}", code).replace("{logo}", LOGO_URL),
            # نسخة نصية للي ما يعرض HTML
            "text": f"رمز التحقق الخاص بك: {code}\nصالح لمدة 10 دقائق.",
        })
    except Exception:
        current_app.logger.exception("Resend failed")
        raise APIError("Could not send the verification code, please request a new one", 502)
