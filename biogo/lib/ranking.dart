import 'package:flutter/material.dart';
import 'weeklyRanking.dart';
import 'allTimeRanking.dart';
import 'tags.dart';

class RankingPage extends StatefulWidget {
  final bool darkMode;

  const RankingPage({super.key, required this.darkMode});

  @override
  _RankingPageState createState() => _RankingPageState();
}

class _RankingPageState extends State<RankingPage> {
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
              const SizedBox(height: 32), // Adds space at the top
              Hero(
                tag: Tags.rankings,
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        TextButton(
                          onPressed: () {
                            setState(() {
                              _selectedTabIndex = 0; // Switch to "All Time"
                            });
                          },
                          child: Text(
                            'All Time',
                            style: TextStyle(
                              fontSize: 24,
                              color: _selectedTabIndex == 0 ? Colors.black : Colors.grey[600],
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        TextButton(
                          onPressed: () {
                            setState(() {
                              _selectedTabIndex = 1; // Switch to "Weekly"
                            });
                          },
                          child: Text(
                            'Weekly',
                            style: TextStyle(
                              fontSize: 24,
                              color: _selectedTabIndex == 1 ? Colors.black : Colors.grey[600],
                            ),
                          ),
                        ),
                      ],
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        Container(
                          width: _selectedTabIndex == 0 ? MediaQuery.of(context).size.width * 0.3 : MediaQuery.of(context).size.width * 0.45,
                          height: 4,
                          color: _selectedTabIndex == 0 ? Colors.black : Colors.transparent,
                        ),
                        Container(
                          width: _selectedTabIndex == 0 ? MediaQuery.of(context).size.width * 0.45 : MediaQuery.of(context).size.width * 0.3,
                          height: 4,
                          color: _selectedTabIndex == 1 ? Colors.black : Colors.transparent,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20), // Adds space between the row and the content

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