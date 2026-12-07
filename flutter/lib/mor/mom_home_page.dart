import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../common.dart';
import '../consts.dart';
import '../models/platform_model.dart';
import '../models/server_model.dart';
import 'mor_config.dart';

class MomHomePage extends StatefulWidget {
  const MomHomePage({Key? key}) : super(key: key);

  @override
  State<MomHomePage> createState() => _MomHomePageState();
}

class _MomHomePageState extends State<MomHomePage> with WidgetsBindingObserver {
  bool _overlayOk = false;
  bool _batteryOk = false;
  bool _bootSet = false;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    gFFI.serverModel.checkAndroidPermission();
    gFFI.serverModel.fetchID();
    gFFI.invokeMethod("check_service");
    _refreshPermissions();
    _timer = Timer.periodic(const Duration(seconds: 2), (_) {
      gFFI.serverModel.fetchID();
      gFFI.invokeMethod("check_service");
      _refreshPermissions();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _refreshPermissions();
  }

  Future<void> _refreshPermissions() async {
    final overlay = await AndroidPermissionManager.check(kSystemAlertWindow);
    final battery =
        await AndroidPermissionManager.check(kRequestIgnoreBatteryOptimizations);
    if (!mounted) return;
    if (overlay != _overlayOk || battery != _batteryOk) {
      setState(() {
        _overlayOk = overlay;
        _batteryOk = battery;
      });
    }
  }

  Future<void> _startSharing() async {
    await gFFI.serverModel.checkRequestNotificationPermission();
    await gFFI.serverModel.startService();
  }

  void _enableBootIfReady(ServerModel m) {
    if (_bootSet || !_overlayOk || !_batteryOk || !m.isStart) return;
    _bootSet = true;
    gFFI.invokeMethod(AndroidChannel.kSetStartOnBootOpt, true);
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: gFFI.serverModel,
      child: Consumer<ServerModel>(builder: (context, m, _) {
        _enableBootIfReady(m);
        final active = m.clients
            .where((c) => c.authorized && !c.disconnected)
            .toList();
        final ready = m.isStart && m.mediaOk && m.inputOk && _overlayOk;
        if (active.isNotEmpty) return _buildActive(m, active.first);
        if (!ready) return _buildSetup(m);
        return _buildReady(m);
      }),
    );
  }

  Widget _header() {
    return Row(children: [
      Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
            color: kMorGreen, borderRadius: BorderRadius.circular(12)),
        child: const Icon(Icons.favorite_border, color: Colors.white),
      ),
      const SizedBox(width: 10),
      Text('עזרה מ$kMorName',
          style: const TextStyle(
              fontSize: 20, fontWeight: FontWeight.w700, color: kMorInk)),
    ]);
  }

  Widget _idFooter(ServerModel m) {
    final id = m.serverId.text;
    return Text('קוד הטלפון: $id',
        textAlign: TextAlign.center,
        style: const TextStyle(fontSize: 15, color: kMorMuted2));
  }

  Widget _buildReady(ServerModel m) {
    return morScaffold(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 20),
        child: Column(children: [
          _header(),
          const SizedBox(height: 20),
          morCard(
            padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 24),
            child: Column(children: [
              morCircle(const Icon(Icons.check, size: 56, color: kMorGreen)),
              const SizedBox(height: 14),
              const Text('הטלפון מוכן',
                  style: TextStyle(
                      fontSize: 32, fontWeight: FontWeight.w700, color: kMorInk)),
              const SizedBox(height: 10),
              Text(
                  'כש$kMorName ירצה לעזור לך, תקפוץ לך הודעה. רק צריך ללחוץ "אשר".',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      fontSize: 20, height: 1.5, color: kMorMuted)),
            ]),
          ),
          const SizedBox(height: 20),
          morCard(
            padding: const EdgeInsets.all(18),
            child: Row(children: [
              morCircle(const Icon(Icons.lock_outline, color: Color(0xFF2F4F9E)),
                  size: 48, color: const Color(0xFFEEF1F8)),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(kMorAllowedId.isEmpty
                          ? 'רק מי שתאשרי יכול להתחבר'
                          : 'רק $kMorName יכול להתחבר',
                          style: const TextStyle(
                              fontSize: 19,
                              fontWeight: FontWeight.w500,
                              color: kMorInk)),
                      const Text('אף אחד לא נכנס בלי שתלחצי "אשר"',
                          style: TextStyle(fontSize: 16, color: kMorMuted2)),
                    ]),
              ),
            ]),
          ),
          const Spacer(),
          const Text('האפליקציה עובדת לבד ברקע. אין צורך לפתוח אותה.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 15, color: kMorMuted2)),
          const SizedBox(height: 8),
          _idFooter(m),
        ]),
      ),
    );
  }

  Widget _step(int n, String title, String subtitle, bool done,
      VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: morCard(
        padding: const EdgeInsets.all(16),
        child: Row(children: [
          morCircle(
              done
                  ? const Icon(Icons.check, color: kMorGreen, size: 28)
                  : Text('$n',
                      style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                          color: kMorInk)),
              size: 48,
              color: done ? kMorGreenLight : const Color(0xFFEDEAE3)),
          const SizedBox(width: 14),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title,
                  style: const TextStyle(
                      fontSize: 19, fontWeight: FontWeight.w700, color: kMorInk)),
              Text(subtitle,
                  style: const TextStyle(fontSize: 15, color: kMorMuted2)),
            ]),
          ),
          if (!done)
            ElevatedButton(
              onPressed: onTap,
              style: ElevatedButton.styleFrom(
                  backgroundColor: kMorGreen,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(72, 48),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14))),
              child: const Text('הפעלה',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
            ),
        ]),
      ),
    );
  }

  Widget _buildSetup(ServerModel m) {
    return morScaffold(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
        children: [
          _header(),
          const SizedBox(height: 20),
          const Text('הגדרה של פעם אחת',
              style: TextStyle(
                  fontSize: 28, fontWeight: FontWeight.w700, color: kMorInk)),
          const SizedBox(height: 6),
          Text('לוחצים על "הפעלה" בכל שורה ומאשרים. אחרי זה $kMorName יוכל לעזור לך.',
              style: const TextStyle(fontSize: 17, height: 1.4, color: kMorMuted)),
          const SizedBox(height: 18),
          _step(1, 'שיתוף המסך', 'בחלון שיקפוץ לוחצים "התחל עכשיו"',
              m.isStart && m.mediaOk, _startSharing),
          _step(2, 'לחיצות מרחוק',
              'בהגדרות לוחצים על "עזרה מ$kMorName" ומפעילים',
              m.inputOk,
              () => AndroidPermissionManager.startAction(
                  kActionAccessibilitySettings)),
          _step(3, 'הודעה מעל המסך', 'מפעילים את המתג ליד "עזרה מ$kMorName"',
              _overlayOk,
              () => AndroidPermissionManager.request(kSystemAlertWindow)),
          _step(4, 'עבודה ברקע', 'בחלון שיקפוץ לוחצים "אישור"', _batteryOk,
              () => AndroidPermissionManager.request(
                  kRequestIgnoreBatteryOptimizations)),
          const SizedBox(height: 12),
          _idFooter(m),
        ],
      ),
    );
  }

  Future<void> _confirmDisconnect(Client c) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: Text('לנתק את $kMorName?',
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700)),
          content: Text('$kMorName לא יוכל להמשיך לעזור עד שיתחבר שוב.',
              style: const TextStyle(fontSize: 18)),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('להמשיך', style: TextStyle(fontSize: 18))),
            TextButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text('לנתק',
                    style: TextStyle(fontSize: 18, color: kMorRed))),
          ],
        ),
      ),
    );
    if (ok == true) bind.cmCloseConnection(connId: c.id);
  }

  Widget _buildActive(ServerModel m, Client c) {
    final name = c.name.isEmpty ? kMorName : c.name;
    return morScaffold(
      child: Column(children: [
        Container(
          color: kMorGreen,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Row(children: [
            Container(
                width: 14,
                height: 14,
                decoration: const BoxDecoration(
                    color: Color(0xFF9BE3C1), shape: BoxShape.circle)),
            const SizedBox(width: 12),
            Expanded(
              child: Text('$name מחובר ועוזר לך עכשיו',
                  style: const TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w500,
                      color: Colors.white)),
            ),
          ]),
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(children: [
              morCard(
                padding:
                    const EdgeInsets.symmetric(vertical: 32, horizontal: 24),
                child: Column(children: [
                  morCircle(const Icon(Icons.visibility_outlined,
                      size: 50, color: kMorGreen)),
                  const SizedBox(height: 14),
                  Text('$name רואה את המסך שלך',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w700,
                          color: kMorInk)),
                  const SizedBox(height: 10),
                  Text(
                      'אפשר להמשיך להשתמש בטלפון כרגיל. כש$name יסיים, ההודעה הירוקה תיעלם.',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          fontSize: 19, height: 1.5, color: kMorMuted)),
                ]),
              ),
              const Spacer(),
              morBigButton('נתקי את $name',
                  icon: Icons.close,
                  outline: true,
                  color: kMorRed,
                  onPressed: () => _confirmDisconnect(c)),
            ]),
          ),
        ),
      ]),
    );
  }
}

void showMomLoginDialog(ServerModel model, Client client) {
  final name = client.name.isEmpty ? kMorName : client.name;
  final tag = getLoginDialogTag(client.id);
  Timer(const Duration(seconds: 30), () {
    if (model.clients.contains(client) && !client.authorized) {
      gFFI.dialogManager.dismissByTag(tag);
      model.sendLoginResponse(client, false);
    }
  });
  gFFI.dialogManager.show((setState, close, context) {
    void answer(bool yes) {
      model.sendLoginResponse(client, yes);
      close();
    }

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Dialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: 18),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 32, 22, 22),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            morCircle(
                Text(name.characters.first,
                    style: const TextStyle(
                        fontSize: 40,
                        fontWeight: FontWeight.w700,
                        color: Colors.white)),
                size: 88,
                color: kMorGreen),
            const SizedBox(height: 16),
            const Text('היי,', style: TextStyle(fontSize: 22, color: kMorMuted2)),
            const SizedBox(height: 6),
            Text('$name רוצה להיכנס לטלפון שלך',
                textAlign: TextAlign.center,
                style: const TextStyle(
                    fontSize: 30, fontWeight: FontWeight.w700, color: kMorInk)),
            const SizedBox(height: 12),
            const Text('כדי לעזור לך. הוא יראה את המסך ויוכל ללחוץ בשבילך.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 19, height: 1.5, color: kMorMuted)),
            const SizedBox(height: 22),
            morBigButton('כן, אשר',
                icon: Icons.check, height: 72, onPressed: () => answer(true)),
            const SizedBox(height: 12),
            morBigButton('לא עכשיו',
                outline: true,
                color: kMorMuted,
                height: 60,
                onPressed: () => answer(false)),
            const SizedBox(height: 14),
            const Text('אם לא תלחצי, הבקשה תתבטל לבד תוך 30 שניות',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 15, color: kMorMuted2)),
          ]),
        ),
      ),
    );
  }, tag: tag);
}
