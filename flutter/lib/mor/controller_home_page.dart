import 'dart:async';

import 'package:flutter/material.dart';

import '../common.dart';
import '../common/formatter/id_formatter.dart';
import '../models/platform_model.dart';
import 'mor_config.dart';

const _kMomIdKey = 'mor-mom-id';

class ControllerHomePage extends StatefulWidget {
  const ControllerHomePage({Key? key}) : super(key: key);

  @override
  State<ControllerHomePage> createState() => _ControllerHomePageState();
}

class _ControllerHomePageState extends State<ControllerHomePage> {
  String _momId = '';
  String _myId = '';
  bool _editing = false;
  final _idController = TextEditingController();
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _momId = bind.mainGetLocalOption(key: _kMomIdKey);
    _editing = _momId.isEmpty;
    _loadMyId();
    _timer = Timer.periodic(const Duration(seconds: 2), (_) => _loadMyId());
  }

  @override
  void dispose() {
    _timer?.cancel();
    _idController.dispose();
    super.dispose();
  }

  Future<void> _loadMyId() async {
    final id = await bind.mainGetMyId();
    if (mounted && id != _myId) setState(() => _myId = id);
  }

  Future<void> _saveMomId() async {
    final id = _idController.text.replaceAll(RegExp(r'\s'), '');
    if (id.isEmpty) return;
    await bind.mainSetLocalOption(key: _kMomIdKey, value: id);
    setState(() {
      _momId = id;
      _editing = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return morScaffold(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(22, 24, 22, 24),
        children: _editing ? _setup() : _home(),
      ),
    );
  }

  List<Widget> _setup() {
    return [
      Text('שלום $kMorName',
          style: const TextStyle(
              fontSize: 26, fontWeight: FontWeight.w700, color: kMorInk)),
      const SizedBox(height: 18),
      morCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('הקוד של הטלפון של $kMomName',
              style: const TextStyle(
                  fontSize: 20, fontWeight: FontWeight.w700, color: kMorInk)),
          const SizedBox(height: 6),
          Text('מופיע בתחתית המסך באפליקציה "עזרה מ$kMorName" אצל $kMomName',
              style: const TextStyle(fontSize: 16, color: kMorMuted2)),
          const SizedBox(height: 14),
          TextField(
            controller: _idController,
            keyboardType: TextInputType.number,
            textDirection: TextDirection.ltr,
            style: const TextStyle(fontSize: 22, letterSpacing: 2),
            decoration: InputDecoration(
              hintText: '123 456 789',
              border:
                  OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
            ),
          ),
          const SizedBox(height: 16),
          morBigButton('שמור', onPressed: _saveMomId, height: 60),
        ]),
      ),
      const SizedBox(height: 18),
      _myIdCard(),
    ];
  }

  Widget _myIdCard() {
    return morCard(
      padding: const EdgeInsets.all(18),
      child: Row(children: [
        const Icon(Icons.badge_outlined, color: Color(0xFF2F4F9E)),
        const SizedBox(width: 12),
        Expanded(
          child: Text('הקוד שלך: ${_myId.isEmpty ? '...' : formatID(_myId)}',
              style: const TextStyle(fontSize: 17, color: kMorMuted)),
        ),
      ]),
    );
  }

  List<Widget> _home() {
    return [
      Row(children: [
        Expanded(
          child: Text('שלום $kMorName',
              style: const TextStyle(
                  fontSize: 26, fontWeight: FontWeight.w700, color: kMorInk)),
        ),
        IconButton(
          tooltip: 'שינוי הקוד של $kMomName',
          onPressed: () => setState(() {
            _idController.text = _momId;
            _editing = true;
          }),
          icon: const Icon(Icons.edit_outlined, color: kMorMuted),
        ),
      ]),
      const SizedBox(height: 18),
      morCard(
        padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 22),
        child: Column(children: [
          morCircle(Text(kMomName.characters.first,
              style: const TextStyle(
                  fontSize: 40, fontWeight: FontWeight.w700, color: kMorGreen))),
          const SizedBox(height: 12),
          Text(kMomName,
              style: const TextStyle(
                  fontSize: 26, fontWeight: FontWeight.w700, color: kMorInk)),
          const SizedBox(height: 6),
          Text(formatID(_momId),
              textDirection: TextDirection.ltr,
              style: const TextStyle(fontSize: 16, color: kMorMuted2)),
        ]),
      ),
      const SizedBox(height: 18),
      morBigButton('התחבר לטלפון של $kMomName',
          icon: Icons.smartphone,
          height: 72,
          onPressed: () => connect(context, _momId)),
      const SizedBox(height: 12),
      morBigButton('שלח קובץ ל$kMomName',
          icon: Icons.upload_file,
          outline: true,
          color: const Color(0xFF2F4F9E),
          height: 64,
          onPressed: () => connect(context, _momId, isFileTransfer: true)),
      const SizedBox(height: 18),
      _myIdCard(),
    ];
  }
}
