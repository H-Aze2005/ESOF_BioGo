import 'package:flutter/material.dart';

class RankingPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Container(
            width: double.infinity,
            decoration: const BoxDecoration(
              color: Colors.white,
            ),
          ),
          Positioned(
            bottom: 0,
            right: 0,
            child: Image.asset(
              'public/blob.png',
            ),
          ),
          Center(
            child: Text(
              'Ranking',
              style: TextStyle(fontSize: 24),
            ),
          ),
        ],
      )
    );
  }
}
