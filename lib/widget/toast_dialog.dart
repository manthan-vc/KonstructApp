import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:konstruct/constant/color_constant.dart';

void showToastDialog({
  BuildContext? context,
  required String msg,
  int? duration,
  Color? textColor,
  Color? backGroundColor,
  Toast? toastLength,
  ToastGravity? toastGravity,
}) {
  String cleanMsg = msg;
  final lower = msg.toLowerCase();
  if (lower.contains('socketexception') ||
      lower.contains('clientexception') ||
      lower.contains('failed host lookup') ||
      lower.contains('network is unreachable') ||
      lower.contains('handshakeexception') ||
      lower.contains('connection refused') ||
      lower.contains('connection timed out')) {
    cleanMsg = "Network not available. Please check your connection.";
  }

  Fluttertoast.showToast(
    msg: cleanMsg,
    toastLength: toastLength ?? Toast.LENGTH_LONG,
    gravity: toastGravity ?? ToastGravity.BOTTOM,
    textColor: textColor ?? ColorConstant.white,
    backgroundColor: backGroundColor ?? ColorConstant.black,
    timeInSecForIosWeb: duration ?? 3,
  );
}
