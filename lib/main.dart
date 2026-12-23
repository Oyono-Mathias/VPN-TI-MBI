import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:share_plus/share_plus.dart';

import 'services/app_startup.dart';

const _navy = Color(0xFF071426);
const _panel = Color(0xFF10243D);
const _blue = Color(0xFF617DFF);
const _muted = Color(0xFF9AABC0);
const _green = Color(0xFF36D995);
const _orange = Color(0xFFFFB454);
const _appVersion = '0.8.0+9';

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
  late Future<StartupData> _startup;
  bool _continueOffline = false;

  @override
  void initState() {
    super.initState();
    _startup = widget.initialData == null
        ? initializeVpnTiMbi()
        : Future.value(widget.initialData!);
  }

  void _retry() {
    setState(() {
      _continueOffline = false;
      _startup = initializeVpnTiMbi();
    });
  }

  void _continueWithoutFirebase() {
    setState(() => _continueOffline = true);
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'VPN TI MBI',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          brightness: Brightness.dark,
          scaffoldBackgroundColor: _navy,
          colorScheme: ColorScheme.fromSeed(
            seedColor: _blue,
            brightness: Brightness.dark,
          ),
        ),
        home: FutureBuilder<StartupData>(
          future: _startup,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const _LoadingScreen();
            }
            if (snapshot.hasError || !snapshot.hasData) {
              return _StartupErrorScreen(onRetry: _retry);
            }
            final data = snapshot.data!;
            if (!data.firebaseConnected && !_continueOffline) {
              return _StartupOfflineScreen(
                data: data,
                onRetry: _retry,
                onContinue: _continueWithoutFirebase,
              );
            }
            return _UserGate(data: data);
          },
        ),
      );
}

class _StartupOfflineScreen extends StatelessWidget {
  const _StartupOfflineScreen({required this.data, required this.onRetry, required this.onContinue});
  final StartupData data;
  final VoidCallback onRetry;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.cloud_off_rounded, color: _orange, size: 48),
                  const SizedBox(height: 18),
                  const Text('Connexion impossible', style: TextStyle(fontSize: 21, fontWeight: FontWeight.w900)),
                  const SizedBox(height: 9),
                  const Text('Après 15 secondes, Firebase ne répond pas. Vérifie ta connexion Internet. Tu peux réessayer ou continuer hors ligne.', textAlign: TextAlign.center, style: TextStyle(color: _muted, height: 1.5)),
                  const SizedBox(height: 18),
                  _HwidCard(hwid: data.hwid),
                  const SizedBox(height: 18),
                  SizedBox(width: double.infinity, child: OutlinedButton.icon(onPressed: onRetry, icon: const Icon(Icons.refresh), label: const Text('Réessayer'))),
                  const SizedBox(height: 8),
                  SizedBox(width: double.infinity, child: FilledButton.icon(onPressed: onContinue, icon: const Icon(Icons.arrow_forward_rounded), label: const Text('Continuer hors ligne'))),
                  const SizedBox(height: 10),
                  const Text('Hors ligne, aucun compte Firebase, quota, recharge ou accès VPN n’est créé.', textAlign: TextAlign.center, style: TextStyle(color: _orange, fontSize: 11, height: 1.4)),
                ],
              ),
            ),
          ),
        ),
      );
}

class _LoadingScreen extends StatelessWidget {
  const _LoadingScreen();

  @override
  Widget build(BuildContext context) => const Scaffold(
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.shield_rounded, color: _blue, size: 48),
              SizedBox(height: 18),
              CircularProgressIndicator(),
              SizedBox(height: 14),
              Text('Connexion sécurisée à Firebase…'),
            ],
          ),
        ),
      );
}

class _StartupErrorScreen extends StatelessWidget {
  const _StartupErrorScreen({required this.onRetry});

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
                  const Icon(Icons.cloud_off_rounded, color: _orange, size: 48),
                  const SizedBox(height: 18),
                  const Text(
                    'Connexion impossible',
                    style: TextStyle(fontSize: 21, fontWeight: FontWeight.w900),
                  ),
                  const SizedBox(height: 9),
                  const Text(
                    'Impossible de lire le HWID de ce téléphone. Ferme puis rouvre l’application. Si le problème continue, envoie-nous une capture.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: _muted, height: 1.5),
                  ),
                  const SizedBox(height: 20),
                  FilledButton.icon(
                    onPressed: onRetry,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Réessayer'),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
}

class _UserGate extends StatefulWidget {
  const _UserGate({required this.data});

  final StartupData data;

  @override
  State<_UserGate> createState() => _UserGateState();
}

class _UserGateState extends State<_UserGate> {
  bool _loading = true;
  bool _rulesAccepted = false;
  bool _onboardingDone = false;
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
    if (mounted) {
      setState(() {
        _name = name.trim();
        _promo = promo.trim();
        _onboardingDone = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const _LoadingScreen();
    if (!_rulesAccepted) return RulesScreen(onAccept: _acceptRules);
    if (!_onboardingDone) {
      return OnboardingScreen(
        hwid: widget.data.hwid,
        initialStep: _step,
        initialName: _name,
        initialPromo: _promo,
        onStepChanged: _saveStep,
        onFinish: _finishOnboarding,
      );
    }
    return UserHome(
      hwid: widget.data.hwid,
      name: _name,
      promo: _promo,
      firebaseConnected: widget.data.firebaseConnected,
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

  Future<void> _next() async {
    if (_step < 3) {
      final nextStep = _step + 1;
      setState(() => _step = nextStep);
      await widget.onStepChanged(nextStep);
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
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('HWID copié.')),
    );
  }

  Future<void> _shareHwid() async {
    await SharePlus.instance.share(
      ShareParams(
        title: 'Mon identifiant VPN TI MBI',
        text: 'Bonjour, voici mon HWID VPN TI MBI :\n${widget.hwid}',
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final titles = [
      'Ton identifiant',
      'Envoie-le au revendeur',
      'Activation sécurisée',
      'Ton profil',
    ];
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 22, 20, 28),
          children: [
            Row(
              children: [
                const Icon(Icons.shield_rounded, color: _blue, size: 34),
                const SizedBox(width: 10),
                const Text('VPN TI MBI',
                    style:
                        TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
                const Spacer(),
                Text('Étape ${_step + 1} sur 4',
                    style: const TextStyle(color: _muted, fontSize: 12)),
              ],
            ),
            const SizedBox(height: 22),
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: LinearProgressIndicator(
                value: (_step + 1) / 4,
                minHeight: 7,
                backgroundColor: const Color(0xFF263B55),
                valueColor: const AlwaysStoppedAnimation(_blue),
              ),
            ),
            const SizedBox(height: 24),
            Text(titles[_step],
                style:
                    const TextStyle(fontSize: 23, fontWeight: FontWeight.w900)),
            const SizedBox(height: 9),
            Text(
              [
                'Cet identifiant stable est calculé sur ce téléphone. Il ne s’agit pas de l’IMEI. Il reste normalement identique après effacement des données ou réinstallation.',
                'Envoie ce code à ton revendeur pour qu’il puisse préparer ton activation.',
                'Le revendeur devra vérifier ton HWID. Cette vérification serveur n’est pas encore disponible : le VPN reste donc désactivé.',
                'Ajoute ton nom. Le code promo est facultatif.',
              ][_step],
              style: const TextStyle(color: _muted, height: 1.5),
            ),
            const SizedBox(height: 20),
            if (_step == 0) ...[
              _HwidCard(hwid: widget.hwid),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _copyHwid,
                      icon: const Icon(Icons.copy_rounded),
                      label: const Text('Copier'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: _shareHwid,
                      icon: const Icon(Icons.share_rounded),
                      label: const Text('Partager'),
                    ),
                  ),
                ],
              ),
            ],
            if (_step == 1) ...[
              _HwidCard(hwid: widget.hwid),
              const SizedBox(height: 12),
              const _Notice(
                text:
                    'Le HWID est ton ticket d’identification. Ne le publie pas dans un groupe public ; envoie-le seulement à ton revendeur.',
                color: _orange,
              ),
            ],
            if (_step == 2)
              const _Notice(
                text:
                    'Aucun compte VPN n’est encore activé. Cette application ne reçoit pas encore de validation du revendeur. Ne paie pas pour un forfait sur la base de cet écran.',
                color: _orange,
              ),
            if (_step == 3) ...[
              TextField(
                key: const ValueKey('clientNameField'),
                controller: _nameController,
                onChanged: (_) => setState(() {}),
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Ton nom',
                  hintText: 'Exemple : Mathias',
                  prefixIcon: Icon(Icons.person_outline),
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 13),
              TextField(
                key: const ValueKey('promoCodeField'),
                controller: _promoController,
                textCapitalization: TextCapitalization.characters,
                decoration: const InputDecoration(
                  labelText: 'Code promo (facultatif)',
                  hintText: 'Tu peux laisser vide',
                  prefixIcon: Icon(Icons.card_giftcard_outlined),
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              const _Notice(
                text:
                    'Ton nom et ton code promo seront gardés sur ce téléphone pour cette première étape. Ils ne sont pas encore envoyés dans Firestore.',
                color: _orange,
              ),
            ],
            const SizedBox(height: 24),
            SizedBox(
              height: 52,
              child: FilledButton(
                onPressed: _saving ||
                        (_step == 3 && _nameController.text.trim().isEmpty)
                    ? null
                    : _next,
                child: Text(
                  _step == 1
                      ? 'J’ai envoyé mon HWID'
                      : _step == 3
                          ? 'Terminer'
                          : 'Continuer',
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
            ),
            if (_step > 0)
              Center(
                child: TextButton(
                  onPressed: _saving
                      ? null
                      : () async {
                          final previous = _step - 1;
                          setState(() => _step = previous);
                          await widget.onStepChanged(previous);
                        },
                  child: const Text('Retour'),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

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
              gradient: const LinearGradient(
                  colors: [Color(0xFF607BFF), Color(0xFF7955D9)]),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(Icons.shield_rounded,
                color: Colors.white, size: 25),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('VPN TI MBI',
                    style:
                        TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
                Text(subtitle,
                    style: const TextStyle(color: _muted, fontSize: 11)),
              ],
            ),
          ),
          const Icon(Icons.circle, color: _orange, size: 9),
          const SizedBox(width: 5),
          const Text('Non activé',
              style: TextStyle(color: _orange, fontSize: 10)),
        ],
      );

  Widget _page(List<Widget> children) => ListView(
        padding: const EdgeInsets.fromLTRB(18, 18, 18, 28),
        children: children,
      );

  Widget _homeTab() => _page([
        _header('Espace utilisateur'),
        if (!widget.firebaseConnected) ...[
          const SizedBox(height: 12),
          const _Notice(text: 'Mode hors ligne : ton HWID reste visible, mais Firebase n’a pas ouvert de session. Les quotas, recharges et connexions VPN restent désactivés.', color: _orange),
        ],
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(23),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF172F50), Color(0xFF10223B)],
            ),
            border: Border.all(color: const Color(0xFF29466C)),
          ),
          child: const Column(
            children: [
              Icon(Icons.lock_clock_rounded,
                  color: _orange, size: 42),
              SizedBox(height: 12),
              Text('Activation en attente',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
              SizedBox(height: 7),
              Text(
                'Ton HWID est prêt. Le revendeur doit encore activer ton compte. La connexion VPN reste bloquée tant que le serveur ne confirme pas cette activation.',
                textAlign: TextAlign.center,
                style: TextStyle(color: _muted, height: 1.5, fontSize: 11),
              ),
            ],
          ),
        ),
        const SizedBox(height: 15),
        _metricCard('Go disponibles', '0 Go', Icons.data_usage_rounded),
        const SizedBox(height: 12),
        _metricCard('Serveur VPN', 'Non disponible', Icons.public_rounded),
        const SizedBox(height: 14),
        const _Notice(
          text:
              'Aucun quota n’a été attribué. Les recharges et les connexions VPN sont désactivées jusqu’à la mise en place du backend sécurisé.',
          color: _orange,
        ),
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
