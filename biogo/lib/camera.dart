import 'dart:io';
import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' show join;

class CameraPage extends StatefulWidget {
  @override
  _CameraPageState createState() => _CameraPageState();
}

class _CameraPageState extends State<CameraPage> {
  List<CameraDescription> _cameras = [];
  CameraController? _controller;
  bool isFlashOn = false;
  int selectedCameraIndex = 0;
  List<XFile> photoGallery = [];

  @override
  void initState() {
    super.initState();
    _initCamera();
  }

  Future<void> _initCamera() async {
    _cameras = await availableCameras();
    _controller = CameraController(_cameras[selectedCameraIndex], ResolutionPreset.medium);
    await _controller?.initialize();
    setState(() {});
  }

  Future<void> _toggleFlash() async {
    if (_controller == null) return;
    isFlashOn = !isFlashOn;
    await _controller?.setFlashMode(isFlashOn ? FlashMode.torch : FlashMode.off);
    setState(() {});
  }

  Future<void> _flipCamera() async {
    selectedCameraIndex = (selectedCameraIndex + 1) % _cameras.length;
    _controller = CameraController(_cameras[selectedCameraIndex], ResolutionPreset.medium);
    await _controller?.initialize();
    setState(() {});
  }

  Future<void> _takePhoto() async {
    if (_controller == null || photoGallery.length >= 5) return;

    final tempDir = await getTemporaryDirectory();
    final filePath = join(tempDir.path, '${DateTime.now().millisecondsSinceEpoch}.jpg');

    XFile file = await _controller!.takePicture();
    await file.saveTo(filePath);

    setState(() {
      photoGallery.add(XFile(filePath));
    });
  }


  void _submitPhotos() {
    // for now, just delete them
    setState(() {
      photoGallery.clear();
    });
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_controller == null || !_controller!.value.isInitialized) {
      return Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      body: Stack(
        children: [
          CameraPreview(_controller!),
          Positioned(
            top: 40,
            left: 0,
            right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  margin: EdgeInsets.symmetric(horizontal: 10),
                  padding: EdgeInsets.all(5),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.grey,
                  ),
                  child: IconButton(
                    icon: Icon(
                      isFlashOn ? Icons.flash_on : Icons.flash_off,
                      color: Colors.white,
                      size: 30,
                    ),
                    onPressed: _toggleFlash,
                  ),
                ),
                Container(
                  margin: EdgeInsets.symmetric(horizontal: 10),
                  padding: EdgeInsets.all(5),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.grey,
                  ),
                  child: IconButton(
                    icon: Icon(
                      Icons.flip_camera_ios,
                      color: Colors.white,
                      size: 30,
                    ),
                    onPressed: _flipCamera,
                  ),
                ),
              ],
            ),
          ),

          Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 30.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ElevatedButton(
                    onPressed: _takePhoto,
                    child: Text('Capture Photo (${photoGallery.length}/5)'),
                  ),
                  ElevatedButton(
                    onPressed: _submitPhotos,
                    child: Text('Submit (Clear Gallery)'),
                  ),
                  SizedBox(height: 10),
                  SizedBox(
                    height: 100,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: photoGallery
                          .map((photo) => Padding(
                        padding: const EdgeInsets.all(4.0),
                        child: Image.file(
                          File(photo.path),
                          width: 80,
                          fit: BoxFit.cover,
                        ),
                      ))
                          .toList(),
                    ),
                  ),
                ],
              ),
            ),
          )
        ],
      ),
    );
  }
}
