import 'package:flutter/material.dart';
import 'package:toastification/toastification.dart';

class AppToast {
  static void success(BuildContext context, String title,
          {String? description}) =>
      _show(context, ToastificationType.success, title, description);

  static void error(BuildContext context, String title,
          {String? description}) =>
      _show(context, ToastificationType.error, title, description);

  static void warning(BuildContext context, String title,
          {String? description}) =>
      _show(context, ToastificationType.warning, title, description);

  static void info(BuildContext context, String title, {String? description}) =>
      _show(context, ToastificationType.info, title, description);

  static void _show(
    BuildContext context,
    ToastificationType type,
    String title,
    String? description,
  ) {
    toastification.show(
      context: context,
      type: type,
      style: ToastificationStyle.flatColored, // الستايل اللي بالفيديو
      title: Text(title),
      description: description == null ? null : Text(description),
      alignment: Alignment.topCenter,
      autoCloseDuration: const Duration(seconds: 4),
      showProgressBar: true,
      dragToClose: true,
      borderRadius: BorderRadius.circular(16),
    );
  }
}

/// للتوافق مع الاستدعاءات القديمة في الشاشات
void showAppToast(
  BuildContext context,
  String message, {
  ToastificationType type = ToastificationType.success,
  String? description,
}) {
  switch (type) {
    case ToastificationType.error:
      AppToast.error(context, message, description: description);
    case ToastificationType.warning:
      AppToast.warning(context, message, description: description);
    case ToastificationType.info:
      AppToast.info(context, message, description: description);
    default:
      AppToast.success(context, message, description: description);
  }
}
