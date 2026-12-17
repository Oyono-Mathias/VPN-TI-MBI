// Écran Accueil User de démonstration.
// Les chiffres et le bouton de connexion sont simulés : aucun VPN ni Firebase.
import 'package:flutter/material.dart';

void main() {
  runApp(const VpnTiMbiApp());
}

class VpnTiMbiApp extends StatelessWidget {
  const VpnTiMbiApp({super.key});

  @override
  Widget build(BuildContext context) {
    const navy = Color(0xFF071426);
    const card = Color(0xFF10243D);
    const blue = Color(0xFF5875FF);

    return MaterialApp(
      title: 'VPN TI MBI',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: navy,
        colorScheme: ColorScheme.fromSeed(
          seedColor: blue,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: const UserHomeScreen(cardColor: card, accentColor: blue),
    );
  }
}

class UserHomeScreen extends StatefulWidget {
  const UserHomeScreen({
    required this.cardColor,
    required this.accentColor,
    super.key,
  });

  final Color cardColor;
  final Color accentColor;

  @override
  State<UserHomeScreen> createState() => _UserHomeScreenState();
}

class _UserHomeScreenState extends State<UserHomeScreen> {
  int _selectedTab = 0;
  bool _simulationActive = false;
  String _selectedServer = 'Auto';

  static const _tabs = ['Accueil', 'Compte', 'Partage', 'Logs', 'Réglages'];
  static const _icons = [
    Icons.home_rounded,
    Icons.person_rounded,
    Icons.share_rounded,
    Icons.receipt_long_rounded,
    Icons.settings_rounded,
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: _selectedTab == 0
            ? _buildHome()
            : _buildComingSoon(_tabs[_selectedTab]),
      ),
      bottomNavigationBar: NavigationBar(
        height: 72,
        backgroundColor: const Color(0xFF0A1B30),
        indicatorColor: widget.accentColor.withValues(alpha: 0.20),
        selectedIndex: _selectedTab,
        onDestinationSelected: (index) {
          setState(() => _selectedTab = index);
        },
        destinations: List.generate(
          _tabs.length,
          (index) => NavigationDestination(
            icon: Icon(_icons[index]),
            selectedIcon: Icon(_icons[index], color: const Color(0xFF8EA2FF)),
            label: _tabs[index],
          ),
        ),
      ),
    );
  }

  Widget _buildHome() {
    return CustomScrollView(
      physics: const BouncingScrollPhysics(),
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              _buildHeader(),
              const SizedBox(height: 24),
              _buildConnectionCard(),
              const SizedBox(height: 18),
              _buildQuotaCard(),
              const SizedBox(height: 18),
              _buildServerCard(),
              const SizedBox(height: 18),
              _buildInfoRow(),
              const SizedBox(height: 16),
              const Center(
                child: Text(
                  'MAQUETTE DE TEST • DONNÉES FICTIVES',
                  style: TextStyle(
                    color: Color(0xFF71839A),
                    fontSize: 10,
                    letterSpacing: 1.1,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ]),
          ),
        ),
      ],
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF607BFF), Color(0xFF7955D9)],
            ),
            borderRadius: BorderRadius.circular(16),
          ),
          child: const Icon(Icons.shield_rounded, color: Colors.white, size: 28),
        ),
        const SizedBox(width: 12),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'VPN TI MBI',
                style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
              ),
              SizedBox(height: 2),
              Text(
                'Espace utilisateur',
                style: TextStyle(color: Color(0xFF9AABC0), fontSize: 12),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
          decoration: BoxDecoration(
            color: const Color(0xFF172B45),
            borderRadius: BorderRadius.circular(30),
            border: Border.all(color: const Color(0xFF29415F)),
          ),
          child: const Row(
            children: [
              Icon(Icons.circle, color: Color(0xFFFFB454), size: 8),
              SizedBox(width: 7),
              Text('Hors ligne', style: TextStyle(fontSize: 11)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildConnectionCard() {
    final active = _simulationActive;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF172F50), Color(0xFF10223B), Color(0xFF182448)],
        ),
        border: Border.all(color: const Color(0xFF29466C)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x33000000),
            blurRadius: 22,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            width: 82,
            height: 82,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: (active ? const Color(0xFF36D995) : widget.accentColor)
                  .withValues(alpha: 0.13),
              border: Border.all(
                color: (active ? const Color(0xFF36D995) : widget.accentColor)
                    .withValues(alpha: 0.55),
                width: 1.5,
              ),
            ),
            child: Icon(
              active ? Icons.shield_rounded : Icons.power_settings_new_rounded,
              size: 40,
              color: active ? const Color(0xFF54E6A7) : const Color(0xFF91A5FF),
            ),
          ),
          const SizedBox(height: 15),
          Text(
            active ? 'Simulation activée' : 'Votre protection vous attend',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 7),
          Text(
            active
                ? 'Ceci est uniquement un aperçu visuel.'
                : 'Appuyez pour tester le bouton de connexion.',
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Color(0xFFA9B8CB),
              fontSize: 12,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: FilledButton.icon(
              onPressed: () {
                setState(() => _simulationActive = !_simulationActive);
              },
              style: FilledButton.styleFrom(
                backgroundColor: active
                    ? const Color(0xFFB94758)
                    : widget.accentColor,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              icon: Icon(
                active ? Icons.stop_rounded : Icons.power_settings_new_rounded,
              ),
              label: Text(
                active ? 'Arrêter la simulation' : 'Connecter',
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'Aucune connexion VPN réelle dans cette version',
            style: TextStyle(color: Color(0xFF8194AC), fontSize: 10),
          ),
        ],
      ),
    );
  }

  Widget _buildQuotaCard() {
    return Container(
      padding: const EdgeInsets.all(19),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'MON FORFAIT INTERNET',
                  style: TextStyle(
                    color: Color(0xFF9AABC0),
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1,
                  ),
                ),
              ),
              Icon(Icons.data_usage_rounded,
                  color: widget.accentColor, size: 20),
            ],
          ),
          const SizedBox(height: 13),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              const Text(
                '12,5',
                style: TextStyle(fontSize: 34, fontWeight: FontWeight.w900),
              ),
              const Padding(
                padding: EdgeInsets.only(left: 6, bottom: 6),
                child: Text(
                  'Go restants',
                  style: TextStyle(color: Color(0xFFB3C1D2), fontSize: 12),
                ),
              ),
              const Spacer(),
              const Padding(
                padding: EdgeInsets.only(bottom: 6),
                child: Text(
                  'sur 20 Go',
                  style: TextStyle(color: Color(0xFF9AABC0), fontSize: 11),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: const LinearProgressIndicator(
              value: 0.625,
              minHeight: 9,
              backgroundColor: Color(0xFF263B55),
              valueColor: AlwaysStoppedAnimation(Color(0xFF617DFF)),
            ),
          ),
          const SizedBox(height: 13),
          const Row(
            children: [
              Icon(Icons.trending_down_rounded,
                  color: Color(0xFF56DDA4), size: 16),
              SizedBox(width: 6),
              Text(
                '7,5 Go consommés',
                style: TextStyle(color: Color(0xFFB3C1D2), fontSize: 11),
              ),
              Spacer(),
              Text(
                '62,5 %',
                style: TextStyle(
                  color: Color(0xFF9EAEFF),
                  fontWeight: FontWeight.w700,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildServerCard() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 17, vertical: 15),
      decoration: _cardDecoration(),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: const Color(0xFF243A58),
              borderRadius: BorderRadius.circular(13),
            ),
            child: const Icon(Icons.public_rounded, color: Color(0xFF91A5FF)),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Serveur VPN',
                    style: TextStyle(fontWeight: FontWeight.w700)),
                SizedBox(height: 3),
                Text('Sélection automatique',
                    style: TextStyle(color: Color(0xFF8FA2B9), fontSize: 11)),
              ],
            ),
          ),
          PopupMenuButton<String>(
            initialValue: _selectedServer,
            onSelected: (value) => setState(() => _selectedServer = value),
            color: const Color(0xFF1A304B),
            itemBuilder: (context) => const [
              PopupMenuItem(value: 'Auto', child: Text('Auto (conseillé)')),
              PopupMenuItem(value: 'France', child: Text('France (démo)')),
              PopupMenuItem(value: 'Allemagne', child: Text('Allemagne (démo)')),
            ],
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
              decoration: BoxDecoration(
                color: const Color(0xFF263B5A),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Text(
                    _selectedServer,
                    style: const TextStyle(
                      color: Color(0xFFB8C5FF),
                      fontWeight: FontWeight.w800,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(width: 5),
                  const Icon(Icons.keyboard_arrow_down_rounded, size: 18),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow() {
    return Row(
      children: [
        Expanded(
          child: _smallInfoCard(
            icon: Icons.calendar_month_rounded,
            title: 'Expiration',
            value: '30 jours',
            tint: const Color(0xFFFFBD69),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _smallInfoCard(
            icon: Icons.speed_rounded,
            title: 'État du compte',
            value: 'Actif',
            tint: const Color(0xFF55DDA2),
          ),
        ),
      ],
    );
  }

  Widget _smallInfoCard({
    required IconData icon,
    required String title,
    required String value,
    required Color tint,
  }) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: tint, size: 20),
          const SizedBox(height: 11),
          Text(title,
              style: const TextStyle(color: Color(0xFF91A3B9), fontSize: 10)),
          const SizedBox(height: 4),
          Text(value,
              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
        ],
      ),
    );
  }

  BoxDecoration _cardDecoration() {
    return BoxDecoration(
      color: widget.cardColor,
      borderRadius: BorderRadius.circular(21),
      border: Border.all(color: const Color(0xFF203A59)),
    );
  }

  Widget _buildComingSoon(String title) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(_icons[_selectedTab],
                size: 48, color: const Color(0xFF91A5FF)),
            const SizedBox(height: 16),
            Text(title,
                style:
                    const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            const Text(
              'Cet écran sera construit dans une prochaine étape.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Color(0xFF9AABC0), height: 1.5),
            ),
            const SizedBox(height: 14),
            const Text(
              'Version maquette — aucune donnée réelle',
              style: TextStyle(color: Color(0xFF71839A), fontSize: 11),
            ),
          ],
        ),
      ),
    );
  }
}
