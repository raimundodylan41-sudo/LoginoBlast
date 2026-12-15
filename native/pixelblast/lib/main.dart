import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:app_links/app_links.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations(const [DeviceOrientation.landscapeLeft, DeviceOrientation.landscapeRight]);
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  runApp(const PixelBlastApp());
}

class PixelBlastApp extends StatelessWidget {
  const PixelBlastApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'PixelBlast',
        theme: ThemeData.dark(useMaterial3: true).copyWith(colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xfff32648), brightness: Brightness.dark)),
        home: const PixelBlastRoot(),
      );
}

class PixelBlastRoot extends StatefulWidget {
  const PixelBlastRoot({super.key});
  @override
  State<PixelBlastRoot> createState() => _PixelBlastRootState();
}

class _PixelBlastRootState extends State<PixelBlastRoot> {
  final _appLinks = AppLinks();
  StreamSubscription<Uri>? _linkSubscription;
  String? _user;
  bool _menu = true;

  @override
  void initState() {
    super.initState();
    _restoreSession();
    _linkSubscription = _appLinks.uriLinkStream.listen(_handleUri);
    _appLinks.getInitialLink().then((uri) {
      if (uri != null) _handleUri(uri);
    }).catchError((_) {});
  }

  Future<void> _restoreSession() async {
    final prefs = await SharedPreferences.getInstance();
    final user = prefs.getString('pixelblast_user');
    if (mounted && user != null && user.isNotEmpty) setState(() => _user = user);
  }

  Future<void> _handleUri(Uri uri) async {
    if (uri.scheme != 'pixelblast') return;
    final user = uri.queryParameters['user'];
    if (user == null || user.isEmpty) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('pixelblast_user', user);
    if (mounted) setState(() { _user = user; _menu = true; });
  }

  @override
  void dispose() {
    _linkSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_user == null) return LoginGate(onOpenLogin: _openLogin);
    if (_menu) return MainMenu(user: _user!, onPlay: () => setState(() => _menu = false), onLogout: _logout);
    return GamePage(user: _user!, onMenu: () => setState(() => _menu = true));
  }

  Future<void> _logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('pixelblast_user');
    if (mounted) setState(() { _user = null; _menu = true; });
  }

  Future<void> _openLogin() async {
    final uri = Uri.parse('loginoblast://open?return_to=pixelblast');
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication) && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Instale o Loginoblast para entrar no Pixelblast.')));
    }
  }
}

class MainMenu extends StatelessWidget {
  final String user;
  final VoidCallback onPlay;
  final VoidCallback onLogout;
  const MainMenu({super.key, required this.user, required this.onPlay, required this.onLogout});

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: const Color(0xff08090d),
        body: SafeArea(child: Stack(children: [
          Positioned.fill(child: CustomPaint(painter: _MenuBackdropPainter())),
          Padding(padding: const EdgeInsets.symmetric(horizontal: 34, vertical: 24), child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Expanded(flex: 5, child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              const Text('FAIRFAXWORKS GAMES', style: TextStyle(color: Color(0xff7be7e8), fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 3)),
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Row(children: [Icon(Icons.bolt, color: Color(0xfff32648), size: 44), SizedBox(width: 8), Text('PIXELBLAST', style: TextStyle(fontSize: 43, fontWeight: FontWeight.w900, fontStyle: FontStyle.italic, letterSpacing: -3))]),
                const SizedBox(height: 7),
                const Text('ALPHA 1.0.0  //  QUARANTINE YARD', style: TextStyle(color: Color(0xffaeb2bc), fontSize: 11, letterSpacing: 2)),
                const SizedBox(height: 28),
                _MenuButton(label: 'JOGAR', icon: Icons.play_arrow, primary: true, onTap: onPlay),
                _MenuButton(label: 'PERSONAGENS', icon: Icons.people_outline, onTap: () => _info(context, 'Vex está pronto para entrar em campo.')),
                _MenuButton(label: 'TREINAMENTO', icon: Icons.sports_esports_outlined, onTap: () => _info(context, 'Use o joystick esquerdo para mover e o direito para mirar e atacar.')),
                _MenuButton(label: 'CONFIGURAÇÕES', icon: Icons.tune, onTap: () => _info(context, 'Controles móveis e tela cheia estão ativos.')),
              ]),
              Row(children: [const Icon(Icons.account_circle_outlined, color: Color(0xff7c8290), size: 18), const SizedBox(width: 8), Text('CONECTADO COMO ${user.toUpperCase()}', style: const TextStyle(color: Color(0xff7c8290), fontSize: 10, letterSpacing: 1.2)), const Spacer(), TextButton(onPressed: onLogout, child: const Text('SAIR', style: TextStyle(color: Color(0xffff5d4e), fontWeight: FontWeight.bold)))])
            ])),
            const SizedBox(width: 30),
            Expanded(flex: 4, child: Center(child: Container(padding: const EdgeInsets.all(22), decoration: BoxDecoration(color: const Color(0xcc10131b), border: Border.all(color: const Color(0xfff3264855)), boxShadow: const [BoxShadow(color: Color(0x55000000), blurRadius: 30, spreadRadius: 3)]), child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('ZONA 01', style: TextStyle(color: Color(0xffffcc66), fontWeight: FontWeight.bold, letterSpacing: 2)),
              const SizedBox(height: 10),
              const Text('QUARANTINE YARD', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900)),
              const SizedBox(height: 16),
              const Text('LOCAL MATCH  //  BOTS ONLINE', style: TextStyle(color: Color(0xff7be7e8), fontSize: 11, letterSpacing: 1.3)),
              const SizedBox(height: 20),
              Row(children: [Container(width: 9, height: 9, decoration: const BoxDecoration(color: Color(0xff39d98a), shape: BoxShape.circle)), const SizedBox(width: 8), const Text('5 ZUMBIS ATIVOS', style: TextStyle(color: Color(0xffb7bbc7)))]),
              const SizedBox(height: 8),
              const Text('VEX  //  COMBAT SYSTEM', style: TextStyle(color: Color(0xffb7bbc7))),
            ]))))
          ])),
        ])),
      );

  void _info(BuildContext context, String text) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text), behavior: SnackBarBehavior.floating));
}

class _MenuButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool primary;
  final VoidCallback onTap;
  const _MenuButton({required this.label, required this.icon, required this.onTap, this.primary = false});
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: SizedBox(
        width: 300,
        child: FilledButton.icon(
          onPressed: onTap,
          icon: Icon(icon),
          label: Align(alignment: Alignment.centerLeft, child: Text(label)),
          style: FilledButton.styleFrom(
            backgroundColor: primary ? const Color(0xfff32648) : const Color(0xff151923),
            foregroundColor: Colors.white,
            side: primary ? BorderSide.none : const BorderSide(color: Color(0xff343943)),
            padding: const EdgeInsets.symmetric(horizontal: 17, vertical: 16),
            textStyle: const TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1.1),
          ),
        ),
      ),
    );
  }
}

class _MenuBackdropPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final grid = Paint()..color = const Color(0x12ffffff)..strokeWidth = 1;
    for (double x = 0; x < size.width; x += 48) canvas.drawLine(Offset(x, 0), Offset(x, size.height), grid);
    for (double y = 0; y < size.height; y += 48) canvas.drawLine(Offset(0, y), Offset(size.width, y), grid);
    final glow = Paint()..shader = RadialGradient(colors: [const Color(0x55f32648), Colors.transparent]).createShader(Rect.fromCircle(center: Offset(size.width * .82, size.height * .35), radius: size.height * .7));
    canvas.drawCircle(Offset(size.width * .82, size.height * .35), size.height * .7, glow);
  }
  @override
  bool shouldRepaint(covariant _MenuBackdropPainter oldDelegate) => false;
}

class LoginGate extends StatelessWidget {
  final VoidCallback onOpenLogin;
  const LoginGate({super.key, required this.onOpenLogin});
  @override
  Widget build(BuildContext context) => Scaffold(
        body: Container(
          decoration: const BoxDecoration(gradient: LinearGradient(colors: [Color(0xff08090d), Color(0xff24101c)], begin: Alignment.topLeft, end: Alignment.bottomRight)),
          child: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 640), child: Padding(padding: const EdgeInsets.all(28), child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            const Icon(Icons.bolt, color: Color(0xfff32648), size: 70),
            const SizedBox(height: 10),
            const Text('PIXELBLAST', style: TextStyle(fontSize: 48, fontWeight: FontWeight.w900, fontStyle: FontStyle.italic, letterSpacing: -3)),
            const Text('ALPHA 1.0.0', style: TextStyle(color: Color(0xff7be7e8), letterSpacing: 4, fontWeight: FontWeight.bold)),
            const SizedBox(height: 30),
            const Text('Loginoblast necessário', style: TextStyle(color: Color(0xffff5d4e), fontSize: 26, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            const Text('Por favor, baixe o Loginoblast e faça o login. Depois toque em Abrir Pixelblast para entrar na arena.', textAlign: TextAlign.center, style: TextStyle(color: Color(0xffb7bbc7), fontSize: 16)),
            const SizedBox(height: 26),
            FilledButton.icon(onPressed: onOpenLogin, icon: const Icon(Icons.login), label: const Text('Abrir Loginoblast'), style: FilledButton.styleFrom(backgroundColor: const Color(0xfff32648), padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 17))),
          ])))),
        ),
      );
}

class Bot {
  double x;
  double hp = 40;
  bool dead = false;
  Bot(this.x);
}

class Bullet {
  double x;
  final double y;
  final double vx;
  double life = 1.2;
  Bullet(this.x, this.y, this.vx);
}

class GamePage extends StatefulWidget {
  final String user;
  final VoidCallback onMenu;
  const GamePage({super.key, required this.user, required this.onMenu});
  @override
  State<GamePage> createState() => _GamePageState();
}

class _GamePageState extends State<GamePage> {
  static const double worldWidth = 2400;
  static const double ground = 426;
  Timer? _timer;
  final _bots = <Bot>[Bot(650), Bot(930), Bot(1230), Bot(1580), Bot(1950)];
  final _bullets = <Bullet>[];
  double _playerX = 250;
  double _moveAxis = 0;
  double _aimAxis = 1;
  double _hp = 100;
  double _camera = 0;
  int _kills = 0;
  bool _shooting = false;
  final Map<String, Uint8List> _sprites = {};

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(milliseconds: 33), (_) => _tick(.033));
    _loadSprites();
  }

  Future<void> _loadSprites() async {
    const paths = {
      'vex_idle': 'assets/vex_idle.gif.b64',
      'vex_shoot': 'assets/vex_shoot.gif.b64',
      'zombie_idle': 'assets/zombie_idle.gif.b64',
      'zombie_run': 'assets/zombie_run.gif.b64',
    };
    for (final entry in paths.entries) {
      try {
        final encoded = await rootBundle.loadString(entry.value);
        _sprites[entry.key] = base64Decode(encoded.replaceAll(RegExp(r'\s'), ''));
      } catch (_) {}
    }
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _timer?.cancel();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    super.dispose();
  }

  void _tick(double dt) {
    if (!mounted) return;
    setState(() {
      _playerX = (_playerX + _moveAxis * 250 * dt).clamp(20, worldWidth - 110).toDouble();
      _camera += ((_playerX - 360).clamp(0, worldWidth - 960).toDouble() - _camera) * .1;
      for (final bot in _bots) {
        if (bot.dead) continue;
        final delta = _playerX - bot.x;
        if (delta.abs() > 76) bot.x += delta.sign * 52 * dt;
        if (delta.abs() < 82 && math.Random().nextDouble() < .014) _hp = math.max(0, _hp - 7);
      }
      for (final bullet in _bullets) {
        bullet.x += bullet.vx * dt;
        bullet.life -= dt;
        for (final bot in _bots) {
          if (!bot.dead && (bullet.x - bot.x).abs() < 52) {
            bot.hp -= 20;
            bullet.life = 0;
            if (bot.hp <= 0) {
              bot.dead = true;
              _kills++;
              Future.delayed(const Duration(seconds: 4), () {
                if (mounted) setState(() { bot.dead = false; bot.hp = 40; bot.x = (_playerX + 400).clamp(100, worldWidth - 100).toDouble(); });
              });
            }
          }
        }
      }
      _bullets.removeWhere((bullet) => bullet.life <= 0 || bullet.x < 0 || bullet.x > worldWidth);
    });
  }

  void _attack() {
    if (_shooting || _hp <= 0) return;
    _shooting = true;
    _bullets.add(Bullet(_playerX + (_aimAxis >= 0 ? 70 : 0), 335, (_aimAxis >= 0 ? 1 : -1) * 700));
    setState(() {});
    Future.delayed(const Duration(milliseconds: 250), () { if (mounted) setState(() => _shooting = false); });
  }

  void _resetMove() => setState(() => _moveAxis = 0);

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: const Color(0xff080a0e),
        body: LayoutBuilder(builder: (context, constraints) {
          final sx = constraints.maxWidth / 960;
          final sy = constraints.maxHeight / 540;
          return Stack(children: [
            CustomPaint(size: Size.infinite, painter: _ArenaPainter(camera: _camera, bots: _bots, bullets: _bullets)),
            for (final bot in _bots.where((bot) => !bot.dead)) _actor('zombie_${bot.x - _playerX > 110 ? 'run' : 'idle'}', (bot.x - _camera) * sx, 314 * sy, 66 * sx, 112 * sy),
            _actor(_shooting ? 'vex_shoot' : 'vex_idle', (_playerX - _camera) * sx, 290 * sy, 82 * sx, 136 * sy),
            Positioned(left: 16, top: 14, child: _hud()),
            Positioned(right: 16, top: 14, child: _topActions()),
            Positioned(left: 18, bottom: 18, child: _Joystick(label: 'MOVER', color: const Color(0xfff32648), onChanged: (axis) => setState(() => _moveAxis = axis), onEnd: _resetMove)),
            Positioned(right: 18, bottom: 18, child: _Joystick(label: 'MIRAR', color: const Color(0xffffcc66), onChanged: (axis) { setState(() => _aimAxis = axis == 0 ? _aimAxis : axis.sign); if (axis.abs() > .42) _attack(); }, onEnd: () {})),
            Positioned(bottom: 34, left: constraints.maxWidth / 2 - 32, child: GestureDetector(onTap: _attack, child: Container(width: 64, height: 64, decoration: BoxDecoration(color: const Color(0xfff32648), shape: BoxShape.circle, border: Border.all(color: Colors.white70, width: 2)), child: const Icon(Icons.flash_on, size: 30)))),
          ]);
        }),
      );

  Widget _actor(String sprite, double left, double top, double width, double height) => Positioned(left: left, top: top, width: width, height: height, child: _sprites[sprite] == null ? const ColoredBox(color: Color(0xff6bc46b)) : Image.memory(_sprites[sprite]!, fit: BoxFit.fill, gaplessPlayback: true));

  Widget _hud() => Container(padding: const EdgeInsets.fromLTRB(13, 10, 13, 9), decoration: BoxDecoration(color: const Color(0xdd080a0d), border: Border(left: BorderSide(color: const Color(0xfff32648), width: 4))), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('VEX // ${widget.user.toUpperCase()}', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14)),
        const SizedBox(height: 5),
        Row(children: [const Text('VIDA ', style: TextStyle(color: Color(0xff89909d), fontSize: 10)), SizedBox(width: 150, child: LinearProgressIndicator(value: _hp / 100, color: _hp > 35 ? const Color(0xff39d98a) : const Color(0xffff5d4e), backgroundColor: const Color(0xff252b36))), const SizedBox(width: 7), Text('${_hp.ceil()} / 100', style: const TextStyle(fontSize: 10))]),
        const SizedBox(height: 5),
        Text('PONTOS  ${_kills * 100}    ABATES  $_kills', style: const TextStyle(color: Color(0xff89909d), fontSize: 10)),
      ]));

  Widget _topActions() => Row(children: [Container(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8), color: const Color(0xdd080a0d), child: Text('ZUMBIS: ${_bots.where((bot) => !bot.dead).length} ATIVOS\nWAVE 01 // QUARANTINE YARD', textAlign: TextAlign.right, style: const TextStyle(fontSize: 10, color: Color(0xffffcc66), height: 1.5))), const SizedBox(width: 8), IconButton(onPressed: widget.onMenu, icon: const Icon(Icons.menu), color: Colors.white70, tooltip: 'Menu')]);
}

class _Joystick extends StatelessWidget {
  final String label;
  final Color color;
  final ValueChanged<double> onChanged;
  final VoidCallback onEnd;
  const _Joystick({required this.label, required this.color, required this.onChanged, required this.onEnd});
  @override
  Widget build(BuildContext context) => GestureDetector(
        onPanUpdate: (details) { onChanged(((details.localPosition.dx - 46).clamp(-34, 34) / 34).toDouble()); },
        onPanEnd: (_) => onEnd(),
        onPanCancel: onEnd,
        child: Container(width: 92, height: 92, decoration: BoxDecoration(color: const Color(0xcc080b12), shape: BoxShape.circle, border: Border.all(color: Colors.white54, width: 2)), child: Stack(alignment: Alignment.center, children: [
          Container(width: 56, height: 56, decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: Colors.white24))),
          Container(width: 34, height: 34, decoration: BoxDecoration(color: color, shape: BoxShape.circle, border: Border.all(color: Colors.white70, width: 2))),
          Positioned(bottom: -23, child: Text(label, style: const TextStyle(fontSize: 9, fontWeight: FontWeight.bold))),
        ])),
      );
}

class _ArenaPainter extends CustomPainter {
  final double camera;
  final List<Bot> bots;
  final List<Bullet> bullets;
  const _ArenaPainter({required this.camera, required this.bots, required this.bullets});
  @override
  void paint(Canvas canvas, Size size) {
    final sx = size.width / 960;
    final sy = size.height / 540;
    canvas.scale(sx, sy);
    final sky = Paint()..shader = ui.Gradient.linear(const Offset(0, 0), const Offset(0, 426), [const Color(0xff111832), const Color(0xff4b5365)]);
    canvas.drawRect(const Rect.fromLTWH(0, 0, 960, 540), sky);
    canvas.save();
    canvas.translate(-camera * .2, 0);
    final buildings = Paint()..color = const Color(0xff202538);
    for (var x = -100.0; x < 2700; x += 170) canvas.drawRect(Rect.fromLTWH(x, 426 - 100 - (x % 3) * 18, 135, 100 + (x % 3) * 18), buildings);
    canvas.restore();
    canvas.save();
    canvas.translate(-camera, 0);
    canvas.drawRect(const Rect.fromLTWH(0, 426, 2400, 114), Paint()..color = const Color(0xff303848));
    canvas.drawRect(const Rect.fromLTWH(0, 426, 2400, 7), Paint()..color = const Color(0xff697783));
    final detail = Paint()..color = const Color(0xff151a22);
    for (var x = 0.0; x < 2400; x += 180) canvas.drawRect(Rect.fromLTWH(x, 484, 110, 4), detail);
    final tower = Paint()..color = const Color(0xff151a22);
    canvas.drawRect(const Rect.fromLTWH(430, 261, 24, 165), tower);
    canvas.drawRect(const Rect.fromLTWH(440, 273, 4, 34), Paint()..color = const Color(0xffe6bd4e));
    for (final bullet in bullets) { canvas.drawRect(Rect.fromLTWH(bullet.x, bullet.y, 18, 4), Paint()..color = const Color(0xffffd166)); }
    canvas.restore();
  }
  @override
  bool shouldRepaint(covariant _ArenaPainter oldDelegate) => true;
}
