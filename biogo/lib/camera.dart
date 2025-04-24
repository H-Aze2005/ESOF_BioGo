import 'dart:io';
import 'package:flutter/material.dart';
import 'package:camera/camera.dart';

class CameraPage extends StatefulWidget {
  final bool isActive;

  const CameraPage({Key? key, required this.isActive}) : super(key: key);

  @override
  _CameraPageState createState() => _CameraPageState();
}

class _CameraPageState extends State<CameraPage> {
  List<CameraDescription> _cameras = [];
  CameraController? _controller;
  bool isFlashOn = false;
  bool displayGallery = false;
  int selectedCameraIndex = 0;
  List<XFile> photoGallery = [];

  @override
  void initState() {
    super.initState();
    _initCamera();
  }

  Future<void> _initCamera() async {
    _cameras = await availableCameras();
    _controller = CameraController(_cameras[selectedCameraIndex], ResolutionPreset.medium, enableAudio: false);
    await _controller?.initialize();
    await _controller?.setFlashMode(isFlashOn ? FlashMode.torch : FlashMode.off);
    setState(() {});
  }

  Future<void> _toggleFlash() async {
    if (_controller == null) return;
    isFlashOn = !isFlashOn;
    await _controller?.setFlashMode(isFlashOn ? FlashMode.torch : FlashMode.off);
    setState(() {});
  }

  Future<void> _setDisplayGallery(bool displayGalleryIn) async {
    setState(() {
      displayGallery = displayGalleryIn;
    });
  }

  Future<void> _flipCamera() async {
    selectedCameraIndex = (selectedCameraIndex + 1) % _cameras.length;
    _controller = CameraController(_cameras[selectedCameraIndex], ResolutionPreset.medium, enableAudio: false);
    await _controller?.initialize();
    setState(() {});
  }

  Future<void> _takePhoto() async {
    if (_controller == null || photoGallery.length >= 5) return;

    XFile file = await _controller!.takePicture();

    setState(() {
      photoGallery.add(file);
    });
  }

  Future<void> _deletePhoto(index) async {
    setState(() {
      photoGallery.removeAt(index);
      if (photoGallery.isEmpty) {_setDisplayGallery(false);}
    });
  }

  void _submitPhotos() {
    // for now, just delete them
    setState(() {
      displayGallery = false;
      photoGallery.clear();
    });
  }

  void _disposeCamera() {
    _controller?.dispose();
    _controller = null;
  }

  @override
  void dispose() {
    _disposeCamera();
    super.dispose();
  }

  @override
  void didUpdateWidget(CameraPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isActive && _controller == null) {
      _initCamera();
    } else if (!widget.isActive && _controller != null) {
      _disposeCamera();
    }
  }

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;
    if (_controller == null || !_controller!.value.isInitialized) {
      return Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      body: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 85, bottom: 85),
            child: Column(
                children: [
                  Expanded(
                    child: CameraPreview(_controller!),
                  ),
                ]
            ),
          ),

          // Top bar with App title and icons
          Positioned(
            top: 35,
            left: 0,
            right: 0,
            child: Column(
              children: [
                Text(
                  'BioGO',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1A1A4B),
                  ),
                ),
                SizedBox(height: 30),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _buildIconButton(Icons.flip_camera_ios_outlined, _flipCamera),
                    SizedBox(width: 20),
                    _buildIconButton(
                      isFlashOn ? Icons.flash_on : Icons.flash_off,
                      _toggleFlash,
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Bottom camera controls
          Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 120),
              child:
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisSize: MainAxisSize.max,
                children: [
                  Expanded(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      mainAxisSize: MainAxisSize.max,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // // Photo Gallery
                        // GestureDetector(
                        //   onTap: () => displayGallery = !displayGallery,
                        //   child: Stack(
                        //     clipBehavior: Clip.none,
                        //     children: [
                        //       if (photoGallery.isNotEmpty)
                        //         Container(
                        //           width: 70,
                        //           height: 70,
                        //           decoration: BoxDecoration(
                        //             border: Border.all(color: Colors.white, width: 2),
                        //             borderRadius: BorderRadius.circular(8),
                        //             image: DecorationImage(
                        //               image: FileImage(File(photoGallery.last.path)),
                        //               fit: BoxFit.cover,
                        //             ),
                        //           ),
                        //         )
                        //       else
                        //         Container(
                        //           width: 70,
                        //           height: 70,
                        //           decoration: BoxDecoration(
                        //             borderRadius: BorderRadius.circular(8),
                        //             color: Color(0x88D9D9D9),
                        //           ),
                        //         ),
                        //
                        //       Positioned(
                        //         top: -5,
                        //         right: -5,
                        //         child: Container(
                        //           width: 24,
                        //           height: 24,
                        //           decoration: BoxDecoration(
                        //             shape: BoxShape.circle,
                        //             gradient: LinearGradient(
                        //               colors: [Color(0xFF327dda), Color(0xFF7cd75a)],
                        //               begin: Alignment.topRight,
                        //               end: Alignment.bottomLeft,
                        //             ),
                        //           ),
                        //           alignment: Alignment.center,
                        //           child: Text(
                        //             '${photoGallery.length}',
                        //             style: TextStyle(
                        //               fontSize: 16,
                        //               color: Colors.white,
                        //               fontWeight: FontWeight.bold,
                        //             ),
                        //           ),
                        //         ),
                        //       ),
                        //     ],
                        //   ),
                        // ),
                        AnimatedCrossFade(
                          duration: Duration(milliseconds: 300),
                          crossFadeState: displayGallery ? CrossFadeState.showSecond : CrossFadeState.showFirst,
                          firstChild: GestureDetector(
                            onTap: () {
                              if (photoGallery.isNotEmpty) {
                                setState(() {
                                  displayGallery = true;
                                });
                              }
                            },
                            child: Stack(
                              children: [photoGallery.isNotEmpty
                                ? Padding(
                                  padding: EdgeInsets.only(right: 10),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(16),
                                    child: Image.file(
                                      File(photoGallery.last.path),
                                      width: 70,
                                      height: 70,
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                )
                                : Padding(
                                  padding: EdgeInsets.only(right: 10),
                                  child: Container(
                                    width: 70,
                                    height: 70,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(8),
                                      color: Color(0x88D9D9D9),
                                    ),
                                  ),
                                ),
                                Positioned(
                                  top: 0,
                                  right: 0,
                                  child: Container(
                                    width: 24,
                                    height: 24,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      gradient: LinearGradient(
                                        colors: [Color(0xFF327dda), Color(0xFF7cd75a)],
                                        begin: Alignment.topRight,
                                        end: Alignment.bottomLeft,
                                      ),
                                    ),
                                    alignment: Alignment.center,
                                    child: Text(
                                      '${photoGallery.length}',
                                      style: TextStyle(
                                        fontSize: 16,
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ),
                              ]
                            ),
                          ),
                          secondChild: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              RotatedBox(
                                quarterTurns: 3,
                                child: IconButton(
                                  icon: Icon(Icons.arrow_back_ios_new, size: 28, color: Colors.white),
                                  onPressed: () {
                                    setState(() {
                                      displayGallery = false;
                                    });
                                  },
                                  style: IconButton.styleFrom(
                                    backgroundColor: Color.fromRGBO(32, 30, 80, 1),
                                    shape: CircleBorder(),
                                  ),
                                ),
                              ),
                              ...photoGallery.asMap().entries.map((entry) {
                                final index = entry.key;
                                final photo = entry.value;
                                return Stack(
                                  clipBehavior: Clip.none,
                                  alignment: Alignment.topRight,
                                  children: [
                                    Padding(
                                      padding: EdgeInsets.only(top: 12.0, right: 10),
                                      child: ClipRRect(
                                        borderRadius: BorderRadius.circular(16),
                                        child: Image.file(
                                          File(photo.path),
                                          width: 70,
                                          height: 70,
                                          fit: BoxFit.cover,
                                        ),
                                      ),
                                    ),
                                    GestureDetector(
                                      onTap: () {_deletePhoto(index);},
                                      child:Container(
                                        width: 24,
                                        height: 24,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: Colors.white,
                                        ),
                                        alignment: Alignment.center,
                                        child: Icon(Icons.delete_outline_rounded, color: Colors.red),
                                      ),
                                    ),
                                  ],
                                );
                              }).toList(),
                            ],
                          ),
                        ),



                        SizedBox(width: 50 + 0.25*(screenWidth-411.428571428)),
                        // Shutter button
                        GestureDetector(
                          onTap: _takePhoto,
                          child: Container(
                            width: 70,
                            height: 70,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 3),
                              color: Colors.transparent,
                            ),
                            child: Center(
                              child: Container(
                                width: 57,
                                height: 57,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(color: Colors.white, width: 0),
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ),

                        SizedBox(width: 17 + 0.25*(screenWidth-411.428571428)),
                        // Identificar button with gradient
                        Padding(
                          padding: EdgeInsets.only(bottom: 15),
                          child: Container(
                            decoration:
                              photoGallery.isNotEmpty
                              ? BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [Color(0xFF327dda), Color(0xFF7cd75a)],
                                ),
                                borderRadius: BorderRadius.circular(20),
                              )
                              : BoxDecoration(
                                color: Color(0x88D9D9D9),
                                borderRadius: BorderRadius.circular(20),
                              ),
                            child: Theme(
                              data: Theme.of(context).copyWith(
                                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              ),
                              child: ElevatedButton(
                                onPressed: _submitPhotos,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.transparent,
                                  shadowColor: Colors.transparent,
                                  padding: EdgeInsets.symmetric(horizontal: 10, vertical: 0),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  // You can also tweak text style here if needed
                                ),
                                child: Text(
                                  'Identificar',
                                  style: TextStyle(
                                    fontSize: 20, // slightly smaller text helps too
                                    color: Colors.white,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        )

                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIconButton(IconData icon, VoidCallback onPressed) {
    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 4,
            offset: Offset(2, 2),
          ),
        ],
      ),
      child: IconButton(
        icon: Icon(icon, color: Color(0xFF1A1A4B), size: 28),
        onPressed: onPressed,
      ),
    );
  }

}
