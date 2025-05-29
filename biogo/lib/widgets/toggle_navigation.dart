// toggle_navigation.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class ToggleNavigation extends StatelessWidget {
  final List<String> labels;
  final int selectedIndex;
  final Function(int) onIndexChanged;
  final bool darkMode;

  const ToggleNavigation({
    super.key,
    required this.labels,
    required this.selectedIndex,
    required this.onIndexChanged,
    required this.darkMode,
  });

  @override
  Widget build(BuildContext context) {
    final backgroundColor = darkMode ? const Color.fromRGBO(32, 30, 80, 1.0) : Colors.white;
    final selectedColor = darkMode ? Colors.white : const Color.fromRGBO(32, 30, 80, 1.0);
    final unselectedColor = darkMode ? Colors.grey[400]! : Colors.grey[600]!;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final toggleWidth = constraints.maxWidth / labels.length;

          return Stack(
            children: [
              Container(
                height: 48,
                decoration: BoxDecoration(
                  color: darkMode ? const Color.fromRGBO(40, 38, 100, 1.0) : Colors.grey[200],
                  borderRadius: BorderRadius.circular(24),
                ),
              ),
              AnimatedPositioned(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeInOut,
                left: toggleWidth * selectedIndex,
                child: Container(
                  height: 48,
                  width: toggleWidth,
                  decoration: BoxDecoration(
                    color: selectedColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(24),
                  ),
                ),
              ),
              Row(
                children: List.generate(labels.length, (index) {
                  return Expanded(
                    child: GestureDetector(
                      onTap: () => onIndexChanged(index),
                      child: Container(
                        height: 48,
                        alignment: Alignment.center,
                        child: Text(
                          labels[index],
                          style: GoogleFonts.montserrat(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: selectedIndex == index ? selectedColor : unselectedColor,
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ],
          );
        },
      ),
    );
  }
}
