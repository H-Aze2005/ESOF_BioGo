import 'package:biogo/widgets/toggle_navigation.dart';
import 'package:flutter/material.dart';
import 'weekly_ranking.dart';
import 'all_time_ranking.dart';
import 'tags.dart';

class RankingPage extends StatefulWidget {
  final bool darkMode;

  const RankingPage({super.key, required this.darkMode});

  @override
  RankingPageState createState() => RankingPageState();
}

class RankingPageState extends State<RankingPage> {
  int _selectedTabIndex = 0; // Track the selected tab (0 for All Time, 1 for Weekly)

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: widget.darkMode ? const Color.fromRGBO(32, 30, 80, 1.0) : Colors.white,
            ),
          ),
          Column(
            children: [
              SizedBox(height: MediaQuery.of(context).padding.top + 55), // Adds space at the top
              Hero(
                tag: Tags.rankings,
                child: Column(
                  children: [
                    ToggleNavigation(
                      labels: ['All Time', 'Weekly'],
                      selectedIndex: _selectedTabIndex,
                      onIndexChanged: (index) {
                        setState(() {
                          _selectedTabIndex = index;
                        });
                      },
                      darkMode: widget.darkMode,
                    ),
                  ],
                ),
              ),

              // IndexedStack to switch between "All Time" and "Weekly" rankings
              Expanded(
                child: IndexedStack(
                  index: _selectedTabIndex,
                  children: [
                    // All Time Ranking Page
                    AllTimeRankingPage(darkMode: widget.darkMode),
                    // Weekly Ranking Page
                    WeeklyRankingPage(darkMode: widget.darkMode),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}