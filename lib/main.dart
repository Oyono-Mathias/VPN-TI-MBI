// Maquette complète User de VPN TI MBI.
// Ignore temporairement l'avis de migration du package Material Flutter.
// ignore_for_file: deprecated_member_use
// Les données sont fictives. Aucune opération de Go et aucun vrai VPN ici.
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() => runApp(const VpnTiMbiApp());

const _navy = Color(0xFF071426);
const _panel = Color(0xFF10243D);
const _blue = Color(0xFF617DFF);
const _muted = Color(0xFF9AABC0);
const _green = Color(0xFF36D995);
const _orange = Color(0xFFFFB454);

class VpnTiMbiApp extends StatefulWidget {
  const VpnTiMbiApp({super.key});
  @override
  State<VpnTiMbiApp> createState() => _VpnTiMbiAppState();
}

class _VpnTiMbiAppState extends State<VpnTiMbiApp> {
  ThemeMode _themeMode = ThemeMode.dark;
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'VPN TI MBI',
    debugShowCheckedModeBanner: false,
    themeMode: _themeMode,
    theme: ThemeData(useMaterial3: true, brightness: Brightness.light, colorScheme: ColorScheme.fromSeed(seedColor: _blue), scaffoldBackgroundColor: const Color(0xFFF2F5FA)),
    darkTheme: ThemeData(useMaterial3: true, brightness: Brightness.dark, colorScheme: ColorScheme.fromSeed(seedColor: _blue, brightness: Brightness.dark), scaffoldBackgroundColor: _navy),
    home: RoleGate(themeMode: _themeMode, onThemeChanged: (v) => setState(() => _themeMode = v)),
  );
}


/// Garde l'accès fermé jusqu'à l'acceptation locale des règles.
class RoleGate extends StatefulWidget {
  const RoleGate({required this.themeMode, required this.onThemeChanged, super.key});
  final ThemeMode themeMode;
  final ValueChanged<ThemeMode> onThemeChanged;
  @override
  State<RoleGate> createState() => _RoleGateState();
}

class _RoleGateState extends State<RoleGate> {
  bool _loading = true;
  bool _userAccepted = false;
  bool _resellerAccepted = false;
  String _role = 'user';

  @override
  void initState() {
    super.initState();
    _loadAcceptances();
  }

  Future<void> _loadAcceptances() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _userAccepted = prefs.getBool('rules_user_v1') ?? false;
      _resellerAccepted = prefs.getBool('rules_reseller_v1') ?? false;
      _loading = false;
    });
  }

  Future<void> _acceptRules(String role) async {
    final prefs = await SharedPreferences.getInstance();
    if (role == 'user') {
      await prefs.setBool('rules_user_v1', true);
    } else {
      await prefs.setBool('rules_reseller_v1', true);
    }
    if (mounted) {
      setState(() {
        if (role == 'user') { _userAccepted = true; } else { _resellerAccepted = true; }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        backgroundColor: _navy,
        body: Center(child: CircularProgressIndicator()),
      );
    }
    if (_role == 'selector') {
      return RolePicker(onSelected: (role) => setState(() => _role = role));
    }
    if (_role == 'admin') {
      return AdminDemoScreen(onSwitchRole: () => setState(() => _role = 'selector'));
    }
    if (_role == 'reseller') {
      if (!_resellerAccepted) {
        return RulesScreen(
          reseller: true,
          onAccept: () => _acceptRules('reseller'),
          onSwitchRole: () => setState(() => _role = 'selector'),
        );
      }
      return ResellerDemoScreen(onSwitchRole: () => setState(() => _role = 'selector'));
    }
    if (!_userAccepted) {
      return RulesScreen(
        reseller: false,
        onAccept: () => _acceptRules('user'),
        onSwitchRole: () => setState(() => _role = 'selector'),
      );
    }
    return UserShell(
      themeMode: widget.themeMode,
      onThemeChanged: widget.onThemeChanged,
      onSwitchRole: () => setState(() => _role = 'selector'),
    );
  }
}

class RolePicker extends StatelessWidget {
  const RolePicker({required this.onSelected, super.key});
  final ValueChanged<String> onSelected;
  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: _navy,
    body: SafeArea(child: SingleChildScrollView(child: Padding(
      padding: const EdgeInsets.all(22),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        const SizedBox(height: 24),
        const Icon(Icons.shield_rounded, color: _blue, size: 46),
        const SizedBox(height: 18),
        const Text('VPN TI MBI', style: TextStyle(fontSize: 25, fontWeight: FontWeight.w900)),
        const SizedBox(height: 8),
        const Text('Choisir un espace de démonstration', style: TextStyle(color: _muted)),
        const SizedBox(height: 24),
        _roleButton(context, Icons.person, 'User', 'Espace client', 'user'),
        const SizedBox(height: 12),
        _roleButton(context, Icons.store, 'Revendeur', 'Espace revendeur', 'reseller'),
        const SizedBox(height: 12),
        _roleButton(context, Icons.admin_panel_settings, 'Admin', 'Panneau de démonstration', 'admin'),
        const SizedBox(height: 20),
        const _DemoNote(),
      ]),
    ))),
  );

  Widget _roleButton(BuildContext context, IconData icon, String title, String detail, String role) =>
    SizedBox(width: double.infinity, child: Card(
      color: _panel,
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 17, vertical: 8),
        leading: Icon(icon, color: _blue, size: 28),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
        subtitle: Text(detail, style: const TextStyle(color: _muted)),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => onSelected(role),
      ),
    ));
}

class RulesScreen extends StatelessWidget {
  const RulesScreen({required this.reseller, required this.onAccept, required this.onSwitchRole, super.key});
  final bool reseller;
  final VoidCallback onAccept;
  final VoidCallback onSwitchRole;

  @override
  Widget build(BuildContext context) {
    final title = reseller ? 'Règles revendeur' : 'Règles d’utilisation';
    return Scaffold(
      backgroundColor: _navy,
      body: SafeArea(child: CustomScrollView(slivers: [
        SliverPadding(padding: const EdgeInsets.fromLTRB(20, 28, 20, 28), sliver: SliverList(delegate: SliverChildListDelegate([
          const Icon(Icons.shield_rounded, color: _blue, size: 48),
          const SizedBox(height: 18),
          const Text('VPN TI MBI', style: TextStyle(fontSize: 23, fontWeight: FontWeight.w900)),
          const SizedBox(height: 7),
          Text(title, style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w800)),
          const SizedBox(height: 10),
          const Text('Lis ces règles avant d’entrer. Tu dois les accepter pour continuer.', style: TextStyle(color: _muted, height: 1.5)),
          const SizedBox(height: 20),
          if (!reseller) ...[
            _ruleCard(Icons.block, 'Torrent interdit', 'Le téléchargement et le partage par BitTorrent / Torrent sont interdits.'),
            _ruleCard(Icons.copyright, 'Respect des droits', 'Ne partage pas de contenus protégés sans autorisation.'),
            _ruleCard(Icons.warning_amber, 'En cas de non-respect', 'Le compte peut être ralenti, suspendu ou fermé après vérification. Les remboursements suivent les conditions de vente et la loi applicable.'),
          ] else ...[
            _ruleCard(Icons.lock, 'Vente en privé seulement', 'Tu dois présenter et vendre les offres en conversation privée.'),
            _ruleCard(Icons.public_off, 'Pas de publicité publique', 'Interdiction de publier les offres VPN publiquement sur Facebook ou sur d’autres réseaux.'),
            _ruleCard(Icons.campaign_outlined, 'Pas de publication boostée', 'Interdiction de payer pour booster ou sponsoriser une publication.'),
            _ruleCard(Icons.phone_android, 'Pas de noms d’opérateurs', 'Ne cite pas publiquement les noms des opérateurs téléphoniques.'),
            _ruleCard(Icons.text_fields, 'Mots interdits dans les offres', 'N’utilise pas les mots « illimité », « gratuit » ou « faille ».'),
            _ruleCard(Icons.gavel, 'Sanction', 'En cas de violation confirmée, l’Admin peut couper ton panneau et geler ton stock disponible. Le solde et l’historique restent conservés.'),
          ],
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: _orange.withValues(alpha: .10), borderRadius: BorderRadius.circular(14), border: Border.all(color: _orange.withValues(alpha: .3))),
            child: const Text('Version de démonstration : ton acceptation est enregistrée sur ce téléphone uniquement. Elle ne remplace pas encore l’enregistrement sécurisé sur le serveur.', style: TextStyle(color: _orange, fontSize: 11, height: 1.5)),
          ),
          const SizedBox(height: 18),
          SizedBox(width: double.infinity, height: 52, child: FilledButton(
            onPressed: onAccept,
            style: FilledButton.styleFrom(backgroundColor: _blue, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))),
            child: const Text('J’accepte', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 15)),
          )),
          const SizedBox(height: 8),
          Center(child: TextButton(onPressed: onSwitchRole, child: const Text('Changer d’espace de démonstration'))),
        ]))),
      ])),
    );
  }

  static Widget _ruleCard(IconData icon, String title, String detail) => Container(
    margin: const EdgeInsets.only(bottom: 11),
    padding: const EdgeInsets.all(15),
    decoration: BoxDecoration(color: _panel, borderRadius: BorderRadius.circular(17), border: Border.all(color: const Color(0xFF203A59))),
    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Icon(icon, color: _blue, size: 22),
      const SizedBox(width: 12),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
        const SizedBox(height: 5),
        Text(detail, style: const TextStyle(color: _muted, fontSize: 12, height: 1.45)),
      ])),
    ]),
  );
}

class ResellerDemoScreen extends StatelessWidget {
  const ResellerDemoScreen({required this.onSwitchRole, super.key});
  final VoidCallback onSwitchRole;
  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: _navy,
    appBar: AppBar(
      backgroundColor: _navy,
      title: const Text('Espace Revendeur'),
      actions: [IconButton(onPressed: onSwitchRole, icon: const Icon(Icons.swap_horiz), tooltip: 'Changer d’espace')],
    ),
    body: ListView(padding: const EdgeInsets.all(18), children: [
      const _DemoNote(),
      const SizedBox(height: 14),
      _demoMetric('Mon stock restant', '40 Go', Icons.inventory_2),
      _demoMetric('Stock gelé', '5 Go', Icons.lock_clock),
      _demoMetric('Clients créés', '12', Icons.people),
      const SizedBox(height: 12),
      const Text('Mes activités (exemple)', style: TextStyle(fontWeight: FontWeight.w800)),
      const Card(color: _panel, child: ListTile(title: Text('Client DEMO-001'), subtitle: Text('Recharge illustrative • 5 Go'), trailing: Text('Exemple'))),
    ]),
  );

  Widget _demoMetric(String label, String value, IconData icon) => Card(
    color: _panel,
    child: ListTile(leading: Icon(icon, color: _blue), title: Text(label), trailing: Text(value, style: const TextStyle(fontWeight: FontWeight.w900))),
  );
}

class AdminDemoScreen extends StatelessWidget {
  const AdminDemoScreen({required this.onSwitchRole, super.key});
  final VoidCallback onSwitchRole;
  @override
  Widget build(BuildContext context) => DefaultTabController(
    length: 2,
    child: Scaffold(
      backgroundColor: _navy,
      appBar: AppBar(
        backgroundColor: _navy,
        title: const Text('Panneau Admin'),
        actions: [IconButton(onPressed: onSwitchRole, icon: const Icon(Icons.swap_horiz), tooltip: 'Changer d’espace')],
        bottom: const TabBar(tabs: [Tab(text: 'Clients'), Tab(text: 'Alertes du Gardien')]),
      ),
      body: const TabBarView(children: [_AdminClientsTab(), _GuardianAlertsTab()]),
    ),
  );
}

class _AdminClientsTab extends StatelessWidget {
  const _AdminClientsTab();
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(16), children: [
    const Text('Clients et origine', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
    const SizedBox(height: 8),
    _client('CLIENT-001', 'Amina Démo', 'Revendeur K-MBI (REV-001)'),
    _client('CLIENT-002', 'Jean Démo', 'Revendeur Central (REV-002)'),
    _client('CLIENT-003', 'Paul Démo', 'Créé par Admin'),
    const _DemoNote(),
  ]);

  Widget _client(String id, String name, String creator) => Card(
    color: _panel,
    margin: const EdgeInsets.only(bottom: 10),
    child: ListTile(
      leading: const CircleAvatar(backgroundColor: Color(0x2236D995), child: Icon(Icons.person, color: _green)),
      title: Text(name, style: const TextStyle(fontWeight: FontWeight.w800)),
      subtitle: Text('$id\nCréé par : $creator', style: const TextStyle(color: _muted, height: 1.5, fontSize: 11)),
      isThreeLine: true,
    ),
  );
}

class _GuardianAlertsTab extends StatelessWidget {
  const _GuardianAlertsTab();
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(16), children: const [
    Text('Alertes de démonstration', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
    SizedBox(height: 8),
    _AlertCard(title: 'Compte suspect Torrent', detail: 'CLIENT-001 • Activité BitTorrent détectée • À vérifier', status: 'À examiner', color: _orange, icon: Icons.warning_amber),
    _AlertCard(title: 'Compte ralenti', detail: 'CLIENT-014 • Débit réduit après plusieurs signaux', status: 'Ralentissement', color: _orange, icon: Icons.speed),
    _AlertCard(title: 'Compte suspendu', detail: 'CLIENT-022 • Accès VPN coupé dans cet exemple', status: 'Suspendu', color: Colors.redAccent, icon: Icons.block),
    _AlertCard(title: 'Revendeur sanctionné', detail: 'REV-002 • Panneau coupé • Stock disponible gelé (exemple)', status: 'Stock gelé', color: Colors.redAccent, icon: Icons.lock),
    _DemoNote(),
  ]);
}

class _AlertCard extends StatelessWidget {
  const _AlertCard({required this.title, required this.detail, required this.status, required this.color, required this.icon});
  final String title, detail, status;
  final Color color;
  final IconData icon;
  @override
  Widget build(BuildContext context) => Card(
    color: _panel,
    margin: const EdgeInsets.only(bottom: 10),
    child: ListTile(
      leading: Icon(icon, color: color, size: 26),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
      subtitle: Padding(padding: const EdgeInsets.only(top: 5), child: Text(detail, style: const TextStyle(color: _muted, fontSize: 11, height: 1.4))),
      trailing: Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5), decoration: BoxDecoration(color: color.withValues(alpha: .12), borderRadius: BorderRadius.circular(12)), child: Text(status, style: TextStyle(color: color, fontSize: 9, fontWeight: FontWeight.w800))),
      isThreeLine: true,
    ),
  );
}

class UserShell extends StatefulWidget {
  const UserShell({required this.themeMode, required this.onThemeChanged, required this.onSwitchRole, super.key});
  final ThemeMode themeMode;
  final ValueChanged<ThemeMode> onThemeChanged;
  final VoidCallback onSwitchRole;
  @override
  State<UserShell> createState() => _UserShellState();
}

class _UserShellState extends State<UserShell> {
  int _tab = 0;
  bool _simulatedConnection = false, _sharePreview = false, _wifiPreview = false, _dnsAuto = true, _blockOutside = true;
  String _server = 'Auto';
  final List<String> _logs = ['[09:42:10] Application démarrée', '[09:42:11] Mode démonstration activé', '[09:42:12] Aucun serveur VPN connecté'];

  void _log(String message) => setState(() {
    _logs.add('[démo] $message');
    if (_logs.length > 100) _logs.removeAt(0);
  });
  void _notice(String message) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));

  @override
  Widget build(BuildContext context) {
    final pages = [_homePage(), _accountPage(), _sharePage(), _logsPage(), _settingsPage()];
    return Scaffold(
      body: SafeArea(child: IndexedStack(index: _tab, children: pages)),
      bottomNavigationBar: NavigationBar(
        height: 70, backgroundColor: const Color(0xFF0A1B30), indicatorColor: _blue.withValues(alpha: .22),
        selectedIndex: _tab, onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_rounded), label: 'Accueil'),
          NavigationDestination(icon: Icon(Icons.person_rounded), label: 'Compte'),
          NavigationDestination(icon: Icon(Icons.share_rounded), label: 'Partage'),
          NavigationDestination(icon: Icon(Icons.receipt_long_rounded), label: 'Logs'),
          NavigationDestination(icon: Icon(Icons.settings_rounded), label: 'Réglages'),
        ],
      ),
    );
  }

  Widget _page(List<Widget> children) => CustomScrollView(
    physics: const BouncingScrollPhysics(),
    slivers: [SliverPadding(padding: const EdgeInsets.fromLTRB(18, 16, 18, 28), sliver: SliverList(delegate: SliverChildListDelegate(children)))],
  );

  Widget _header({String subtitle = 'Espace utilisateur'}) => Row(children: [
    Container(width: 46, height: 46, decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFF607BFF), Color(0xFF7955D9)]), borderRadius: BorderRadius.circular(15)), child: const Icon(Icons.shield_rounded, color: Colors.white, size: 27)),
    const SizedBox(width: 11),
    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('VPN TI MBI', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
      Text(subtitle, style: const TextStyle(color: _muted, fontSize: 11)),
    ])),
    IconButton(tooltip: 'Notifications', onPressed: () => _notice('Aucune nouvelle notification (démo).'), icon: const Icon(Icons.notifications_none_rounded)),
    Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7), decoration: BoxDecoration(color: _panel, borderRadius: BorderRadius.circular(30), border: Border.all(color: const Color(0xFF29415F))), child: const Row(children: [Icon(Icons.circle, color: _orange, size: 8), SizedBox(width: 6), Text('Hors ligne', style: TextStyle(fontSize: 10))])),
  ]);

  Widget _homePage() => _page([
    _header(), const SizedBox(height: 20), _connectionCard(), const SizedBox(height: 15),
    _quotaCard(), const SizedBox(height: 15), _serverCard(), const SizedBox(height: 15),
    Row(children: [
      _smallCard(Icons.calendar_month_rounded, 'Expiration', '30 jours', _orange),
      const SizedBox(width: 11),
      _smallCard(Icons.verified_user_rounded, 'État du compte', 'Actif (démo)', _green),
    ]),
    const SizedBox(height: 17), _sectionLabel('ACTIVITÉ RÉCENTE'), const SizedBox(height: 9),
    _card(Column(children: const [
      _HistoryLine(icon: Icons.card_giftcard_rounded, title: 'Compte de démonstration', detail: 'Aucune recharge réelle', amount: '—'),
      Divider(height: 20),
      _HistoryLine(icon: Icons.shield_outlined, title: 'État VPN', detail: 'Aucune connexion active', amount: 'Hors ligne'),
    ])),
    const SizedBox(height: 16),
    const Center(child: Text('MAQUETTE DE TEST • DONNÉES FICTIVES', style: TextStyle(color: _muted, fontSize: 9, letterSpacing: 1))),
  ]);

  Widget _connectionCard() => Container(
    padding: const EdgeInsets.fromLTRB(20, 22, 20, 18),
    decoration: BoxDecoration(borderRadius: BorderRadius.circular(25), gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF172F50), Color(0xFF10223B), Color(0xFF182448)]), border: Border.all(color: const Color(0xFF29466C)), boxShadow: const [BoxShadow(color: Color(0x33000000), blurRadius: 20, offset: Offset(0, 9))]),
    child: Column(children: [
      Container(width: 78, height: 78, decoration: BoxDecoration(shape: BoxShape.circle, color: (_simulatedConnection ? _green : _blue).withValues(alpha: .14), border: Border.all(color: (_simulatedConnection ? _green : _blue).withValues(alpha: .6), width: 1.5)), child: Icon(_simulatedConnection ? Icons.shield_rounded : Icons.power_settings_new_rounded, color: _simulatedConnection ? _green : const Color(0xFF91A5FF), size: 39)),
      const SizedBox(height: 13),
      Text(_simulatedConnection ? 'Aperçu activé' : 'Votre protection vous attend', textAlign: TextAlign.center, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
      const SizedBox(height: 6),
      Text(_simulatedConnection ? 'Simulation visuelle uniquement.' : 'Choisissez un serveur puis testez le bouton.', textAlign: TextAlign.center, style: const TextStyle(color: Color(0xFFA9B8CB), fontSize: 11)),
      const SizedBox(height: 17),
      SizedBox(width: double.infinity, height: 49, child: FilledButton.icon(
        onPressed: () { setState(() => _simulatedConnection = !_simulatedConnection); _log(_simulatedConnection ? 'Simulation de connexion activée' : 'Simulation arrêtée'); },
        style: FilledButton.styleFrom(backgroundColor: _simulatedConnection ? const Color(0xFFB94758) : _blue, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))),
        icon: Icon(_simulatedConnection ? Icons.stop_rounded : Icons.power_settings_new_rounded),
        label: Text(_simulatedConnection ? 'Arrêter la simulation' : 'Connecter', style: const TextStyle(fontWeight: FontWeight.w800)),
      )),
      const SizedBox(height: 9),
      const Text('Aucune connexion VPN réelle dans cette version', style: TextStyle(color: Color(0xFF8194AC), fontSize: 9)),
    ]),
  );

  Widget _quotaCard() => _card(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Row(children: const [Expanded(child: Text('MON FORFAIT INTERNET', style: TextStyle(color: _muted, fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 1))), Icon(Icons.data_usage_rounded, color: _blue)]),
    const SizedBox(height: 11),
    Row(crossAxisAlignment: CrossAxisAlignment.end, children: const [
      Text('12,5', style: TextStyle(fontSize: 33, fontWeight: FontWeight.w900)),
      Padding(padding: EdgeInsets.only(left: 6, bottom: 6), child: Text('Go restants', style: TextStyle(color: Color(0xFFB3C1D2), fontSize: 11))),
      Spacer(),
      Padding(padding: EdgeInsets.only(bottom: 6), child: Text('sur 20 Go', style: TextStyle(color: _muted, fontSize: 10))),
    ]),
    const SizedBox(height: 11),
    ClipRRect(borderRadius: BorderRadius.circular(20), child: const LinearProgressIndicator(value: .625, minHeight: 8, backgroundColor: Color(0xFF263B55), valueColor: AlwaysStoppedAnimation(_blue))),
    const SizedBox(height: 11),
    Row(children: const [Icon(Icons.trending_down_rounded, color: _green, size: 16), SizedBox(width: 5), Text('7,5 Go consommés', style: TextStyle(color: Color(0xFFB3C1D2), fontSize: 10)), Spacer(), Text('62,5 %', style: TextStyle(color: Color(0xFF9EAEFF), fontWeight: FontWeight.w700, fontSize: 10))]),
  ]));

  Widget _serverCard() => _card(Row(children: [
    Container(width: 40, height: 40, decoration: BoxDecoration(color: const Color(0xFF243A58), borderRadius: BorderRadius.circular(12)), child: const Icon(Icons.public_rounded, color: Color(0xFF91A5FF))),
    const SizedBox(width: 10),
    const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('Serveur VPN', style: TextStyle(fontWeight: FontWeight.w700)), SizedBox(height: 3), Text('Sélection automatique', style: TextStyle(color: _muted, fontSize: 10))])),
    TextButton(onPressed: _chooseServer, child: Row(children: [Text(_server, style: const TextStyle(fontWeight: FontWeight.w800)), const Icon(Icons.keyboard_arrow_down_rounded, size: 18)])),
  ]));

  Future<void> _chooseServer() async {
    const servers = ['Auto', 'Allemagne', 'France', 'Pays-Bas', 'Royaume-Uni', 'États-Unis', 'Canada', 'Singapour', 'Japon'];
    final choice = await showModalBottomSheet<String>(context: context, backgroundColor: _panel, showDragHandle: true, builder: (context) => SafeArea(child: ListView(shrinkWrap: true, children: [
      const Padding(padding: EdgeInsets.fromLTRB(20, 8, 20, 12), child: Text('Choisir un serveur (démo)', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold))),
      ...servers.map((server) => ListTile(leading: Icon(server == 'Auto' ? Icons.auto_awesome : Icons.public, color: _blue), title: Text(server), subtitle: Text(server == 'Auto' ? 'Sélection automatique' : 'Serveur illustratif — non connecté'), trailing: server == _server ? const Icon(Icons.check_circle, color: _green) : null, onTap: () => Navigator.pop(context, server))),
    ])));
    if (choice != null) { setState(() => _server = choice); _log('Serveur sélectionné : $choice (démo)'); }
  }

  Widget _accountPage() => _page([
    _header(subtitle: 'Mon compte'), const SizedBox(height: 20),
    _card(Row(children: [
      const CircleAvatar(radius: 27, backgroundColor: Color(0x3336D995), child: Text('UT', style: TextStyle(color: Color(0xFFB8C5FF), fontWeight: FontWeight.bold))),
      const SizedBox(width: 13),
      const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('Utilisateur Démo', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)), SizedBox(height: 4), Text('Compte de démonstration', style: TextStyle(color: _muted, fontSize: 11))])),
      const _StatusPill(label: 'ACTIF', color: _green),
    ])),
    const SizedBox(height: 14), _sectionLabel('INFORMATIONS DU COMPTE'), const SizedBox(height: 8),
    _card(Column(children: [
      _detailRow('Identifiant HWID', 'DEMO-7A2F-91C4-XXXX', trailing: IconButton(icon: const Icon(Icons.copy_rounded, size: 18), onPressed: () => _notice('Identifiant fictif : copie non activée.'))),
      const Divider(height: 18), _detailRow('Quota total', '20 Go'),
      const Divider(height: 18), _detailRow('Quota restant', '12,5 Go'),
      const Divider(height: 18), _detailRow('Expiration', 'Dans 30 jours'),
      const Divider(height: 18), _detailRow('Code promo personnel', '—'),
    ])),
    const SizedBox(height: 14), _sectionLabel('RECHARGER MON COMPTE'), const SizedBox(height: 8),
    _card(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('Saisir un code de recharge', style: TextStyle(fontWeight: FontWeight.w700)),
      const SizedBox(height: 10),
      const TextField(decoration: InputDecoration(hintText: 'XXXX-XXXX-XXXX', prefixIcon: Icon(Icons.confirmation_number_outlined), border: OutlineInputBorder())),
      const SizedBox(height: 10),
      SizedBox(width: double.infinity, child: FilledButton(onPressed: () => _notice('Démo uniquement : aucun code ne sera accepté ni crédité.'), child: const Text('Vérifier le code'))),
      const SizedBox(height: 6),
      const Text('Les vrais codes seront vérifiés par le serveur sécurisé. Aucun Go ne sera ajouté ici.', style: TextStyle(color: _muted, fontSize: 10)),
    ])),
    const SizedBox(height: 14), _sectionLabel('PARRAINAGE ET TRANSFERT'), const SizedBox(height: 8),
    _card(Column(children: [
      ListTile(contentPadding: EdgeInsets.zero, leading: const Icon(Icons.card_giftcard, color: _orange), title: const Text('Code de parrainage'), subtitle: const Text('Création et bonus après connexion sécurisée.'), onTap: () => _notice('Parrainage non actif dans la maquette.')),
      const Divider(height: 10),
      ListTile(contentPadding: EdgeInsets.zero, leading: const Icon(Icons.swap_horiz_rounded, color: _blue), title: const Text('Transférer des Go'), subtitle: const Text('Transfert sécurisé non activé.'), onTap: () => _notice('Cloud Functions sera obligatoire pour transférer des Go.')),
    ])),
    const SizedBox(height: 12), const _DemoNote(),
  ]);

  Widget _sharePage() => _page([
    _header(subtitle: 'Partage de connexion'), const SizedBox(height: 18),
    _card(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: const [Icon(Icons.wifi_tethering_rounded, color: _blue), SizedBox(width: 9), Text('Partager ma connexion', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16))]),
      const SizedBox(height: 9),
      const Text('Aperçu des paramètres de partage. Les proxys ne démarrent pas réellement dans cette version.', style: TextStyle(color: _muted, fontSize: 11, height: 1.45)),
      const SizedBox(height: 14), _detailRow('Proxy HTTP', '44355'), const Divider(height: 18),
      _detailRow('Proxy SOCKS', '10808'), const Divider(height: 18), _detailRow('Adresse locale', 'À détecter sur Android'),
      const SizedBox(height: 12),
      SwitchListTile(contentPadding: EdgeInsets.zero, value: _sharePreview, onChanged: (v) { setState(() => _sharePreview = v); _log(v ? 'Aperçu partage activé' : 'Aperçu partage arrêté'); }, title: const Text('Activer le partage (aperçu)'), subtitle: const Text('Ne démarre aucun proxy réel.'), activeThumbColor: _green),
      SwitchListTile(contentPadding: EdgeInsets.zero, value: _wifiPreview, onChanged: (v) => setState(() => _wifiPreview = v), title: const Text('Partager via Wi-Fi'), subtitle: const Text('Réglage visuel uniquement.'), activeThumbColor: _green),
      Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: _orange.withValues(alpha: .10), borderRadius: BorderRadius.circular(12)), child: const Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Icon(Icons.info_outline, color: _orange, size: 18), SizedBox(width: 8), Expanded(child: Text('Le service Android de proxy et le routage du trafic seront développés et testés séparément.', style: TextStyle(fontSize: 10, height: 1.4)))])),
    ])),
    const SizedBox(height: 12), const _DemoNote(),
  ]);

  Widget _logsPage() => _page([
    _header(subtitle: 'Journal d’activité'), const SizedBox(height: 18),
    _card(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        const Expanded(child: Text('Événements récents', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16))),
        Text(_logs.length.toString(), style: const TextStyle(color: _muted)),
        IconButton(tooltip: 'Effacer', onPressed: () => setState(() => _logs.clear()), icon: const Icon(Icons.delete_outline_rounded)),
      ]),
      const Divider(height: 18),
      if (_logs.isEmpty) const Padding(padding: EdgeInsets.all(18), child: Center(child: Text('Aucun événement.', style: TextStyle(color: _muted)))),
      ..._logs.reversed.map((line) => Padding(padding: const EdgeInsets.symmetric(vertical: 7), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [const Icon(Icons.circle, size: 7, color: _blue), const SizedBox(width: 9), Expanded(child: Text(line, style: const TextStyle(fontSize: 11, height: 1.4)))]))),
      const SizedBox(height: 8),
      SizedBox(width: double.infinity, child: OutlinedButton.icon(onPressed: () => _notice('Partage des journaux indisponible dans cette maquette.'), icon: const Icon(Icons.share_outlined), label: const Text('Partager les logs'))),
    ])),
    const SizedBox(height: 12), const _DemoNote(),
  ]);

  Widget _settingsPage() => _page([
    _header(subtitle: 'Paramètres de l’application'), const SizedBox(height: 18),
    _sectionLabel('APPARENCE'), const SizedBox(height: 8),
    _card(Column(children: [
      _detailRow('Thème', widget.themeMode == ThemeMode.dark ? 'Sombre' : widget.themeMode == ThemeMode.light ? 'Clair' : 'Système'),
      const SizedBox(height: 10),
      SegmentedButton<ThemeMode>(segments: const [
        ButtonSegment(value: ThemeMode.system, icon: Icon(Icons.phone_android), label: Text('Système')),
        ButtonSegment(value: ThemeMode.light, icon: Icon(Icons.light_mode), label: Text('Clair')),
        ButtonSegment(value: ThemeMode.dark, icon: Icon(Icons.dark_mode), label: Text('Sombre')),
      ], selected: {widget.themeMode}, onSelectionChanged: (values) => widget.onThemeChanged(values.first)),
      const SizedBox(height: 10), _detailRow('Langue', 'Français'),
      Align(alignment: Alignment.centerLeft, child: TextButton(onPressed: () => _notice('La langue anglaise sera ajoutée dans une prochaine étape.'), child: const Text('English — bientôt disponible'))),
    ])),
    const SizedBox(height: 14), _sectionLabel('RÉSEAU ET SÉCURITÉ'), const SizedBox(height: 8),
    _card(Column(children: [
      SwitchListTile(contentPadding: EdgeInsets.zero, value: _dnsAuto, onChanged: (v) => setState(() => _dnsAuto = v), title: const Text('DNS automatique'), subtitle: const Text('Réglage local de démonstration.'), activeThumbColor: _green),
      if (!_dnsAuto) const TextField(decoration: InputDecoration(labelText: 'DNS personnalisé', hintText: '1.1.1.1')),
      const Divider(height: 10),
      SwitchListTile(contentPadding: EdgeInsets.zero, value: _blockOutside, onChanged: (v) => setState(() => _blockOutside = v), title: const Text('Bloquer le trafic hors VPN'), subtitle: const Text('Option non appliquée dans la maquette.'), activeThumbColor: _green),
    ])),
    const SizedBox(height: 14), _sectionLabel('ASSISTANCE'), const SizedBox(height: 8),
    _card(Column(children: [
      ListTile(contentPadding: EdgeInsets.zero, leading: const Icon(Icons.send_rounded, color: _blue), title: const Text('Communauté Telegram'), subtitle: const Text('Lien à confirmer avant publication.'), onTap: () => _notice('Lien Telegram non configuré.')),
      const Divider(height: 8),
      ListTile(contentPadding: EdgeInsets.zero, leading: const Icon(Icons.system_update_alt, color: _green), title: const Text('Vérifier les mises à jour'), onTap: () => _notice('Version de test à jour (information de démonstration).')),
      const Divider(height: 8),
      ListTile(contentPadding: EdgeInsets.zero, leading: const Icon(Icons.info_outline, color: _muted), title: const Text('À propos'), subtitle: const Text('VPN TI MBI • Version 0.3.0 (maquette)'), onTap: () => _notice('Application de démonstration VPN TI MBI.')),
    ])),
    const SizedBox(height: 14), _sectionLabel('ESPACE DE DÉMONSTRATION'), const SizedBox(height: 8),
    _card(ListTile(
      contentPadding: EdgeInsets.zero,
      leading: const Icon(Icons.swap_horiz_rounded, color: _blue),
      title: const Text('Changer d’espace'),
      subtitle: const Text('Passer à User, Revendeur ou Admin pour tester la maquette.'),
      trailing: const Icon(Icons.chevron_right),
      onTap: widget.onSwitchRole,
    )),
    const SizedBox(height: 12), const _DemoNote(),
  ]);

  Widget _smallCard(IconData icon, String title, String value, Color tint) => Expanded(child: _card(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Icon(icon, color: tint, size: 20), const SizedBox(height: 10),
    Text(title, style: const TextStyle(color: _muted, fontSize: 10)), const SizedBox(height: 4),
    Text(value, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
  ])));

  Widget _card(Widget child) => Container(
    width: double.infinity, padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(color: Theme.of(context).brightness == Brightness.dark ? _panel : Colors.white, borderRadius: BorderRadius.circular(20), border: Border.all(color: Theme.of(context).brightness == Brightness.dark ? const Color(0xFF203A59) : const Color(0xFFE0E7F0))),
    child: Material(color: Colors.transparent, child: child),
  );
  Widget _sectionLabel(String text) => Text(text, style: const TextStyle(color: _muted, fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 1));
  Widget _detailRow(String label, String value, {Widget? trailing}) => Row(children: [
    Expanded(child: Text(label, style: const TextStyle(color: _muted, fontSize: 11))),
    Flexible(child: Text(value, textAlign: TextAlign.end, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 11))),
    ?trailing,
  ]);
}

class _HistoryLine extends StatelessWidget {
  const _HistoryLine({required this.icon, required this.title, required this.detail, required this.amount});
  final IconData icon; final String title; final String detail; final String amount;
  @override
  Widget build(BuildContext context) => Row(children: [
    CircleAvatar(backgroundColor: _blue.withValues(alpha: .14), child: Icon(icon, color: const Color(0xFF91A5FF), size: 19)),
    const SizedBox(width: 10),
    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 11)),
      const SizedBox(height: 3), Text(detail, style: const TextStyle(color: _muted, fontSize: 10)),
    ])),
    Text(amount, style: const TextStyle(color: _muted, fontSize: 10, fontWeight: FontWeight.w700)),
  ]);
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.label, required this.color});
  final String label; final Color color;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
    decoration: BoxDecoration(color: color.withValues(alpha: .12), borderRadius: BorderRadius.circular(20)),
    child: Text(label, style: TextStyle(color: color, fontSize: 9, fontWeight: FontWeight.w900)),
  );
}

class _DemoNote extends StatelessWidget {
  const _DemoNote();
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(color: _orange.withValues(alpha: .09), borderRadius: BorderRadius.circular(13), border: Border.all(color: _orange.withValues(alpha: .22))),
    child: const Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Icon(Icons.warning_amber_rounded, color: _orange, size: 18), SizedBox(width: 8),
      Expanded(child: Text('Mode maquette : données fictives. Les recharges, bonus, transferts et connexions réels nécessiteront une validation sécurisée côté serveur.', style: TextStyle(fontSize: 10, height: 1.45))),
    ]),
  );
}
