import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class MenuWidget extends StatelessWidget {
  final int selectedIndex;
  final Function(int) onItemSelected;
  final bool darkMode;

  const MenuWidget({
    super.key,
    required this.selectedIndex,
    required this.onItemSelected,
    required this.darkMode,
  });

  @override
  Widget build(BuildContext context) {
    List<IconData> icons = [
      Icons.home,
      Icons.camera_alt,
      Icons.map,
      Icons.emoji_events,
    ];
    List<String> labels = ["Home", "Câmara", "Mapa", "Ranking"];

    return Stack(
      alignment: Alignment.bottomCenter,
      children: [

        // Moving Background Rectangle
        AnimatedPositioned(
          duration: Duration(milliseconds: 500),
          curve: Curves.easeInOut,
          bottom: 12,
          left: MediaQuery.of(context).size.width / icons.length * selectedIndex + 10,
          child: AnimatedContainer(
            duration: Duration(milliseconds: 500),
            curve: Curves.easeInOut,
            width: MediaQuery.of(context).size.width / icons.length - 20,
            height: 60,
            decoration: BoxDecoration(
              // color: Colors.white,
              // color: const Color.fromARGB(255, 48, 123, 221),
              color: darkMode ? const Color.fromARGB(255, 48, 123, 221) : Colors.white,
              borderRadius: BorderRadius.circular(10),
              boxShadow: [
                BoxShadow(
                  // color: const Color.fromARGB(64, 48, 123, 221), // Blue shadow with opacity
                  // color: const Color.fromARGB(64, 255, 255, 255), // Blue shadow with opacity
                  color: darkMode ? const Color.fromARGB(64, 255, 255, 255) : const Color.fromARGB(64, 48, 123, 221), // Blue shadow with opacity
                  blurRadius: 5,
                  spreadRadius: 0,
                  offset: Offset(0, 0),
                ),
              ],
            ),
          ),
        ),

        // Navigation Icons
        Positioned(
          bottom: 10,
          left: 0,
          right: 0,
          child: Container(
            padding: EdgeInsets.symmetric(vertical: 10),
            decoration: BoxDecoration(color: Colors.transparent),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: List.generate(icons.length, (index) {
                bool isSelected = selectedIndex == index;
                return GestureDetector(
                  onTap: () => onItemSelected(index),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Animate Icon Movement
                      AnimatedContainer(
                        duration: Duration(milliseconds: 300),
                        curve: Curves.easeInOut,
                        transform: Matrix4.translationValues(
                          0, isSelected ? 0 : 10, 0), // Move up on selection
                        child: Icon(
                          icons[index],
                          // color: const Color.fromARGB(255, 32, 30, 80),
                          // color: Colors.white,
                          color: darkMode ? Colors.white : const Color.fromARGB(255, 32, 30, 80),
                          size: 28,
                        ),
                      ),

                      // Animate Text Appearance
                      AnimatedOpacity(
                        duration: Duration(milliseconds: 300),
                        opacity: isSelected ? 1.0 : 0.0, // Smooth fade in/out
                        child: Text(
                          labels[index],
                          style: GoogleFonts.montserrat(
                            // color: const Color.fromARGB(255, 32, 30, 80),
                            // color: Colors.white,
                            color: darkMode ? Colors.white : const Color.fromARGB(255, 32, 30, 80),
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ),
          ),
        ),
        
      ],
    );
  }
}
