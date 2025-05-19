import 'package:biogo/services/user_service.dart';
import 'package:biogo/widgets/hamburger_menu.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'loginPage.dart';
import 'home.dart';
import 'map.dart';
import 'camera.dart';
import 'ranking.dart';
import 'weeklyRanking.dart';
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
      home: LoginPage(), // Start with login
    );
  }
}

// The main app with navigation
class MainScreen extends StatefulWidget {
  @override
  _MainScreenState createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0;
  bool darkMode = false;
  String _username = '';
  int _rankingTabIndex = 0;

  Future<void> _fetchUsername() async {
    try {
      String name = await UserService.fetchUsername();
      setState(() {
        _username = name;
      });
    } catch (e) {
      print('Error fetching username: $e');
      setState(() {
        _username = 'Error';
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

  void _onRankingTabTapped(int index) {
    setState(() {
      _rankingTabIndex = index;
    });
  }

  Future<void> _fetchDarkMode() async {
    try {
      bool mode = await UserService.fetchDarkMode();
      setDarkMode(mode);
    } catch (e) {
      print('Error fetching dark mode: $e');
      setDarkMode(false);
    }
  }

  @override
  void initState() {
    super.initState();
    _fetchDarkMode();
    _fetchUsername();
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> _pages = [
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
      drawer: HamburgerMenu(darkMode: darkMode, setDarkMode: setDarkMode, scaffoldKey: _scaffoldKey, username: _username),
      body: Stack(
        children: [
          IndexedStack(
            index: _selectedIndex,
            children: _pages,
          ),

          // top app bar
          Align(
            alignment: Alignment.topCenter,
            child: Padding(
              padding: EdgeInsets.only(top: 10),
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
                    style: TextStyle(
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
