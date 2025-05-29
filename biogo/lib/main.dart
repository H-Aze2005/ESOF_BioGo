import 'package:biogo/auth_page.dart';
import 'package:biogo/services/user_service.dart';
import 'package:biogo/widgets/hamburger_menu.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:google_fonts/google_fonts.dart';
import 'firebase_options.dart';
import 'home.dart';
import 'map.dart';
import 'camera.dart';
import 'ranking.dart';
import 'weekly_ranking.dart';
import './widgets/bottom_menu.dart';
import 'package:biogo/services/weekly_reset_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  await checkAndResetWeeklyPoints();
  
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: FutureBuilder<bool>(
        future: UserService.isLoggedIn(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return CircularProgressIndicator();
          } else if (snapshot.hasData && snapshot.data == true) {
            return MainScreen(); // User is logged in
          } else {
            return AuthPage(); // User is not logged in
          }
        },
      ),
    );
  }
}

// The main app with navigation
class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  MainScreenState createState() => MainScreenState();
}

class MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0;
  bool darkMode = false;
  String _username = '';
  String? _avatarUrl;
  final int _rankingTabIndex = 0;

  Future<void> _fetchUserData() async {
    try {
      final name = await UserService.fetchUsername();
      final avatarUrl = await UserService.fetchAvatarUrl();

      setState(() {
        _username = name;
        _avatarUrl = avatarUrl;
      });
    } catch (e) {
      debugPrint('Error fetching username: $e');
      setState(() {
        _username = 'Error';
        _avatarUrl = null;
      });
    }
  }

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  void setDarkMode(bool newMode) {
    setState(() {
      darkMode = newMode;
    });
    UserService.updateDarkMode(newMode);
  }

  Future<void> _fetchDarkMode() async {
    try {
      bool mode = await UserService.fetchDarkMode();
      setDarkMode(mode);
    } catch (e) {
      debugPrint('Error fetching dark mode: $e');
      setDarkMode(false);
    }
  }

  @override
  void initState() {
    super.initState();
    _fetchDarkMode();
    _fetchUserData();
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> pages = [
      Home(isVisible: _selectedIndex == 0, darkMode: darkMode),
      CameraPage(isActive: _selectedIndex == 1, darkMode: darkMode),
      MapPage(darkMode: darkMode),
      IndexedStack(
        index: _rankingTabIndex,
        children: [
          RankingPage(darkMode: darkMode),
          WeeklyRankingPage(darkMode: darkMode),
        ],
      ),
    ];
    return Scaffold(
      key: _scaffoldKey,
      drawer: HamburgerMenu(
        darkMode: darkMode,
        setDarkMode: setDarkMode,
        scaffoldKey: _scaffoldKey,
        username: _username,
        avatarUrl: _avatarUrl,
      ),
      body: Stack(
        children: [
          IndexedStack(
            index: _selectedIndex,
            children: pages,
          ),

          // top app bar
          Align(
            alignment: Alignment.topCenter,
            child: Padding(
              padding: EdgeInsets.only(top: MediaQuery.of(context).padding.top + 5),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: Icon(Icons.menu),
                    onPressed: () {
                      _scaffoldKey.currentState?.openDrawer();
                    },
                    color: darkMode ? Colors.white : Color(0xFF1A1A4B),
                  ),
                  Text(
                    'BioGO',
                    style: GoogleFonts.montserrat(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: darkMode ? Colors.white : Color(0xFF1A1A4B),
                    ),
                  ),

                  SizedBox(width: 48), // Placeholder to balance the layout (same width as the icon button)
                ],
              ),
            ),
          ),

          // bottom app bar
          Align(
            alignment: Alignment.bottomCenter,
            child: MenuWidget(
              selectedIndex: _selectedIndex,
              onItemSelected: _onItemTapped,
              darkMode: darkMode,
            ),
          ),
        ],
      ),
    );
  }
}
