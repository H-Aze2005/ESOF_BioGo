import 'package:flutter/material.dart';

class PhotoGalleryView extends StatefulWidget {
  final List<dynamic>? photoUrls;

  const PhotoGalleryView({
    super.key,
    required this.photoUrls,
  });

  @override
  _PhotoGalleryState createState() => _PhotoGalleryState();
}

class _PhotoGalleryState extends State<PhotoGalleryView> {
  int selectedIndex = 0;
  final controller = PageController(initialPage: 0);

  void _onPageChanged(int newIndex) {
    setState(() {
      selectedIndex = newIndex;
    });
  }

  void _changeToPhoto(int newIndex) {
    if (newIndex >= 0 && newIndex < (widget.photoUrls?.length ?? 0)) {
      controller.animateToPage(
        newIndex,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
      _onPageChanged(newIndex);
    }
  }

  @override
  Widget build(BuildContext context) {

    return Stack(
      alignment: Alignment.bottomCenter,
      children: [
        AspectRatio(
          aspectRatio: 1.2,
          child: PageView.builder(
            controller: controller,
            itemCount: widget.photoUrls?.length,
            onPageChanged: _onPageChanged,
            itemBuilder: (context, index) {
              return ClipRRect(
                borderRadius: BorderRadius.only(bottomLeft: Radius.circular(8), bottomRight: Radius.circular(8)),
                child: Image.network(
                  widget.photoUrls?[index],
                  fit: BoxFit.cover,
                  loadingBuilder: (context, child, loadingProgress) {
                    if (loadingProgress == null) return child;
                    return Center(child: CircularProgressIndicator());
                  },
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      color: Colors.green.shade200,
                      child: const Center(
                        child: Icon(
                          Icons.broken_image,
                          size: 48,
                          color: Colors.white,
                        ),
                      ),
                    );
                  },
                ),
              );
            },
          ),
        ),
        if ((widget.photoUrls?.length ?? 0) > 1)
          Positioned(
            bottom: 10,
            left: 0,
            right: 0,
            child: SizedBox(
              height: 24,
              child: Center(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: List.generate(widget.photoUrls!.length, (index) {
                      // Only show a limited number of dots near the selected one
                      int visibleRange = 10;
                      int halfRange = visibleRange ~/ 2;
                      if ((index - selectedIndex).abs() > halfRange &&
                          !(selectedIndex < halfRange && index < visibleRange) &&
                          !(selectedIndex > widget.photoUrls!.length - halfRange - 1 &&
                              index >= widget.photoUrls!.length - visibleRange)) {
                        return SizedBox.shrink(); // Hide extra dots
                      }

                      return GestureDetector(
                        onTap: () => _changeToPhoto(index),
                        child: Container(
                          margin: const EdgeInsets.symmetric(horizontal: 6),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Color.fromRGBO(0, 0, 0, 0.2),
                                spreadRadius: 2,
                                blurRadius: 4,
                                offset: Offset(0, 2),
                              ),
                            ],
                          ),
                          child: CircleAvatar(
                            radius: 6,
                            backgroundColor: selectedIndex == index
                                ? Colors.grey[600]
                                : Colors.white,
                          ),
                        ),
                      );
                    }),
                  ),
                ),
              ),
            ),
          ),

      ],
    );
  }
}
