import 'dart:io';
import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'services/api_service.dart';
import 'services/user_service.dart';
import 'package:google_fonts/google_fonts.dart';

class CameraPage extends StatefulWidget {
  final bool isActive;
  final bool darkMode;

  const CameraPage({super.key, required this.isActive, required this.darkMode});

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
  final ApiService _apiService = ApiService();
  final UserService _userService = UserService();

  @override
  void initState() {
    super.initState();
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
    await _controller?.setFlashMode(isFlashOn ? FlashMode.torch : FlashMode.off);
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

  void _submitPhotos() async {
    if (photoGallery.isEmpty) return;

    // Show loading
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => Center(child: CircularProgressIndicator()),
    );

    try {
      // Use the last photo for identification
      List<File> photoFiles = photoGallery.map((xfile) => File(xfile.path)).toList();

      // Call your API service
      final result = await _apiService.identifyPlantsFromMultiplePhotos(photoFiles);

      // Close the loading dialog
      Navigator.of(context).pop();

      final firstResult = result['results'][0];
      final species = firstResult['species'];
      final imageUrl = firstResult['images'][0]['url']['m'];

      final plantName = species['scientificNameWithoutAuthor'];

      // Call addSpeciesToCollection and get the points earned
      final plantSpeciesId = species['scientificNameWithoutAuthor'];
      int pointsEarned = await _userService.calculatePointsForSpecies(plantSpeciesId);

      final scaffoldContext = context;

      // Show result in a dialog
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(
            'New Species identified!\n$plantName',
            style: GoogleFonts.montserrat(
              color: Color(0xFF201E50),
              fontWeight: FontWeight.w700,
              fontSize: 19,
            ),
            textAlign: TextAlign.center,
          ),
          backgroundColor: Colors.white,
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Stack(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: Image.network(
                        imageUrl,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  Positioned(
                    top: 8,
                    left: 8,
                    child: Transform.rotate(
                      angle: -0.1, // slight tilt
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: Color.fromARGB(129, 48, 123, 221),
                              blurRadius: 6,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: ShaderMask(
                          shaderCallback: (bounds) => const LinearGradient(
                            colors: [Color(0xFF307BDD), Color(0xFF5FBF00)],
                          ).createShader(bounds),
                          child: Text(
                            '+$pointsEarned pts',
                            style: GoogleFonts.montserrat(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: Colors.white, // required for ShaderMask
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                "Is this the species you found?",
                style: GoogleFonts.montserrat(
                  color: Color(0xFF201E50),
                  fontWeight: FontWeight.w500,
                  fontSize: 16,
                ),
              ),
            ],
          ),
          actionsAlignment: MainAxisAlignment.center,
          actions: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              mainAxisSize: MainAxisSize.max,
              children: [
                // "No" Button (smaller)
                Container(
                  width: 92,
                  height: 40,
                  padding: EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF307BDD), Color(0xFF5FBF00)],
                    ),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(19),
                    ),
                    child: TextButton(
                      style: TextButton.styleFrom(
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(19)),
                        padding: EdgeInsets.zero,
                      ),
                      onPressed: () {
                        // Close Pop up
                        Navigator.of(context).pop();
                      },
                      child: Text(
                        'No',
                        style: GoogleFonts.montserrat(
                          color: Color(0xFF201E50),
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                    ),
                  ),
                ),
                // "Yes" Button (larger)
                Container(
                  width: 140,
                  height: 40,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF307BDD), Color(0xFF5FBF00)],
                    ),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: TextButton(
                    onPressed: () async {
                      Navigator.of(context).pop();

                      try {
                        await _userService.addSpeciesToCollection(
                          photoFiles , species['scientificNameWithoutAuthor'],
                        );

                        ScaffoldMessenger.of(scaffoldContext).showSnackBar(
                          SnackBar(content: Text("Species added to your collection!")),
                        );
                      } catch (e) {
                        showDialog(
                          context: scaffoldContext,
                          builder: (_) => AlertDialog(
                            title: Text(
                              "Failed to add species",
                              style: GoogleFonts.montserrat(
                                color: Color(0xFF201E50),
                                fontWeight: FontWeight.w700,
                                fontSize: 20,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            backgroundColor: Colors.white,
                            content: Text(
                              e.toString(),
                              style: GoogleFonts.montserrat(
                                color: Color(0xFF201E50),
                                fontWeight: FontWeight.w500,
                                fontSize: 16,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            actions: [Center(
                              child: Container(
                                width: 200,
                                height: 40,
                                padding: EdgeInsets.all(4),
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    colors: [Color(0xFF307BDD), Color(0xFF5FBF00)],
                                  ),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(19),
                                  ),
                                  child: TextButton(
                                    style: TextButton.styleFrom(
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(19)),
                                      padding: EdgeInsets.zero,
                                    ),
                                    onPressed: () {
                                      Navigator.of(scaffoldContext).pop();
                                    },
                                    child: Text(
                                      'OK',
                                      style: GoogleFonts.montserrat(
                                        color: Color(0xFF201E50),
                                        fontWeight: FontWeight.bold,
                                        fontSize: 18,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            ],
                          ),
                        );
                      }

                      print('User said YES and species was added');
                    },
                    child: Text(
                      'Yes',
                      style: GoogleFonts.montserrat(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                  ),
                ),
              ],
            )
            // // "No" Button (smaller)
            // Container(
            //   width: 100,
            //   height: 40,
            //   padding: EdgeInsets.all(4),
            //   decoration: BoxDecoration(
            //     gradient: const LinearGradient(
            //       colors: [Color(0xFF307BDD), Color(0xFF5FBF00)],
            //     ),
            //     borderRadius: BorderRadius.circular(20),
            //   ),
            //   child: Container(
            //     decoration: BoxDecoration(
            //       color: Colors.white,
            //       borderRadius: BorderRadius.circular(19),
            //     ),
            //     child: TextButton(
            //       style: TextButton.styleFrom(
            //         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(19)),
            //         padding: EdgeInsets.zero,
            //       ),
            //       onPressed: () {
            //         // Close Pop up
            //         Navigator.of(context).pop();
            //       },
            //       child: Text(
            //         'No',
            //         style: GoogleFonts.montserrat(
            //           color: Color(0xFF201E50),
            //           fontWeight: FontWeight.bold,
            //           fontSize: 18,
            //         ),
            //       ),
            //     ),
            //   ),
            // ),
            // const SizedBox(width: 10),
            // // "Yes" Button (larger)
            // Container(
            //   width: 150,
            //   height: 40,
            //   decoration: BoxDecoration(
            //     gradient: const LinearGradient(
            //       colors: [Color(0xFF307BDD), Color(0xFF5FBF00)],
            //     ),
            //     borderRadius: BorderRadius.circular(20),
            //   ),
            //   child: TextButton(
            //     onPressed: () async {
            //       Navigator.of(context).pop();
            //
            //       try {
            //         await _userService.addSpeciesToCollection(
            //           photoFiles , species['scientificNameWithoutAuthor'],
            //         );
            //
            //         ScaffoldMessenger.of(scaffoldContext).showSnackBar(
            //           SnackBar(content: Text("Species added to your collection!")),
            //         );
            //       } catch (e) {
            //         showDialog(
            //           context: scaffoldContext,
            //           builder: (_) => AlertDialog(
            //             title: Text(
            //               "Failed to add species",
            //               style: GoogleFonts.montserrat(
            //                 color: Color(0xFF201E50),
            //                 fontWeight: FontWeight.w700,
            //                 fontSize: 20,
            //               ),
            //               textAlign: TextAlign.center,
            //             ),
            //             backgroundColor: Colors.white,
            //             content: Text(
            //               e.toString(),
            //               style: GoogleFonts.montserrat(
            //                 color: Color(0xFF201E50),
            //                 fontWeight: FontWeight.w500,
            //                 fontSize: 16,
            //               ),
            //               textAlign: TextAlign.center,
            //             ),
            //             actions: [Center(
            //               child: Container(
            //                 width: 200,
            //                 height: 40,
            //                 padding: EdgeInsets.all(4),
            //                 decoration: BoxDecoration(
            //                   gradient: const LinearGradient(
            //                     colors: [Color(0xFF307BDD), Color(0xFF5FBF00)],
            //                   ),
            //                   borderRadius: BorderRadius.circular(20),
            //                 ),
            //                 child: Container(
            //                   decoration: BoxDecoration(
            //                     color: Colors.white,
            //                     borderRadius: BorderRadius.circular(19),
            //                   ),
            //                   child: TextButton(
            //                     style: TextButton.styleFrom(
            //                       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(19)),
            //                       padding: EdgeInsets.zero,
            //                     ),
            //                     onPressed: () {
            //                       Navigator.of(scaffoldContext).pop();
            //                     },
            //                     child: Text(
            //                       'OK',
            //                       style: GoogleFonts.montserrat(
            //                         color: Color(0xFF201E50),
            //                         fontWeight: FontWeight.bold,
            //                         fontSize: 18,
            //                       ),
            //                     ),
            //                   ),
            //                 ),
            //               ),
            //             ),
            //             ],
            //           ),
            //         );
            //       }
            //
            //       print('User said YES and species was added');
            //     },
            //     child: Text(
            //       'Yes',
            //       style: GoogleFonts.montserrat(
            //         color: Colors.white,
            //         fontWeight: FontWeight.bold,
            //         fontSize: 18,
            //       ),
            //     ),
            //   ),
            // ),
          ],
        ),
      );
    } catch (e) {
      String errMessage = "test";
      if (e is Exception && e.toString() == 'Exception: Failed to identify plant') {
        errMessage = "The plant failed to be identified, please try again.";
      } else {
        errMessage = "Could not access PlantNet, please check your connection.";
      }
      Navigator.of(context).pop();
      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: Text(
            "Species not identified",
            style: GoogleFonts.montserrat(
              color: Color(0xFF201E50),
              fontWeight: FontWeight.w700,
              fontSize: 20,
            ),
            textAlign: TextAlign.center,
          ),
          backgroundColor: Colors.white,
          content: Text(
            // "The plant failed to be identified, please try again.",
            errMessage,
            style: GoogleFonts.montserrat(
              color: Color(0xFF201E50),
              fontWeight: FontWeight.w500,
              fontSize: 16,
            ),
            textAlign: TextAlign.center,
          ),
          actions: [Center(
            child: Container(
              width: 200,
              height: 40,
              padding: EdgeInsets.all(4),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF307BDD), Color(0xFF5FBF00)],
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(19),
                ),
                child: TextButton(
                  style: TextButton.styleFrom(
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(19)),
                    padding: EdgeInsets.zero,
                  ),
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                  child: Text(
                    'OK',
                    style: GoogleFonts.montserrat(
                      color: Color(0xFF201E50),
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                ),
              ),
            ),
          ),
          ],
        ),
      );
      print("ERROR HERE");
      print(e);
    }
    // Clear photos after identification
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

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;
    if (_controller == null || !_controller!.value.isInitialized) {
      return Scaffold(
        body: Stack(
          children: [
            Container(
              color: widget.darkMode ? const Color.fromRGBO(32, 30, 80, 1.0) : Colors.white,
              child: Center(child: widget.darkMode ? CircularProgressIndicator(color: Colors.white) : CircularProgressIndicator()),
            ),
            Positioned(
              bottom: 0,
              right: 0,
              child: Image.asset(
                'public/blob.png',
              ),
            ),
          ],
        )
      );
    }

    return Scaffold(
      body: Stack(
        children: [
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: widget.darkMode ? const Color.fromRGBO(32, 30, 80, 1.0) : Colors.white,
            ),
          ),
          Positioned(
            bottom: 0,
            right: 0,
            child: Image.asset(
              'public/blob.png',
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 60, bottom: 85),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: CameraPreview(_controller!),
                ),
              ]
            ),
          ),

          // Top bar with App title and icons
          Positioned(
            top: 80,
            left: 0,
            right: 0,
            child: Column(
              children: [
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
}
