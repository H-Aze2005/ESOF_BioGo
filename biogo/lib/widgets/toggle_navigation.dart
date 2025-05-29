import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class ToggleNavigation extends StatefulWidget {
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
  State<ToggleNavigation> createState() => _ToggleNavigationState();
}

class _ToggleNavigationState extends State<ToggleNavigation> {
  final List<GlobalKey> _labelKeys = [];

  double _underlineLeft = 0;
  double _underlineWidth = 0;

  @override
  void initState() {
    super.initState();
    _initKeys();
    // Delay to wait for first layout
    WidgetsBinding.instance.addPostFrameCallback((_) => _updateUnderline());
  }

  @override
  void didUpdateWidget(ToggleNavigation oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.selectedIndex != oldWidget.selectedIndex) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _updateUnderline());
    }
  }

  void _initKeys() {
    _labelKeys.clear();
    for (var i = 0; i < widget.labels.length; i++) {
      _labelKeys.add(GlobalKey());
    }
  }

  void _updateUnderline() {
    if (_labelKeys.length <= widget.selectedIndex) return;

    final RenderBox? textBox =
        _labelKeys[widget.selectedIndex].currentContext?.findRenderObject() as RenderBox?;
    final RenderBox? parentBox =
        context.findRenderObject() as RenderBox?;

    if (textBox == null || parentBox == null) return;

    final labelPos = textBox.localToGlobal(Offset.zero);

    final left = labelPos.dx - 32;
    final width = textBox.size.width + 24;

    setState(() {
      _underlineLeft = left;
      _underlineWidth = width;
    });
  }

  @override
  Widget build(BuildContext context) {
    final selectedColor = widget.darkMode
        ? Colors.white
        : const Color.fromRGBO(32, 30, 80, 1.0);
    final unselectedColor = widget.darkMode ? Colors.grey[400]! : Colors.grey[600]!;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        height: 48,
        color: Colors.transparent,
        child: Stack(
          children: [
            // The underline
            AnimatedPositioned(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOut,
              left: _underlineLeft,
              bottom: 0,
              width: _underlineWidth,
              height: 3,
              child: Container(
                decoration: BoxDecoration(
                  color: selectedColor,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: List.generate(widget.labels.length, (index) {
                final isSelected = index == widget.selectedIndex;
                return GestureDetector(
                  onTap: () {
                    widget.onIndexChanged(index);
                  },
                  child: Container(
                    key: _labelKeys[index],
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    alignment: Alignment.center,
                    child: Text(
                      widget.labels[index],
                      style: GoogleFonts.montserrat(
                        fontSize: 22,
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                        color: isSelected ? selectedColor : unselectedColor,
                      ),
                    ),
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}
