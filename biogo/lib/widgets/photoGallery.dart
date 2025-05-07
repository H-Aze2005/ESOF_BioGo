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

  void _onPageChanged(int newIndex) {
    setState(() {
      selectedIndex = newIndex;
    });
  }

  @override
  Widget build(BuildContext context) {
    final controller = PageController(initialPage: selectedIndex);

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
            child: Wrap(
              spacing: 12,
              runSpacing: 12,
              children: List.generate(widget.photoUrls?.length ?? 0, (index) {
                return Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Color.fromRGBO(0,0,0, 0.2),
                        spreadRadius: 2,
                        blurRadius: 4,
                        offset: Offset(0, 2), // Shadow position
                      ),
                    ],
                  ),
                  child: CircleAvatar(
                    radius: 6,
                    backgroundColor: selectedIndex == index ? Colors.grey[600] : Colors.white,
                  ),
                );
              }),
            ),
          ),
      ],
    );
  }
}
