import 'package:flutter/material.dart';

import '../services/user_service.dart';

class HamburgerMenu extends StatefulWidget {
  final bool darkMode;
  final Function(bool) setDarkMode;
  final GlobalKey<ScaffoldState> scaffoldKey;
  final String username;

  const HamburgerMenu({super.key, required this.darkMode, required this.setDarkMode, required this.scaffoldKey, required this.username});

  @override
  _HamburgerMenuState createState() => _HamburgerMenuState();
}

class _HamburgerMenuState extends State<HamburgerMenu> {

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: widget.darkMode ? const Color.fromRGBO(32, 30, 80, 1.0) : Colors.white,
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
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: widget.darkMode ? Colors.white : Color(0xFF1A1A4B),
                  ),
                ),
                IconButton(
                  onPressed: () {
                    widget.scaffoldKey.currentState?.closeDrawer();
                  },
                  icon: Icon(Icons.close, size: 30)
                )
              ],
            ),
          ),
          SizedBox(height: 20),
          ListTile(
            title: Row(
              children: [
                SizedBox(width: 15),
                CircleAvatar(
                  backgroundColor: Color(0xffaceca1),
                  child: Text(widget.username[0]),
                ),
                SizedBox(width: 15),
                Text(
                  widget.username,
                  style: TextStyle(
                    color: widget.darkMode ? Colors.white : Color(0xFF1A1A4B),
                  ),
                ),
              ]
            ),
            onTap: () {
              print("open profile page");
            },
          ),
          Padding(padding: EdgeInsets.symmetric(horizontal: 30), child: Divider()),
          ListTile(
            title: Row(
              children: [
                SizedBox(width: 15),
                Icon(Icons.dark_mode),
                Switch(
                  value: widget.darkMode,
                  onChanged: widget.setDarkMode,
                ),
                Icon(Icons.light_mode),
              ],
            ),
            onTap: () {
              Navigator.pushNamed(context, '/settings');
            },
          ),

        ],
      ),
    );
  }
}
