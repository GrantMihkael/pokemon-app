import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'config.dart';
import 'services/api_service.dart';
import 'utils/session_manager.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/register_screen.dart';
import 'screens/players/player_list_screen.dart';
import 'screens/monsters/monster_list_screen.dart';
import 'screens/monsters/add_monster_screen.dart';
import 'screens/catch/catch_monster_screen.dart';
import 'screens/leaderboard/leaderboard_screen.dart';
import 'screens/ec2/ec2_control_screen.dart';
import 'widgets/app_chrome.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final apiService = ApiService(baseUrl: AppConfig.baseUrl);

    return MaterialApp(
      title: 'Pokemon School Project',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppPalette.ocean,
          primary: AppPalette.ocean,
          secondary: AppPalette.coral,
          surface: AppPalette.card,
        ),
        scaffoldBackgroundColor: AppPalette.sand,
        textTheme: GoogleFonts.spaceGroteskTextTheme(),
        appBarTheme: AppBarTheme(
          centerTitle: false,
          backgroundColor: Colors.transparent,
          foregroundColor: AppPalette.deepTeal,
          elevation: 0,
          titleTextStyle: GoogleFonts.spaceGrotesk(
            color: AppPalette.deepTeal,
            fontWeight: FontWeight.w700,
            fontSize: 22,
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppPalette.ocean,
            foregroundColor: Colors.white,
            minimumSize: const Size(double.infinity, 52),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white.withValues(alpha: 0.85),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
        ),
      ),
      home: AuthGate(apiService: apiService),
      routes: {
        RegisterScreen.routeName: (context) => RegisterScreen(apiService: apiService),
      },
    );
  }
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key, required this.apiService});

  final ApiService apiService;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<int?>(
      future: SessionManager.getPlayerId(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return LoginScreen(apiService: apiService);
        }
        return HomeScreen(apiService: apiService, loggedInPlayerId: snapshot.data!);
      },
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.apiService,
    required this.loggedInPlayerId,
  });

  final ApiService apiService;
  final int loggedInPlayerId;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _showCards = false;

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 120), () {
      if (mounted) {
        setState(() => _showCards = true);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text('Trainer Hub #${widget.loggedInPlayerId}'),
        actions: [
          IconButton(
            onPressed: () async {
              await SessionManager.clearSession();
              if (context.mounted) {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (_) => LoginScreen(apiService: widget.apiService)),
                  (route) => false,
                );
              }
            },
            icon: const Icon(Icons.logout),
          )
        ],
      ),
      body: AtmosphereBackground(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 100, 16, 24),
          children: [
            const SoftPanel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Choose Your Mission',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: AppPalette.deepTeal),
                  ),
                  SizedBox(height: 8),
                  Text('Everything is connected to your API and database setup.'),
                ],
              ),
            ),
            const SizedBox(height: 14),
            _FeatureTile(
              visible: _showCards,
              index: 0,
              title: 'A. Players CRUD',
              subtitle: 'Register, login, update, delete players',
              icon: Icons.person_outline,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => PlayerListScreen(apiService: widget.apiService)),
              ),
            ),
            _FeatureTile(
              visible: _showCards,
              index: 1,
              title: 'B. Monsters CRUD',
              subtitle: 'Manage spawn points and monster details',
              icon: Icons.catching_pokemon,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => MonsterListScreen(apiService: widget.apiService)),
              ),
            ),
            _FeatureTile(
              visible: _showCards,
              index: 2,
              title: 'Add Monster',
              subtitle: 'Quick create a new monster location',
              icon: Icons.add_location_alt_outlined,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => AddMonsterScreen(apiService: widget.apiService)),
              ),
            ),
            _FeatureTile(
              visible: _showCards,
              index: 3,
              title: 'C. Catch Monster',
              subtitle: 'Use GPS to catch nearby monsters',
              icon: Icons.radar,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => CatchMonsterScreen(
                    apiService: widget.apiService,
                    playerId: widget.loggedInPlayerId,
                  ),
                ),
              ),
            ),
            _FeatureTile(
              visible: _showCards,
              index: 4,
              title: 'D. Leaderboard',
              subtitle: 'See top 10 monster hunters',
              icon: Icons.leaderboard,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => LeaderboardScreen(apiService: widget.apiService)),
              ),
            ),
            _FeatureTile(
              visible: _showCards,
              index: 5,
              title: 'E. EC2 Control',
              subtitle: 'Start, stop, and monitor test instance',
              icon: Icons.cloud_circle_outlined,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => EC2ControlScreen(apiService: widget.apiService)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FeatureTile extends StatelessWidget {
  const _FeatureTile({
    required this.visible,
    required this.index,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });

  final bool visible;
  final int index;
  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final delay = (index + 1) * 90;
    return TweenAnimationBuilder<double>(
      duration: Duration(milliseconds: 340 + delay),
      curve: Curves.easeOutCubic,
      tween: Tween(begin: 0, end: visible ? 1 : 0),
      builder: (context, value, child) {
        return Transform.translate(
          offset: Offset(0, (1 - value) * 16),
          child: Opacity(opacity: value, child: child),
        );
      },
      child: Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: SoftPanel(
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppPalette.ocean.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: AppPalette.ocean),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                      const SizedBox(height: 3),
                      Text(subtitle, style: TextStyle(color: Colors.grey.shade700)),
                    ],
                  ),
                ),
                const Icon(Icons.arrow_forward_ios_rounded, size: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
