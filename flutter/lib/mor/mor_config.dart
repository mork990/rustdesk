import 'package:flutter/material.dart';

import '../consts.dart';
import '../models/platform_model.dart';
import 'mom_home_page.dart';
import 'controller_home_page.dart';

const String kMorRole = String.fromEnvironment('APP_ROLE');
const String kMorServer =
    String.fromEnvironment('MOR_SERVER', defaultValue: '64.177.64.10');
const String kMorKey = String.fromEnvironment('MOR_KEY',
    defaultValue: 'zzMkfdnNMVaNRlvS6OT79faoDeoVcUbPkfDdVEOdI1A=');
const String kMorAllowedId = String.fromEnvironment('MOM_ALLOWED_ID');
const String kMorName = String.fromEnvironment('MOR_NAME', defaultValue: 'מור');
const String kMomName =
    String.fromEnvironment('MOM_NAME', defaultValue: 'אמא');

const kMorGreen = Color(0xFF17795E);
const kMorGreenLight = Color(0xFFE3F2EB);
const kMorGround = Color(0xFFF6F4EF);
const kMorInk = Color(0xFF1C1B19);
const kMorMuted = Color(0xFF45423D);
const kMorMuted2 = Color(0xFF5C5850);
const kMorRed = Color(0xFFA8331F);
const kMorBorder = Color(0xFFD6D2C9);

bool get isMomApp => kMorRole == 'mom';
bool get isMorControllerApp => kMorRole == 'controller';
bool get isMorApp => isMomApp || isMorControllerApp;

Future<void> applyMorConfig() async {
  if (!isMorApp) return;
  await bind.mainSetOption(key: 'custom-rendezvous-server', value: kMorServer);
  await bind.mainSetOption(key: 'key', value: kMorKey);
  await bind.mainSetLocalOption(key: kCommConfKeyLang, value: 'he');
  if (isMomApp) {
    await bind.mainSetOption(key: kOptionApproveMode, value: 'click');
    await bind.mainSetOption(key: kOptionIdWhitelist, value: kMorAllowedId);
  } else {
    await bind.mainDeviceName(name: kMorName);
  }
}

Widget? morHomePage() {
  if (isMomApp) return const MomHomePage();
  if (isMorControllerApp) return const ControllerHomePage();
  return null;
}

Widget morScaffold({required Widget child, Color background = kMorGround}) {
  return Directionality(
    textDirection: TextDirection.rtl,
    child: Scaffold(
      backgroundColor: background,
      body: SafeArea(child: child),
    ),
  );
}

Widget morBigButton(String label,
    {required VoidCallback? onPressed,
    IconData? icon,
    bool outline = false,
    Color color = kMorGreen,
    double height = 68}) {
  final text = Row(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      if (icon != null) Icon(icon, size: 26),
      if (icon != null) const SizedBox(width: 10),
      Flexible(
          child: Text(label,
              textAlign: TextAlign.center,
              style:
                  const TextStyle(fontSize: 22, fontWeight: FontWeight.w700))),
    ],
  );
  final shape =
      RoundedRectangleBorder(borderRadius: BorderRadius.circular(20));
  return SizedBox(
    height: height,
    width: double.infinity,
    child: outline
        ? OutlinedButton(
            onPressed: onPressed,
            style: OutlinedButton.styleFrom(
                foregroundColor: color,
                side: BorderSide(color: color, width: 2),
                backgroundColor: Colors.white,
                shape: shape),
            child: text)
        : ElevatedButton(
            onPressed: onPressed,
            style: ElevatedButton.styleFrom(
                backgroundColor: color,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: shape),
            child: text),
  );
}

Widget morCard({required Widget child, EdgeInsets? padding}) {
  return Container(
    width: double.infinity,
    padding: padding ?? const EdgeInsets.all(24),
    decoration: BoxDecoration(
        color: Colors.white, borderRadius: BorderRadius.circular(24)),
    child: child,
  );
}

Widget morCircle(Widget child, {double size = 96, Color color = kMorGreenLight}) {
  return Container(
    width: size,
    height: size,
    decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    alignment: Alignment.center,
    child: child,
  );
}
