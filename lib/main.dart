import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import 'services/app_startup.dart';
import 'services/vpn_service.dart';
import 'services/vpn_share_service.dart';

const _navy = Color(0xFF0A0E27);
const _panel = Color(0xFF141A3D);
const _blue = Color(0xFF00B4D8);
const _muted = Color(0xFFAAB2D0);
const _green = Color(0xFF00D68F);
const _orange = Color(0xFFFFB547);
const _purple = Color(0xFF6C5CE7);
const _red = Color(0xFFFF5B68);

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const VpnTiMbiApp());
}

class VpnTiMbiApp extends StatefulWidget {
  const VpnTiMbiApp({super.key, this.initialData, this.connectionHandler});

  /// Utilisé par les tests pour ne pas appeler Firebase sur Internet.
  final StartupData? initialData;
  final Future<VpnConnectionStatus> Function(String hwid)? connectionHandler;

  @override
  State<VpnTiMbiApp> createState() => _VpnTiMbiAppState();
}

class _VpnTiMbiAppState extends State<VpnTiMbiApp> {
  late Future<String> _hwidFuture;
  bool _firebaseConnected = false;
  bool _firebasePending = false;
  int _firebaseAttempt = 0;
  Timer? _firebaseRetryTimer;

  @override
  void initState() {
    super.initState();
    if (widget.initialData != null) {
      _hwidFuture = Future.value(widget.initialData!.hwid);
      _firebaseConnected = widget.initialData!.firebaseConnected;
    } else {
      _hwidFuture = readLocalHwid();
      _startFirebaseCheck();
    }
  }

  void _startFirebaseCheck() {
    _firebaseRetryTimer?.cancel();
    final attempt = ++_firebaseAttempt;
    if (attempt > 1 && mounted) {
      setState(() {
        _firebasePending = true;
        _firebaseConnected = false;
      });
    } else {
      _firebasePending = true;
      _firebaseConnected = false;
    }
    initializeFirebaseSession().then((uid) {
      if (!mounted || attempt != _firebaseAttempt) return;
      setState(() {
        _firebaseConnected = uid != null;
        _firebasePending = false;
      });
      if (uid == null) {
        _scheduleFirebaseRetry();
      } else {
        _firebaseRetryTimer?.cancel();
      }
    }).catchError((Object _) {
      if (!mounted || attempt != _firebaseAttempt) return;
      setState(() {
        _firebaseConnected = false;
        _firebasePending = false;
      });
      _scheduleFirebaseRetry();
    });
    Future<void>.delayed(const Duration(seconds: 15), () {
      if (!mounted || attempt != _firebaseAttempt || !_firebasePending) return;
      setState(() => _firebasePending = false);
      _scheduleFirebaseRetry();
    });
  }

  void _scheduleFirebaseRetry() {
    _firebaseRetryTimer?.cancel();
    _firebaseRetryTimer = Timer(const Duration(seconds: 30), () {
      if (mounted && !_firebaseConnected) _startFirebaseCheck();
    });
  }

  @override
  void dispose() {
    _firebaseRetryTimer?.cancel();
    super.dispose();
  }

  void _retryHwid() {
    setState(() => _hwidFuture = readLocalHwid());
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'VPN TI MBI',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          brightness: Brightness.dark,
          scaffoldBackgroundColor: _navy,
          colorScheme: ColorScheme.fromSeed(seedColor: _purple, brightness: Brightness.dark),
          filledButtonTheme: FilledButtonThemeData(
            style: FilledButton.styleFrom(
              backgroundColor: _purple,
              foregroundColor: Colors.white,
              disabledBackgroundColor: _purple.withValues(alpha: .48),
              disabledForegroundColor: Colors.white,
            ),
          ),
        ),
        home: FutureBuilder<String>(
          future: _hwidFuture,
          builder: (context, snapshot) {
            if (snapshot.hasError) return _HwidErrorScreen(onRetry: _retryHwid);
            if (!snapshot.hasData) return const _HwidLoadingScreen();
            return _UserGate(
              hwid: snapshot.data!,
              firebaseConnected: _firebaseConnected,
              firebasePending: _firebasePending,
              onRetryFirebase: _startFirebaseCheck,
              connectionHandler: widget.connectionHandler,
            );
          },
        ),
      );
}

class _HwidLoadingScreen extends StatelessWidget {
  const _HwidLoadingScreen();

  @override
  Widget build(BuildContext context) => const Scaffold(
        body: SafeArea(
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.shield_rounded, color: _blue, size: 48),
                SizedBox(height: 16),
                CircularProgressIndicator(),
                SizedBox(height: 12),
                Text('Préparation de ton identifiant…'),
              ],
            ),
          ),
        ),
      );
}

class _HwidErrorScreen extends StatelessWidget {
  const _HwidErrorScreen({required this.onRetry});
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.error_outline, color: _red, size: 48),
                  const SizedBox(height: 16),
                  const Text('Identifiant indisponible', style: TextStyle(fontSize: 21, fontWeight: FontWeight.w900)),
                  const SizedBox(height: 10),
                  const Text(
                    'Android ne peut pas lire le HWID de ce téléphone. Aucun identifiant de remplacement ne sera fabriqué. Réessaie.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: _muted, height: 1.5),
                  ),
                  const SizedBox(height: 20),
                  FilledButton.icon(onPressed: onRetry, icon: const Icon(Icons.refresh), label: const Text('Réessayer')),
                ],
              ),
            ),
          ),
        ),
      );
}

class _UserGate extends StatefulWidget {
  const _UserGate({
    required this.hwid,
    required this.firebaseConnected,
    required this.firebasePending,
    required this.onRetryFirebase,
    this.connectionHandler,
  });

  final String hwid;
  final bool firebaseConnected;
  final bool firebasePending;
  final VoidCallback onRetryFirebase;
  final Future<VpnConnectionStatus> Function(String hwid)? connectionHandler;

  @override
  State<_UserGate> createState() => _UserGateState();
}

class _UserGateState extends State<_UserGate> {
  bool _loading = true;
  bool _rulesAccepted = false;
  bool _onboardingDone = false;
  bool _activationSeen = false;
  int _step = 0;
  String _name = '';
  String _promo = '';

  @override
  void initState() {
    super.initState();
    _loadLocalProgress();
  }

  Future<void> _loadLocalProgress() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _rulesAccepted = prefs.getBool('rules_user_v1') ?? false;
      _onboardingDone = prefs.getBool('user_onboarding_done_v1') ?? false;
      _activationSeen = prefs.getBool('user_activation_seen_v1') ?? false;
      _step = prefs.getInt('user_onboarding_step_v1') ?? 0;
      _name = prefs.getString('user_name_local') ?? '';
      _promo = prefs.getString('user_promo_local') ?? '';
      _loading = false;
    });
  }

  Future<void> _acceptRules() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('rules_user_v1', true);
    if (mounted) setState(() => _rulesAccepted = true);
  }

  Future<void> _saveStep(int step) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('user_onboarding_step_v1', step);
    if (mounted) setState(() => _step = step);
  }

  Future<void> _finishOnboarding(String name, String promo) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_name_local', name.trim());
    await prefs.setString('user_promo_local', promo.trim());
    await prefs.setBool('user_onboarding_done_v1', true);
    await prefs.setBool('user_activation_seen_v1', false);
    if (mounted) {
      setState(() {
        _name = name.trim();
        _promo = promo.trim();
        _onboardingDone = true;
        _activationSeen = false;
      });
    }
  }

  Future<void> _enterHome() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('user_activation_seen_v1', true);
    if (mounted) setState(() => _activationSeen = true);
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const _HwidLoadingScreen();
    if (!_rulesAccepted) return RulesScreen(onAccept: _acceptRules);
    if (!_onboardingDone) {
      return OnboardingScreen(
        hwid: widget.hwid,
        initialStep: _step,
        initialName: _name,
        initialPromo: _promo,
        onStepChanged: _saveStep,
        onFinish: _finishOnboarding,
      );
    }
    if (!_activationSeen) {
      return ActivationScreen(
        hwid: widget.hwid,
        firebaseConnected: widget.firebaseConnected,
        firebasePending: widget.firebasePending,
        onRetry: widget.onRetryFirebase,
        onContinue: _enterHome,
      );
    }
    return UserHome(
      hwid: widget.hwid,
      name: _name,
      promo: _promo,
      firebaseConnected: widget.firebaseConnected,
      connectionHandler: widget.connectionHandler,
    );
  }
}

class RulesScreen extends StatelessWidget {
  const RulesScreen({required this.onAccept, super.key});

  final VoidCallback onAccept;

  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(22),
            children: [
              const SizedBox(height: 18),
              const Icon(Icons.shield_rounded, color: _blue, size: 48),
              const SizedBox(height: 18),
              const Text('VPN TI MBI',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900)),
              const SizedBox(height: 8),
              const Text('Règles d’utilisation',
                  style: TextStyle(fontSize: 21, fontWeight: FontWeight.w800)),
              const SizedBox(height: 14),
              const _RuleTile(
                title: 'Torrent interdit',
                detail:
                    'Le téléchargement et le partage par BitTorrent / Torrent sont interdits.',
              ),
              const _RuleTile(
                title: 'Respect des droits',
                detail:
                    'Ne partage pas de contenus protégés sans autorisation.',
              ),
              const _RuleTile(
                title: 'En cas de non-respect',
                detail:
                    'Le compte peut être suspendu après vérification et selon les règles applicables.',
              ),
              const SizedBox(height: 14),
              const _Notice(
                text:
                    'Ton accord est conservé sur ce téléphone pour le moment.',
                color: _orange,
              ),
              const SizedBox(height: 18),
              SizedBox(
                height: 52,
                child: FilledButton(
                  onPressed: onAccept,
                  child: const Text('J’accepte'),
                ),
              ),
            ],
          ),
        ),
      );
}

class _RuleTile extends StatelessWidget {
  const _RuleTile({required this.title, required this.detail});

  final String title;
  final String detail;

  @override
  Widget build(BuildContext context) => Card(
        color: _panel,
        margin: const EdgeInsets.only(bottom: 11),
        child: ListTile(
          leading: const Icon(Icons.verified_user_outlined, color: _blue),
          title: Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
          subtitle: Text(detail,
              style: const TextStyle(color: _muted, height: 1.4)),
        ),
      );
}

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({
    required this.hwid,
    required this.initialStep,
    required this.initialName,
    required this.initialPromo,
    required this.onStepChanged,
    required this.onFinish,
    super.key,
  });

  final String hwid;
  final int initialStep;
  final String initialName;
  final String initialPromo;
  final Future<void> Function(int step) onStepChanged;
  final Future<void> Function(String name, String promo) onFinish;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  late int _step;
  late final TextEditingController _nameController;
  late final TextEditingController _promoController;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _step = widget.initialStep.clamp(0, 3).toInt();
    _nameController = TextEditingController(text: widget.initialName);
    _promoController = TextEditingController(text: widget.initialPromo);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _promoController.dispose();
    super.dispose();
  }

  Future<void> _goTo(int step) async {
    setState(() => _step = step);
    await widget.onStepChanged(step);
  }

  Future<void> _next() async {
    if (_step < 3) {
      await _goTo(_step + 1);
      return;
    }
    final name = _nameController.text.trim();
    if (name.isEmpty) return;
    setState(() => _saving = true);
    await widget.onFinish(name, _promoController.text);
  }

  Future<void> _copyHwid() async {
    await Clipboard.setData(ClipboardData(text: widget.hwid));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('HWID copié.')));
  }

  Future<void> _shareHwid() async {
    await SharePlus.instance.share(ShareParams(
      title: 'Mon identifiant VPN TI MBI',
      text: 'Bonjour, voici mon HWID VPN TI MBI :\n${widget.hwid}',
    ));
  }

  @override
  Widget build(BuildContext context) {
    const titles = [
      'Bienvenue sur VPN TI MBI',
      'Activer ton compte',
      'Connexion protégée',
      'Ton nom',
    ];
    const descriptions = [
      'Ton téléphone reçoit un numéro unique appelé HWID. Ce numéro permet à ton revendeur de retrouver ton compte.',
      'Copie ton HWID et envoie-le à ton revendeur pour charger tes Go.',
      'Tu pourras activer la protection après que ton revendeur aura préparé ton accès.',
      'Indique ton nom. Le code promo est facultatif.',
    ];

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
          children: [
            Row(
              children: [
                const Icon(Icons.shield_rounded, color: _blue, size: 32),
                const SizedBox(width: 9),
                const Expanded(child: Text('VPN TI MBI', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w900))),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List<Widget>.generate(4, (index) {
                final selected = index == _step;
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  width: selected ? 25 : 8,
                  height: 8,
                  margin: const EdgeInsets.symmetric(horizontal: 5),
                  decoration: BoxDecoration(
                    color: selected ? _purple : const Color(0xFF41496F),
                    borderRadius: BorderRadius.circular(20),
                  ),
                );
              }),
            ),
            const SizedBox(height: 18),
            Text('ÉTAPE ${_step + 1} SUR 4',
                style: const TextStyle(color: _blue, fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 1.2)),
            const SizedBox(height: 10),
            Text(titles[_step], style: const TextStyle(fontSize: 25, fontWeight: FontWeight.w900)),
            const SizedBox(height: 10),
            Text(descriptions[_step], style: const TextStyle(color: _muted, height: 1.55, fontSize: 14)),
            const SizedBox(height: 16),
            if (_step == 0)
              const _FeatureCard(
                icon: Icons.fingerprint_rounded,
                title: 'Ton identifiant unique',
                detail: 'Le HWID est calculé par Android. Il ne s’agit pas de ton numéro IMEI.',
              ),
            if (_step == 1) ...[
              _HwidCard(hwid: widget.hwid),
              const SizedBox(height: 12),
              Row(children: [
                Expanded(child: OutlinedButton.icon(onPressed: _copyHwid, icon: const Icon(Icons.copy_rounded), label: const Text('Copier'))),
                const SizedBox(width: 10),
                Expanded(child: FilledButton.icon(onPressed: _shareHwid, icon: const Icon(Icons.share_rounded), label: const Text('Partager'))),
              ]),
              const SizedBox(height: 10),
              const _Notice(text: 'Envoie ce HWID uniquement à ton revendeur. Ne le publie pas dans un groupe public.', color: _orange),
            ],
            if (_step == 2)
              const _FeatureCard(
                icon: Icons.lock_rounded,
                title: 'Protection de ta connexion',
                detail: 'Ta connexion sera protégée pour mieux préserver tes échanges.',
              ),
            if (_step == 3) ...[
              TextField(
                key: const ValueKey('clientNameField'),
                controller: _nameController,
                onChanged: (_) => setState(() {}),
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(labelText: 'Votre nom', hintText: 'Exemple : Mathias', prefixIcon: Icon(Icons.person_outline), border: OutlineInputBorder()),
              ),
              const SizedBox(height: 13),
              TextField(
                key: const ValueKey('promoCodeField'),
                controller: _promoController,
                textCapitalization: TextCapitalization.characters,
                decoration: const InputDecoration(labelText: 'Code promo (facultatif)', hintText: 'Tu peux laisser vide', prefixIcon: Icon(Icons.card_giftcard_outlined), border: OutlineInputBorder()),
              ),
              const SizedBox(height: 12),
              const _Notice(
                text: 'Le code promo est facultatif. Aucun avantage n’est garanti.',
                color: _orange,
              ),
            ],
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 6, 20, 10),
          child: Row(children: [
            if (_step > 0) ...[
              TextButton(onPressed: _saving ? null : () => _goTo(_step - 1), child: const Text('Retour')),
              const SizedBox(width: 8),
            ],
            Expanded(child: SizedBox(
              height: 52,
              child: FilledButton(
                onPressed: _saving || (_step == 3 && _nameController.text.trim().isEmpty) ? null : _next,
                child: Text(_step == 3 ? 'Commencer' : 'Suivant', style: const TextStyle(fontWeight: FontWeight.w900)),
              ),
            )),
          ]),
        ),
      ),
    );
  }
}

class ActivationScreen extends StatelessWidget {
  const ActivationScreen({
    required this.hwid,
    required this.onContinue,
    this.status = ActivationStatus.pending,
    this.firebaseConnected = false,
    this.firebasePending = false,
    this.onRetry,
    super.key,
  });

  final String hwid;
  final ActivationStatus status;
  final bool firebaseConnected;
  final bool firebasePending;
  final VoidCallback onContinue;
  final VoidCallback? onRetry;

  Color get _statusColor => switch (status) {
        ActivationStatus.pending => _orange,
        ActivationStatus.active => _green,
        ActivationStatus.suspended => _red,
      };
  String get _statusTitle => switch (status) {
        ActivationStatus.pending => 'En attente',
        ActivationStatus.active => 'Compte actif',
        ActivationStatus.suspended => 'Compte suspendu',
      };
  String get _statusMessage => switch (status) {
        ActivationStatus.pending => 'Ton compte attend encore l’activation par ton revendeur.',
        ActivationStatus.active => 'Ton compte est actif. Tu peux utiliser ton accès selon les Go disponibles et sa date de validité.',
        ActivationStatus.suspended => 'Ton compte est suspendu. Contacte ton revendeur pour obtenir de l’aide.',
      };
  IconData get _statusIcon => switch (status) {
        ActivationStatus.pending => Icons.hourglass_top_rounded,
        ActivationStatus.active => Icons.check_circle_rounded,
        ActivationStatus.suspended => Icons.block_rounded,
      };

  Future<void> _copy(BuildContext context) async {
    await Clipboard.setData(ClipboardData(text: hwid));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('HWID copié.')));
  }

  Future<void> _share() async {
    await SharePlus.instance.share(ShareParams(
      title: 'Mon identifiant VPN TI MBI',
      text: 'Bonjour, voici mon HWID VPN TI MBI :\n$hwid',
    ));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 28),
            children: [
              const Icon(Icons.shield_rounded, color: _blue, size: 38),
              const SizedBox(height: 12),
              const Text('Activation de ton compte', textAlign: TextAlign.center, style: TextStyle(fontSize: 23, fontWeight: FontWeight.w900)),
              const SizedBox(height: 20),
              _HwidCard(hwid: hwid),
              const SizedBox(height: 10),
              Row(children: [
                Expanded(child: OutlinedButton.icon(onPressed: () => _copy(context), icon: const Icon(Icons.copy_rounded), label: const Text('Copier'))),
                const SizedBox(width: 10),
                Expanded(child: FilledButton.icon(onPressed: _share, icon: const Icon(Icons.share_rounded), label: const Text('Partager'))),
              ]),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: _statusColor.withValues(alpha: .10),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: _statusColor.withValues(alpha: .45)),
                ),
                child: Column(children: [
                  Icon(_statusIcon, color: _statusColor, size: 42),
                  const SizedBox(height: 10),
                  Text(_statusTitle, style: TextStyle(color: _statusColor, fontSize: 19, fontWeight: FontWeight.w900)),
                  const SizedBox(height: 7),
                  Text(_statusMessage, textAlign: TextAlign.center, style: const TextStyle(color: _muted, height: 1.5)),
                ]),
              ),
              if (status == ActivationStatus.pending) ...[
                const SizedBox(height: 12),
                _Notice(
                  text: firebaseConnected
                      ? 'Ton compte est prêt. Envoie ton HWID à ton revendeur pour recevoir tes Go.'
                      : firebasePending
                          ? 'Vérification Internet en cours. Tu peux continuer ; ton HWID reste disponible.'
                          : 'Le service ne répond pas pour le moment. Ton HWID reste disponible et tu peux réessayer.',
                  color: _orange,
                ),
              ],
              const SizedBox(height: 18),
              _card(const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Si l’activation tarde', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900)),
                  SizedBox(height: 12),
                  _HelpLine(number: '1', text: 'Active tes données mobiles ou connecte-toi au Wi-Fi.'),
                  _HelpLine(number: '2', text: 'L’application réessaie toute seule. Tu peux aussi appuyer sur Réessayer.'),
                  _HelpLine(number: '3', text: 'Besoin d’aide ? Copie ton HWID et envoie-le à ton revendeur.'),
                ],
              )),
              const SizedBox(height: 18),
              if (onRetry != null) OutlinedButton.icon(onPressed: onRetry, icon: const Icon(Icons.refresh_rounded), label: const Text('Réessayer')),
              const SizedBox(height: 12),
              const Text('La connexion sera disponible après activation par ton revendeur.',
                  textAlign: TextAlign.center, style: TextStyle(color: _muted, fontSize: 11, height: 1.4)),
            ],
          ),
        ),
        bottomNavigationBar: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
            child: SizedBox(
              height: 52,
              child: FilledButton(onPressed: onContinue, child: const Text('Aller à l’accueil')),
            ),
          ),
        ),
      );
}
enum ActivationStatus { pending, active, suspended }

class _HelpLine extends StatelessWidget {
  const _HelpLine({required this.number, required this.text});
  final String number;
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(width: 23, height: 23, alignment: Alignment.center,
              decoration: const BoxDecoration(color: _purple, shape: BoxShape.circle),
              child: Text(number, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w900))),
          const SizedBox(width: 10),
          Expanded(child: Text(text, style: const TextStyle(color: _muted, height: 1.4))),
        ]),
      );
}

class _FeatureCard extends StatelessWidget {
  const _FeatureCard({required this.icon, required this.title, required this.detail});
  final IconData icon;
  final String title;
  final String detail;

  @override
  Widget build(BuildContext context) => _card(Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(icon, color: _blue, size: 30),
        const SizedBox(width: 13),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
          const SizedBox(height: 7),
          Text(detail, style: const TextStyle(color: _muted, height: 1.5)),
        ])),
      ]));
}

Widget _card(Widget child) => Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: _panel, borderRadius: BorderRadius.circular(19), border: Border.all(color: const Color(0xFF30385F))),
      child: child,
    );

class _HwidCard extends StatelessWidget {
  const _HwidCard({required this.hwid});

  final String hwid;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(17),
        decoration: BoxDecoration(
          color: _panel,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFF29466C)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('TON HWID',
                style: TextStyle(
                    color: _muted,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1)),
            const SizedBox(height: 10),
            SelectableText(
              hwid,
              style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFFB9C5FF)),
            ),
          ],
        ),
      );
}

class _Notice extends StatelessWidget {
  const _Notice({required this.text, required this.color});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          color: color.withValues(alpha: .09),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withValues(alpha: .25)),
        ),
        child: Text(text,
            style: TextStyle(color: color, fontSize: 11, height: 1.5)),
      );
}

class UserHome extends StatefulWidget {
  const UserHome({
    required this.hwid,
    required this.name,
    required this.promo,
    this.firebaseConnected = true,
    this.connectionHandler,
    super.key,
  });

  final String hwid;
  final String name;
  final String promo;
  final bool firebaseConnected;
  final Future<VpnConnectionStatus> Function(String hwid)? connectionHandler;

  @override
  State<UserHome> createState() => _UserHomeState();
}

class _UserHomeState extends State<UserHome> {
  static const MethodChannel _identityChannel = MethodChannel('vpn_ti_mbi/device_identity');
  String _installedAppVersion = 'Lecture…';
  int _tab = 0;
  VpnConnectionStatus _vpnStatus = const VpnConnectionStatus.disconnected();
  double _dragOffset = 0;
  bool get _vpnConnected => _vpnStatus.state == VpnConnectionState.protected;

  @override
  void initState() {
    super.initState();
    _loadInstalledAppVersion();
    VpnService.instance.getStatus().then((status) {
      if (mounted) {
        setState(() => _vpnStatus = status);
      }
    });
  }

  Future<void> _loadInstalledAppVersion() async {
    try {
      final version = await _identityChannel.invokeMethod<String>('getAppVersion');
      if (mounted) {
        setState(() => _installedAppVersion =
            version == null || version.isEmpty ? 'Indisponible' : version);
      }
    } on PlatformException {
      if (mounted) setState(() => _installedAppVersion = 'Indisponible');
    } on MissingPluginException {
      if (mounted) setState(() => _installedAppVersion = 'Indisponible');
    }
  }

  Future<void> _toggleVpn() async {
    if (_vpnStatus.state == VpnConnectionState.connecting) return;
    final shouldDisconnect = _vpnConnected;
    setState(() => _vpnStatus = const VpnConnectionStatus.connecting());
    final status = shouldDisconnect
        ? await VpnService.instance.disconnect()
        : await (widget.connectionHandler?.call(widget.hwid) ?? VpnService.instance.connectFromBackend(hwid: widget.hwid));
    if (!mounted) return;
    setState(() => _vpnStatus = status);
    if (status.state == VpnConnectionState.error && status.message.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(status.message)));
    }
  }

  void _onVpnDragUpdate(DragUpdateDetails details) {
    setState(() => _dragOffset = (_dragOffset + details.delta.dx).clamp(-64.0, 64.0).toDouble());
  }

  void _onVpnDragEnd(DragEndDetails details) {
    final shouldToggle = _vpnConnected
        ? _dragOffset < -36 || details.velocity.pixelsPerSecond.dx < -500
        : _dragOffset > 36 || details.velocity.pixelsPerSecond.dx > 500;
    setState(() => _dragOffset = 0);
    if (shouldToggle) _toggleVpn();
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      _homeTab(),
      _accountTab(),
      _shareTab(),
      _logsTab(),
      _settingsTab(),
    ];
    return Scaffold(
      body: Container(decoration: const BoxDecoration(gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF35246A), Color(0xFF171D49), Color(0xFF08152F)], stops: [0, .48, 1])), child: SafeArea(child: IndexedStack(index: _tab, children: pages))),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(12, 0, 12, 10),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 7),
          decoration: BoxDecoration(color: const Color(0xFF111A3D).withValues(alpha: .97), borderRadius: BorderRadius.circular(30),
            border: Border.all(color: const Color(0xFF303B70)),
            boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: .22), blurRadius: 16, offset: const Offset(0, 5))]),
          child: Row(children: List<Widget>.generate(5, (index) {
            const icons = [Icons.home_rounded, Icons.person_rounded, Icons.share_rounded, Icons.receipt_long_rounded, Icons.settings_rounded];
            const labels = ['Accueil', 'Compte', 'Partage', 'Logs', 'Réglages'];
            final selected = _tab == index;
            return Expanded(child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: InkWell(
                key: ValueKey('homeTabItem$index'),
                borderRadius: BorderRadius.circular(18),
                onTap: () => setState(() => _tab = index),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  decoration: BoxDecoration(color: selected ? const Color(0xFF5146B8) : Colors.transparent, borderRadius: BorderRadius.circular(22), border: selected ? Border.all(color: const Color(0xFF8174FF), width: 1.5) : null),
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    Icon(icons[index], color: selected ? Colors.white : _muted, size: 23),
                    const SizedBox(height: 4),
                    Text(labels[index], maxLines: 1, style: TextStyle(color: selected ? Colors.white : _muted, fontSize: 10, fontWeight: selected ? FontWeight.w900 : FontWeight.w600)),
                  ]),
                ),
              ),
            ));
          })),
        ),
      ),
    );
  }

  Widget _header(String subtitle) => Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [_purple, _blue]),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(Icons.shield_rounded, color: Colors.white, size: 25),
          ),
          const SizedBox(width: 10),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('VPN TI MBI', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
            Text(subtitle, style: const TextStyle(color: _muted, fontSize: 11)),
          ])),
          IconButton(
            tooltip: 'Notifications',
            onPressed: () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Aucune notification pour le moment.'))),
            icon: const Icon(Icons.notifications_none_rounded, color: _muted),
          ),
        ],
      );

Widget _page(List<Widget> children) => ListView(
        padding: const EdgeInsets.fromLTRB(18, 14, 18, 8),
        children: children,
      );

  Widget _homeTab() => SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Container(width: 70, height: 70, alignment: Alignment.center,
              decoration: const BoxDecoration(shape: BoxShape.circle, gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF795CFF), Color(0xFF5548E8)])),
              child: Text(widget.name.trim().isEmpty ? '?' : widget.name.trim()[0].toUpperCase(), style: const TextStyle(color: Colors.white, fontSize: 29, fontWeight: FontWeight.w900))),
            const SizedBox(width: 13),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(widget.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 25, fontWeight: FontWeight.w900, color: Colors.white)),
              const SizedBox(height: 5),
              Container(key: const ValueKey('homeBalanceBadge'), padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                decoration: BoxDecoration(color: const Color(0xFF5146B8).withValues(alpha: .32), border: Border.all(color: const Color(0xFF796CFF)), borderRadius: BorderRadius.circular(20)),
                child: const Text('Activation en attente', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w800))),
            ])),
            IconButton(tooltip: 'Notifications', onPressed: () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Aucune notification pour le moment.'))),
              icon: const Icon(Icons.notifications_rounded, color: Colors.white, size: 29)),
          ]),
          const SizedBox(height: 22),
          Row(children: [
            Icon(Icons.circle, color: _vpnConnected ? _green : const Color(0xFF9AA4C5), size: 11),
            const SizedBox(width: 9),
            Expanded(child: Text(switch (_vpnStatus.state) { VpnConnectionState.disconnected => 'Non connecté', VpnConnectionState.connecting => 'Connexion en cours', VpnConnectionState.protected => 'Protégé', VpnConnectionState.error => 'Erreur' }, style: TextStyle(color: _vpnConnected ? _green : _vpnStatus.state == VpnConnectionState.error ? _red : const Color(0xFFAAB2D0), fontSize: 20, fontWeight: FontWeight.w900))),
            Container(padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
              decoration: BoxDecoration(color: const Color(0xFF101735), borderRadius: BorderRadius.circular(22)),
              child: const Text('Serveur · Auto ⚡', style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w800))),
          ]),
          const SizedBox(height: 18),
          GestureDetector(
            onHorizontalDragUpdate: _onVpnDragUpdate,
            onHorizontalDragEnd: _onVpnDragEnd,
            onHorizontalDragCancel: () => setState(() => _dragOffset = 0),
            child: AnimatedContainer(duration: const Duration(milliseconds: 180), key: const ValueKey('homeConnectControl'), height: 88, padding: const EdgeInsets.symmetric(horizontal: 8),
              decoration: BoxDecoration(color: const Color(0xFF171D49), borderRadius: BorderRadius.circular(48), border: Border.all(color: _vpnConnected ? _blue : const Color(0xFF766BFF), width: 2), boxShadow: [BoxShadow(color: (_vpnConnected ? _blue : _purple).withValues(alpha: _vpnConnected ? .48 : .20), blurRadius: _vpnConnected ? 22 : 15)]),
              child: Row(children: [
                if (_vpnConnected) const Expanded(child: Padding(padding: EdgeInsets.symmetric(horizontal: 8), child: Text('Glisser pour déconnecter  «', textAlign: TextAlign.center, style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w900)))),
                Transform.translate(offset: Offset(_dragOffset, 0), child: Container(width: 68, height: 68, decoration: BoxDecoration(color: _vpnConnected ? _green : const Color(0xFF5148C9), shape: BoxShape.circle, border: Border.all(color: _vpnConnected ? _green : const Color(0xFF7169FF), width: 2)),
                  child: Icon(_vpnStatus.state == VpnConnectionState.connecting ? Icons.hourglass_top_rounded : Icons.power_settings_new_rounded, color: Colors.white, size: 43))),
                if (!_vpnConnected) Expanded(child: Padding(padding: const EdgeInsets.symmetric(horizontal: 8), child: Text(_vpnStatus.state == VpnConnectionState.connecting ? 'Connexion en cours…' : 'Glisser pour se connecter  »', textAlign: TextAlign.center, style: const TextStyle(color: Color(0xFFAAB2D0), fontSize: 15, fontWeight: FontWeight.w900)))),
              ])),
          ),
          if (_vpnStatus.message.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 8), child: Text(_vpnStatus.message, textAlign: TextAlign.center, style: const TextStyle(color: _orange, fontSize: 11, height: 1.4))),
          const SizedBox(height: 15),
          GridView.count(crossAxisCount: 2, shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), crossAxisSpacing: 12, mainAxisSpacing: 12, childAspectRatio: 1.48,
            children: const [
              _HomeMetricCard(label: 'Reçu', value: 'Indisponible', subtitle: '', icon: Icons.south_west_rounded),
              _HomeMetricCard(label: 'Envoyé', value: 'Indisponible', subtitle: '', icon: Icons.north_east_rounded),
              _HomeMetricCard(label: 'Durée', value: 'Indisponible', subtitle: '', icon: Icons.timer_outlined),
              _HomeMetricCard(label: 'Quota restant', value: '0 Go', subtitle: 'Activation en attente', icon: Icons.data_usage_rounded),
            ]),
          const SizedBox(height: 15),
          _card(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Row(children: [
              Expanded(child: Text('Débit', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w900))),
              Text('Total : Indisponible', style: TextStyle(color: _muted, fontSize: 12)),
            ]),
            const SizedBox(height: 12),
            Container(height: 112, width: double.infinity, decoration: BoxDecoration(color: const Color(0xFF101735).withValues(alpha: .65), borderRadius: BorderRadius.circular(15)),
              child: const Center(child: Text('Aucune mesure disponible pour le moment.', textAlign: TextAlign.center, style: TextStyle(color: _muted, fontSize: 12)))),
          ])),
          const SizedBox(height: 14),
          _card(InkWell(
            key: const ValueKey('telegramCommunityButton'),
            borderRadius: BorderRadius.circular(18),
            onTap: _openTelegramCommunity,
            child: Row(children: [
              Container(width: 52, height: 52, decoration: const BoxDecoration(color: Color(0xFF229ED9), shape: BoxShape.circle),
                child: const Center(child: CustomPaint(key: ValueKey('telegramCommunityIcon'), size: Size(30, 30), painter: _TelegramMarkPainter()))),
              const SizedBox(width: 14),
              const Expanded(child: Text('Rejoignez notre communauté', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 15))),
            ]),
          )),
          const SizedBox(height: 18),
          const Text('Accès rapide', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w900)),
          const SizedBox(height: 11),
          Row(children: [
            _QuickAppShortcut(label: 'YouTube', icon: Icons.play_arrow_rounded, color: Color(0xFFFF3333), onTap: () => _openQuickApp('YouTube', 'vnd.youtube://', 'https://www.youtube.com')),
            _QuickAppShortcut(label: 'Chrome', icon: Icons.language_rounded, color: Color(0xFF36A4F5), onTap: () => _openQuickApp('Chrome', 'googlechrome://', 'https://www.google.com/chrome')),
            _QuickAppShortcut(label: 'Facebook', icon: Icons.facebook_rounded, color: Color(0xFF1877F2), onTap: () => _openQuickApp('Facebook', 'fb://facewebmodal/f?href=https://www.facebook.com', 'https://www.facebook.com')),
            _QuickAppShortcut(label: 'WhatsApp', icon: Icons.chat_rounded, color: Color(0xFF25D366), onTap: () => _openQuickApp('WhatsApp', 'whatsapp://send', 'https://www.whatsapp.com')),
            _QuickAppShortcut(label: 'Instagram', icon: Icons.camera_alt_rounded, color: Color(0xFFE1306C), onTap: () => _openQuickApp('Instagram', 'instagram://app', 'https://www.instagram.com')),
          ]),
        ]),
      );

  Future<void> _openQuickApp(String name, String appUri, String webUrl) async {
    final openedApp = await launchUrl(Uri.parse(appUri), mode: LaunchMode.externalApplication);
    if (!openedApp && mounted) {
      final openedWeb = await launchUrl(Uri.parse(webUrl), mode: LaunchMode.externalApplication);
      if (!openedWeb && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$name ne peut pas être ouvert sur ce téléphone.')));
      }
    }
  }

  Future<void> _openTelegramCommunity() async {
    const groupUrl = '';
    if (groupUrl.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Le lien du groupe Telegram reste à configurer.')));
      return;
    }
    await launchUrl(Uri.parse(groupUrl), mode: LaunchMode.externalApplication);
  }

  Widget _accountTab() => _page([
        _header('Mon compte'),
        const SizedBox(height: 18),
        _metricCard('Nom du client', widget.name, Icons.person_outline),
        const SizedBox(height: 12),
        _card(
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('IDENTIFIANT HWID',
                  style: TextStyle(
                      color: _muted,
                      fontSize: 10,
                      fontWeight: FontWeight.w800)),
              const SizedBox(height: 8),
              SelectableText(widget.hwid,
                  style: const TextStyle(
                      color: Color(0xFFB9C5FF),
                      fontWeight: FontWeight.w800)),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: () async {
                  await Clipboard.setData(ClipboardData(text: widget.hwid));
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('HWID copié.')),
                    );
                  }
                },
                icon: const Icon(Icons.copy),
                label: const Text('Copier le HWID'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _metricCard('Code promo saisi', widget.promo.isEmpty ? 'Aucun' : widget.promo,
            Icons.card_giftcard_outlined),
        const SizedBox(height: 12),
        _metricCard('Version application', _installedAppVersion, Icons.info_outline_rounded),
        const SizedBox(height: 12),
        _card(Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          const Text('Besoin d’aide ou de Go ?', style: TextStyle(fontWeight: FontWeight.w900)),
          const SizedBox(height: 10),
          OutlinedButton.icon(onPressed: _openHelp, icon: const Icon(Icons.help_outline_rounded), label: const Text('Aide')),
          FilledButton.icon(onPressed: _openRecharge, icon: const Icon(Icons.add_card_rounded), label: const Text('Recharger mes Go')),
        ])),
        const SizedBox(height: 12),

        widget.firebaseConnected
            ? const _Notice(text: 'Ton compte est prêt. Pas besoin d’e-mail ni de mot de passe.', color: _green)
            : const _Notice(text: 'Ton profil est conservé sur ce téléphone. Vérifie ta connexion Internet puis réessaie.', color: _orange),
      ]);

  Widget _shareTab() => _page([
        _header('Partage de connexion'),
        const SizedBox(height: 18),
        FutureBuilder<ShareProxyStatus>(
          future: VpnShareService.getStatus(),
          builder: (context, snapshot) {
            final status = snapshot.data ?? const ShareProxyStatus.unavailable();
            return Column(children: [
              _shareProxyCard('HTTP', '44355', status.available && status.httpEnabled,
                  status.httpUploadBytes, status.httpDownloadBytes),
              const SizedBox(height: 12),
              _shareProxyCard('SOCKS', '10808', status.available && status.socksEnabled,
                  status.socksUploadBytes, status.socksDownloadBytes),
              const SizedBox(height: 12),
              const _Notice(
                text: 'Le partage sera activé quand le tunnel VPN réel sera disponible. Aucun trafic ni Go ne sont comptés pour le moment.',
                color: _orange,
              ),
            ]);
          },
        ),
      ]);

  Widget _shareProxyCard(String name, String port, bool enabled, int? upload, int? download) => _card(
    Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Expanded(child: Text(name, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16))),
        Switch(value: enabled, onChanged: null),
      ]),
      Text('Port : $port', style: const TextStyle(color: _muted)),
      const SizedBox(height: 8),
      Text('État : Indisponible', style: const TextStyle(color: _orange, fontWeight: FontWeight.w800)),
      const SizedBox(height: 6),
      Text('Envoyé : ${upload == null ? 'Indisponible' : _formatBytes(upload)}',
          style: const TextStyle(color: _muted, fontSize: 12)),
      Text('Reçu : ${download == null ? 'Indisponible' : _formatBytes(download)}',
          style: const TextStyle(color: _muted, fontSize: 12)),
    ]),
  );

  String _formatBytes(int bytes) {
    if (bytes < 1024) return '$bytes octets';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} Ko';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} Mo';
  }

  Widget _logsTab() => _page([
        _header('Événements de l’application'),
        const SizedBox(height: 18),
        _logLine(widget.firebaseConnected ? 'Compte prêt' : 'Connexion Internet indisponible', widget.firebaseConnected ? 'Ton compte est prêt sur ce téléphone.' : 'Ton profil reste disponible sur ce téléphone.'),
        _logLine('Identifiant prêt', 'Ton identifiant personnel est disponible.'),
        _logLine('Activation en attente', 'Aucune attribution de Go ni connexion VPN.'),
      ]);

  Widget _settingsTab() => _page([
        _header('Réglages'),
        const SizedBox(height: 18),
        _card(
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('VPN TI MBI',
                  style: TextStyle(fontWeight: FontWeight.w900)),
              SizedBox(height: 6),
              Text('Version $_installedAppVersion • Phase 1',
                  style: TextStyle(color: _muted, fontSize: 11)),
              SizedBox(height: 10),
            ],
          ),
        ),
        const SizedBox(height: 12),
        const _Notice(
          text:
              'La connexion VPN et le suivi de ta consommation seront disponibles après les prochaines mises à jour.',
          color: _orange,
        ),
      ]);

  void _openRecharge() => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const _RechargeScreen()));
  void _openHelp() => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const _HelpScreen()));

  Widget _metricCard(String label, String value, IconData icon) => _card(
        Row(
          children: [
            Icon(icon, color: _blue),
            const SizedBox(width: 12),
            Expanded(
                child: Text(label,
                    style: const TextStyle(color: _muted, fontSize: 11))),
            Flexible(
              child: Text(value,
                  textAlign: TextAlign.end,
                  style: const TextStyle(
                      fontWeight: FontWeight.w900, fontSize: 12)),
            ),
          ],
        ),
      );

  Widget _card(Widget child) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: _panel,
          borderRadius: BorderRadius.circular(19),
          border: Border.all(color: const Color(0xFF203A59)),
        ),
        child: child,
      );

  Widget _logLine(String title, String detail) => Card(
        color: _panel,
        margin: const EdgeInsets.only(bottom: 10),
        child: ListTile(
          leading: const Icon(Icons.check_circle_outline, color: _green),
          title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
          subtitle: Text(detail,
              style: const TextStyle(color: _muted, fontSize: 11)),
        ),
      );
}


class _RechargeScreen extends StatelessWidget {
  const _RechargeScreen();
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Recharger mes Go')),
    body: ListView(padding: const EdgeInsets.all(20), children: [
      const _FeatureCard(icon: Icons.add_card_rounded, title: 'Reçois des Go', detail: 'Contacte ton revendeur pour demander une recharge.'),
      const SizedBox(height: 16),
      Container(padding: const EdgeInsets.all(18), decoration: BoxDecoration(color: _panel, borderRadius: BorderRadius.circular(22), border: Border.all(color: _purple.withValues(alpha: .5))), child: const Column(children: [
        Icon(Icons.hourglass_top_rounded, color: _orange, size: 38),
        SizedBox(height: 10),
        Text('Recharge bientôt disponible', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
        SizedBox(height: 8),
        Text('Pour le moment, aucune recharge ni aucun paiement ne peut être effectué dans l’application. Ton revendeur te confirmera le montant et la durée.', textAlign: TextAlign.center, style: TextStyle(color: _muted, height: 1.5)),
      ])),
    ]),
  );
}

class _HelpScreen extends StatelessWidget {
  const _HelpScreen();
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Aide')),
    body: ListView(padding: const EdgeInsets.all(20), children: [
      const _FeatureCard(icon: Icons.support_agent_rounded, title: 'Besoin d’aide ?', detail: 'Ton revendeur est ton premier contact pour l’activation et les recharges.'),
      const SizedBox(height: 12),
      const _HelpLine(number: '1', text: 'Copie ton HWID depuis la page Compte.'),
      const _HelpLine(number: '2', text: 'Envoie-le en privé à ton revendeur.'),
      const _HelpLine(number: '3', text: 'Attends sa confirmation avant de te connecter.'),
      const SizedBox(height: 12),
      const _Notice(text: 'Ne publie jamais ton HWID dans un groupe public. Ne partage aucun mot de passe ni code secret.', color: _orange),
    ]),
  );
}


class _HomeMetricCard extends StatelessWidget {
  const _HomeMetricCard({required this.label, required this.value, required this.subtitle, required this.icon});
  final String label;
  final String value;
  final String subtitle;
  final IconData icon;
  Color get _iconBackground => switch (label) {
    'Reçu' => const Color(0xFF123C55), 'Envoyé' => const Color(0xFF123F3C), 'Durée' => const Color(0xFF3B315E), _ => const Color(0xFF4A3A22),
  };
  Color get _iconColor => switch (label) {
    'Reçu' => _green, 'Envoyé' => _blue, 'Durée' => const Color(0xFFB7A1FF), _ => _orange,
  };
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(color: const Color(0xFF1B214F), borderRadius: BorderRadius.circular(23), border: Border.all(color: const Color(0xFF202B5A))),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      Row(children: [
        Container(width: 36, height: 36, decoration: BoxDecoration(color: _iconBackground, shape: BoxShape.circle), child: Icon(icon, color: _iconColor, size: 22)),
        const SizedBox(width: 9),
        Expanded(child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: _muted, fontSize: 12, fontWeight: FontWeight.w600))),
      ]),
      Center(child: Text(value, maxLines: 1, overflow: TextOverflow.ellipsis, textAlign: TextAlign.center, style: const TextStyle(color: Color(0xFFF4F5FF), fontSize: 20, fontWeight: FontWeight.w900))),
      if (subtitle.isNotEmpty) Center(child: Text(subtitle, maxLines: 1, overflow: TextOverflow.ellipsis, textAlign: TextAlign.center, style: TextStyle(color: subtitle == 'Activation en attente' ? _orange : _muted, fontSize: subtitle == 'Activation en attente' ? 9 : 11, fontWeight: FontWeight.w700))),
    ]),
  );
}

class _QuickAppShortcut extends StatelessWidget {
  const _QuickAppShortcut({required this.label, required this.icon, required this.color, required this.onTap});
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Expanded(child: InkWell(
    borderRadius: BorderRadius.circular(14),
    onTap: onTap,
    child: Padding(padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 1), child: Column(mainAxisSize: MainAxisSize.min, children: [
      Container(width: 42, height: 42, decoration: BoxDecoration(color: color.withValues(alpha: .18), borderRadius: BorderRadius.circular(13)), child: Icon(icon, color: color, size: 25)),
      const SizedBox(height: 5),
      Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: _muted, fontSize: 8, fontWeight: FontWeight.w700)),
    ])),
  ));
}

class _TelegramMarkPainter extends CustomPainter {
  const _TelegramMarkPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 24;
    final path = Path()
      ..moveTo(1.2, 11.1)
      ..lineTo(21.9, 3.1)
      ..cubicTo(22.9, 2.7, 23.8, 3.3, 23.4, 4.5)
      ..lineTo(19.9, 21.1)
      ..cubicTo(19.6, 22.3, 18.9, 22.6, 17.9, 22.0)
      ..lineTo(12.1, 17.7)
      ..lineTo(9.2, 20.5)
      ..cubicTo(8.7, 21.0, 8.3, 20.6, 8.3, 19.9)
      ..lineTo(8.5, 15.0)
      ..lineTo(18.5, 6.0)
      ..cubicTo(18.9, 5.6, 18.4, 5.4, 17.9, 5.7)
      ..lineTo(5.8, 13.3)
      ..lineTo(1.0, 11.8)
      ..cubicTo(0.0, 11.5, 0.2, 11.3, 1.2, 11.1)
      ..close();
    canvas.save();
    canvas.scale(scale);
    canvas.drawPath(path, Paint()..color = Colors.white..style = PaintingStyle.fill);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _TelegramMarkPainter oldDelegate) => false;
}

