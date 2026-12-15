import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const LoginoblastApp());
}

class LoginoblastApp extends StatelessWidget {
  const LoginoblastApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Loginoblast',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xff0c0c10),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xffed193d),
          brightness: Brightness.dark,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: const Color(0xff1a1a21),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xff36363f)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xff36363f)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xffff5869), width: 2),
          ),
        ),
      ),
      home: const LoginPage(),
    );
  }
}

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _user = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _registering = false;
  bool _showPassword = false;
  bool _busy = false;
  String? _message;

  @override
  void dispose() {
    _user.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final username = _user.text.trim();
    final email = _email.text.trim().toLowerCase();
    final password = _password.text;
    setState(() => _message = null);
    if (username.length < 3 || password.length < 6 || (_registering && !email.contains('@'))) {
      setState(() => _message = 'Confira os campos. A senha precisa ter pelo menos 6 caracteres.');
      return;
    }
    setState(() => _busy = true);
    final prefs = await SharedPreferences.getInstance();
    if (_registering) {
      await prefs.setString('login_user', username);
      await prefs.setString('login_email', email);
      await prefs.setString('login_password', password);
    } else {
      final saved = prefs.getString('login_user');
      final savedPassword = prefs.getString('login_password');
      if (saved == null || saved.toLowerCase() != username.toLowerCase() || savedPassword != password) {
        setState(() {
          _busy = false;
          _message = 'Dados incorretos. Crie uma conta de teste primeiro.';
        });
        return;
      }
    }
    await prefs.setString('login_session', username);
    if (!mounted) return;
    setState(() => _busy = false);
    Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => ProfilePage(username: username)));
  }

  Future<void> _guest() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('login_session', 'Player01');
    if (!mounted) return;
    Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const ProfilePage(username: 'Player01', guest: true)));
  }

  Future<void> _openPixelblast() async {
    final uri = Uri.parse('pixelblast://login');
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication) && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Instale o Pixelblast para abrir o jogo.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final wide = constraints.maxWidth > 760;
            return wide
                ? Row(children: [const Expanded(child: _BrandPanel()), Expanded(child: _FormPanel(child: _form()))])
                : Column(children: [const SizedBox(height: 124, child: _BrandPanel(compact: true)), Expanded(child: _FormPanel(child: _form()))]);
          },
        ),
      ),
    );
  }

  Widget _form() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 22),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 430),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          RichText(text: const TextSpan(style: TextStyle(fontSize: 34, fontWeight: FontWeight.w900, fontStyle: FontStyle.italic), children: [TextSpan(text: 'Login'), TextSpan(text: 'oblast', style: TextStyle(color: Color(0xffff5869)))])),
          const SizedBox(height: 34),
          Text(_registering ? 'Crie sua conta' : 'Boas-vindas!', style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          Text(_registering ? 'Escolha seu nome de jogador.' : 'Entre na sua conta FairfaxWorks Games.', style: const TextStyle(color: Color(0xffb4b3c0), fontSize: 17)),
          const SizedBox(height: 24),
          TextField(controller: _user, decoration: const InputDecoration(labelText: 'Usuário ou e-mail')),
          if (_registering) ...[
            const SizedBox(height: 14),
            TextField(controller: _email, keyboardType: TextInputType.emailAddress, decoration: const InputDecoration(labelText: 'E-mail de teste', hintText: 'jogador@example.com')),
          ],
          const SizedBox(height: 14),
          TextField(controller: _password, obscureText: !_showPassword, decoration: InputDecoration(labelText: 'Senha de teste', hintText: 'Mínimo de 6 caracteres', suffixIcon: TextButton(onPressed: () => setState(() => _showPassword = !_showPassword), child: Text(_showPassword ? 'Ocultar' : 'Mostrar')))),
          if (_message != null) Padding(padding: const EdgeInsets.only(top: 12), child: Text(_message!, style: const TextStyle(color: Color(0xffff909c)))),
          const SizedBox(height: 20),
          FilledButton(onPressed: _busy ? null : _submit, style: FilledButton.styleFrom(backgroundColor: const Color(0xffe8193e), padding: const EdgeInsets.symmetric(vertical: 17)), child: Text(_busy ? 'Aguarde...' : (_registering ? 'Criar conta' : 'Entrar  →'), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold))),
          if (!_registering) ...[
            const SizedBox(height: 10),
            OutlinedButton(onPressed: _guest, style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 17)), child: const Text('Explorar como visitante', style: TextStyle(fontWeight: FontWeight.bold))),
          ],
          const SizedBox(height: 18),
          TextButton(onPressed: () => setState(() { _registering = !_registering; _message = null; }), child: Text(_registering ? 'Já tem conta? Entrar' : 'Primeira vez? Criar conta', style: const TextStyle(color: Color(0xffff5869), fontSize: 16))),
          const SizedBox(height: 10),
          OutlinedButton.icon(onPressed: _openPixelblast, icon: const Icon(Icons.sports_esports_outlined), label: const Text('Abrir Pixelblast'), style: OutlinedButton.styleFrom(foregroundColor: const Color(0xff7be7e8))),
          const SizedBox(height: 24),
          const Divider(color: Color(0xff303038)),
          const SizedBox(height: 12),
          const Text('ALPHA 1.0.0  •  Use apenas dados fictícios.', style: TextStyle(color: Color(0xffb4b3c0))),
        ]),
      ),
    );
  }
}

class _FormPanel extends StatelessWidget {
  final Widget child;
  const _FormPanel({required this.child});
  @override
  Widget build(BuildContext context) => ColoredBox(color: const Color(0xff0c0c10), child: Center(child: child));
}

class _BrandPanel extends StatelessWidget {
  final bool compact;
  const _BrandPanel({this.compact = false});
  @override
  Widget build(BuildContext context) => Container(
        decoration: const BoxDecoration(gradient: RadialGradient(colors: [Color(0xffff6746), Color(0xffed193d), Color(0xff910323)], radius: 1.2)),
        child: Stack(children: [
          const Positioned(left: 28, top: 26, child: Text('FairfaxWorks Games', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900))),
          if (!compact) const Positioned(left: 28, bottom: 40, child: Text('Uma conta.\nDois launchers.', style: TextStyle(fontSize: 34, fontWeight: FontWeight.w900, height: .95))),
          Center(child: Icon(Icons.bolt, size: compact ? 56 : 170, color: Colors.white)),
        ]),
      );
}

class ProfilePage extends StatelessWidget {
  final String username;
  final bool guest;
  const ProfilePage({super.key, required this.username, this.guest = false});

  Future<void> _openGame(BuildContext context) async {
    final uri = Uri.parse('pixelblast://login?user=${Uri.encodeComponent(username)}');
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication) && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Pixelblast não está instalado ainda.')));
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Loginoblast'), backgroundColor: Colors.transparent),
        body: Center(child: Padding(padding: const EdgeInsets.all(24), child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          const CircleAvatar(radius: 44, backgroundColor: Color(0xffe8193e), child: Text('⚡', style: TextStyle(fontSize: 36))),
          const SizedBox(height: 18),
          Text(username, style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w800)),
          Text(guest ? 'Visitante' : 'Conta de teste', style: const TextStyle(color: Color(0xffb4b3c0))),
          const SizedBox(height: 30),
          FilledButton.icon(onPressed: () => _openGame(context), icon: const Icon(Icons.sports_esports), label: const Text('Abrir Pixelblast'), style: FilledButton.styleFrom(backgroundColor: const Color(0xffe8193e), padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16))),
          const SizedBox(height: 12),
          OutlinedButton(onPressed: () => Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const LoginPage())), child: const Text('Sair')),
        ]))),
      );
}
