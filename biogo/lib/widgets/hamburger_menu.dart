import 'package:biogo/login_page.dart';
import 'package:biogo/profile.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class HamburgerMenu extends StatefulWidget {
  final bool darkMode;
  final Function(bool) setDarkMode;
  final GlobalKey<ScaffoldState> scaffoldKey;
  final String username;
  final String? avatarUrl;

  const HamburgerMenu({
    super.key,
    required this.darkMode,
    required this.setDarkMode,
    required this.scaffoldKey,
    required this.username,
    required this.avatarUrl,
  });

  @override
  HamburgerMenuState createState() => HamburgerMenuState();
}

class HamburgerMenuState extends State<HamburgerMenu> {

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: widget.darkMode
          ? const Color.fromRGBO(32, 30, 80, 1.0)
          : Colors.white,
      child: Column(
        children: [
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                SizedBox(height: 20),
                ListTile(
                  title: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Image.asset(
                        'public/BioGoLogo.png',
                        height: 50,
                      ),
                      Text(
                        'BioGO',
                        style: GoogleFonts.montserrat(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: widget.darkMode ? Colors.white : Color(0xFF1A1A4B),
                        ),
                      ),
                      IconButton(
                        onPressed: () {
                          widget.scaffoldKey.currentState?.closeDrawer();
                        },
                        icon: Icon(Icons.close, size: 30),
                      )
                    ],
                  ),
                ),
                SizedBox(height: 20),
                ListTile(
                  title: Row(children: [
                    SizedBox(width: 15),
                    CircleAvatar(
                      backgroundColor: Color(0xffaceca1),
                      backgroundImage: widget.avatarUrl != null ? NetworkImage(widget.avatarUrl!) : null,
                      radius: 24.0,
                      child: widget.avatarUrl == null ? Text(widget.username[0]) : null,
                    ),
                    SizedBox(width: 15),
                    Text(
                      widget.username,
                      style: GoogleFonts.montserrat(
                        color: widget.darkMode ? Colors.white : Color(0xFF1A1A4B),
                      ),
                    ),
                  ]),
                  onTap: () {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (context) => ProfilePage(darkMode: widget.darkMode)),
                    );
                  },
                ),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 30),
                  child: Divider(),
                ),
                ListTile(
                  title: Row(
                    children: [
                      SizedBox(width: 15),
                      Icon(Icons.light_mode,
                          color: widget.darkMode
                              ? Colors.white
                              : Color(0xFF1A1A4B)),
                      Switch(
                        value: widget.darkMode,
                        onChanged: widget.setDarkMode,
                      ),
                      Icon(Icons.dark_mode,
                          color: widget.darkMode
                              ? Colors.white
                              : Color(0xFF1A1A4B)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(bottom: 32.0),
            child: ListTile(
              title: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Icon(Icons.logout, color: widget.darkMode ? Colors.white70 : Colors.black54),
                  SizedBox(width: 10),
                  Text(
                    'Logout',
                    style: GoogleFonts.montserrat(
                      color: widget.darkMode ? Colors.white70 : Colors.black54,
                      fontSize: 28,
                    ),
                  ),
                ],
              ),
              onTap: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => LoginPage())
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(bottom: 16.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Icon(Icons.copyright, color: widget.darkMode ? Colors.white70 : Colors.black54, size: 16),
                SizedBox(width: 5),
                Text(
                  '2025',
                  style: GoogleFonts.montserrat(
                    color: widget.darkMode ? Colors.white70 : Colors.black54,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
