import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:share_plus/share_plus.dart';

import 'services/app_startup.dart';

const _navy = Color(0xFF0A0E27);
const _panel = Color(0xFF141A3D);
const _blue = Color(0xFF00B4D8);
const _muted = Color(0xFFAAB2D0);
const _green = Color(0xFF00D68F);
const _orange = Color(0xFFFFB547);
const _purple = Color(0xFF6C5CE7);
const _red = Color(0xFFFF5B68);
const _appVersion = '0.9.4+14';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const VpnTiMbiApp());
}

class VpnTiMbiApp extends StatefulWidget {
  const VpnTiMbiApp({super.key, this.initialData});

  /// Utilisé par les tests pour ne pas appeler Firebase sur Internet.
  final StartupData? initialData;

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
  });

  final String hwid;
  final bool firebaseConnected;
  final bool firebasePending;
  final VoidCallback onRetryFirebase;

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
                    'Pour le moment, ton acceptation est conservée sur ce téléphone. Son enregistrement sur le serveur sera ajouté avec le backend.',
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
      'Ta connexion passera par un tunnel protégé VLESS/REALITY. La configuration sera vérifiée avant toute connexion.',
      'Indique ton nom. Le code promo est facultatif.',
    ];

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 26),
          children: [
            Row(
              children: [
                const Icon(Icons.shield_rounded, color: _blue, size: 32),
                const SizedBox(width: 9),
                const Expanded(child: Text('VPN TI MBI', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w900))),
                TextButton(onPressed: _saving ? null : () => _goTo(3), child: const Text('Passer')),
              ],
            ),
            const SizedBox(height: 24),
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
            const SizedBox(height: 28),
            Text('ÉTAPE ${_step + 1} SUR 4',
                style: const TextStyle(color: _blue, fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 1.2)),
            const SizedBox(height: 10),
            Text(titles[_step], style: const TextStyle(fontSize: 25, fontWeight: FontWeight.w900)),
            const SizedBox(height: 10),
            Text(descriptions[_step], style: const TextStyle(color: _muted, height: 1.55, fontSize: 14)),
            const SizedBox(height: 24),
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
                title: 'VLESS / REALITY',
                detail: 'Le serveur préparera une configuration sécurisée. L’application la vérifiera. Aucune clé secrète du serveur ne sera affichée ici.',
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
                text: 'Le code d’un ami, vous recevez tous les deux un bonus. Le bonus sera vérifié par le serveur ; cette application ne crée aucun Go.',
                color: _orange,
              ),
            ],
            const SizedBox(height: 24),
            SizedBox(
              height: 54,
              child: FilledButton(
                onPressed: _saving || (_step == 3 && _nameController.text.trim().isEmpty) ? null : _next,
                child: Text(_step == 3 ? 'Commencer' : 'Suivant', style: const TextStyle(fontWeight: FontWeight.w900)),
              ),
            ),
            if (_step > 0)
              Center(child: TextButton(onPressed: _saving ? null : () => _goTo(_step - 1), child: const Text('Retour'))),
          ],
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
        ActivationStatus.pending => 'Ton revendeur n’a pas encore chargé tes Go.',
        ActivationStatus.active => 'Ton compte est actif. Les droits VPN restent contrôlés par le serveur.',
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
                      ? 'La session Firebase est ouverte. La validation du revendeur et le chargement des Go ne sont pas encore reliés au serveur.'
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
              const Text('Le tunnel VPN reste désactivé tant que le serveur sécurisé ne confirme pas ton compte et ton quota.',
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
    super.key,
  });

  final String hwid;
  final String name;
  final String promo;
  final bool firebaseConnected;

  @override
  State<UserHome> createState() => _UserHomeState();
}

class _UserHomeState extends State<UserHome> {
  int _tab = 0;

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
      body: SafeArea(child: IndexedStack(index: _tab, children: pages)),
      bottomNavigationBar: NavigationBar(
        height: 70,
        backgroundColor: const Color(0xFF0A1B30),
        indicatorColor: _blue.withValues(alpha: .22),
        selectedIndex: _tab,
        onDestinationSelected: (index) => setState(() => _tab = index),
        destinations: const [
          NavigationDestination(
              icon: Icon(Icons.home_rounded), label: 'Accueil'),
          NavigationDestination(
              icon: Icon(Icons.person_rounded), label: 'Compte'),
          NavigationDestination(
              icon: Icon(Icons.share_rounded), label: 'Partage'),
          NavigationDestination(
              icon: Icon(Icons.receipt_long_rounded), label: 'Logs'),
          NavigationDestination(
              icon: Icon(Icons.settings_rounded), label: 'Réglages'),
        ],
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
        padding: const EdgeInsets.fromLTRB(18, 18, 18, 28),
        children: children,
      );

  Widget _homeTab() => _page([
        _header('Espace utilisateur'),
        const SizedBox(height: 16),
        _card(const Column(children: [
          Icon(Icons.lock_outline_rounded, color: _orange, size: 36),
          SizedBox(height: 10),
          Text('Activation en attente', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
          SizedBox(height: 7),
          Text('Ton revendeur doit encore activer ton compte. Le serveur sécurisé n’est pas encore relié à cette version.',
              textAlign: TextAlign.center, style: TextStyle(color: _muted, height: 1.5, fontSize: 12)),
        ])),
        const SizedBox(height: 18),
        Center(child: Column(children: [
          SizedBox(
            width: 154,
            height: 154,
            child: FilledButton(
              onPressed: null,
              style: FilledButton.styleFrom(shape: const CircleBorder(), disabledBackgroundColor: const Color(0xFF34305F)),
              child: const Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                Icon(Icons.power_settings_new_rounded, size: 42),
                SizedBox(height: 7),
                Text('Connecter', style: TextStyle(fontWeight: FontWeight.w900)),
              ]),
            ),
          ),
          const SizedBox(height: 8),
          const Text('Connexion indisponible : activation serveur requise.',
              textAlign: TextAlign.center, style: TextStyle(color: _orange, fontSize: 11)),
        ])),
        const SizedBox(height: 18),
        _card(Row(children: [
          const Icon(Icons.public_rounded, color: _blue),
          const SizedBox(width: 12),
          const Expanded(child: Text('Serveur', style: TextStyle(color: _muted))),
          const Text('Auto', style: TextStyle(fontWeight: FontWeight.w900)),
          const SizedBox(width: 8),
          const OutlinedButton(onPressed: null, child: Text('Changer')),
        ])),
        const SizedBox(height: 12),
        _card(const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('DÉBIT', style: TextStyle(color: _muted, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1)),
          SizedBox(height: 12),
          Row(children: [
            Expanded(child: _Metric(label: 'Entrant', value: 'Indisponible')),
            Expanded(child: _Metric(label: 'Sortant', value: 'Indisponible')),
            Expanded(child: _Metric(label: 'Total', value: 'Indisponible')),
          ]),
          SizedBox(height: 12),
          SizedBox(height: 46, child: DecoratedBox(
            decoration: BoxDecoration(color: Color(0xFF1C234B), borderRadius: BorderRadius.all(Radius.circular(12))),
            child: Center(child: Text('Le graphique apparaîtra après activation du VPN.', style: TextStyle(color: _muted, fontSize: 10))),
          )),
        ])),
        const SizedBox(height: 12),
        _metricCard('Trafic depuis la connexion', 'Indisponible', Icons.data_usage_rounded),
        const SizedBox(height: 12),
        _metricCard('Durée de connexion', '—', Icons.timer_outlined),
      ]);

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
        _metricCard('Version application', _appVersion, Icons.info_outline_rounded),
        const SizedBox(height: 12),
        widget.firebaseConnected
            ? const _Notice(text: 'Session Firebase anonyme ouverte. Aucun e-mail ni mot de passe n’est demandé au User.', color: _green)
            : const _Notice(text: 'Aucune session Firebase active. Le profil affiché est conservé localement sur ce téléphone.', color: _orange),
      ]);

  Widget _shareTab() => _page([
        _header('Partage de connexion'),
        const SizedBox(height: 18),
        const _Notice(
          text:
              'Le partage HTTP (44355) et SOCKS (10808) sera activé après le développement et les tests du vrai tunnel VPN. Aucun proxy n’est démarré dans cette version.',
          color: _orange,
        ),
      ]);

  Widget _logsTab() => _page([
        _header('Événements de l’application'),
        const SizedBox(height: 18),
        _logLine(widget.firebaseConnected ? 'Session Firebase anonyme ouverte' : 'Mode hors ligne', widget.firebaseConnected ? 'Identité User créée par Firebase Authentication.' : 'Firebase n’a pas répondu ; aucun compte serveur n’est ouvert.'),
        _logLine('HWID local prêt', 'Identifiant calculé par Android depuis son identifiant système, puis haché.'),
        _logLine('Activation en attente', 'Aucune attribution de Go ni connexion VPN.'),
      ]);

  Widget _settingsTab() => _page([
        _header('Réglages'),
        const SizedBox(height: 18),
        _card(
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('VPN TI MBI',
                  style: TextStyle(fontWeight: FontWeight.w900)),
              SizedBox(height: 6),
              Text('Version $_appVersion • Phase 1',
                  style: TextStyle(color: _muted, fontSize: 11)),
              SizedBox(height: 10),
              Text('Projet Firebase : vpn-ti-mbi-facf5',
                  style: TextStyle(color: _muted, fontSize: 10)),
            ],
          ),
        ),
        const SizedBox(height: 12),
        const _Notice(
          text:
              'Cette version ne contient pas encore le tunnel Xray, le comptage des Go ni les panneaux Revendeur/Admin connectés.',
          color: _orange,
        ),
      ]);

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


class _Metric extends StatelessWidget {
  const _Metric({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(color: _muted, fontSize: 10)),
          const SizedBox(height: 5),
          Text(value, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w900)),
        ],
      );
}
