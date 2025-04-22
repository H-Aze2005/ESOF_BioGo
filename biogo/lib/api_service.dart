import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;

class ApiService {
  final String apiUrl = 'https://my-api.plantnet.org/v2/identify/all?api-key=2b10PYt5tEwXxNUGuQQxIwj6N';

  Future<String> identifyPlant(File imageFile) async {
    var request = http.MultipartRequest('POST', Uri.parse(apiUrl));
    request.files.add(await http.MultipartFile.fromPath('images', imageFile.path));
    var response = await request.send();

    if (response.statusCode == 200) {
      var responseData = await response.stream.bytesToString();
      var jsonData = json.decode(responseData);
      return jsonData['results'][0]['species']['scientificNameWithoutAuthor'];
    } else {
      throw Exception('Failed to identify plant');
    }
  }

  Future<String> identifyPlantsFromMultiplePhotos(List<File> imageFiles) async {
    var request = http.MultipartRequest('POST', Uri.parse(apiUrl));

    for (var file in imageFiles) {
      request.files.add(await http.MultipartFile.fromPath('images', file.path));
    }

    var response = await request.send();

    if (response.statusCode == 200) {
      var responseData = await response.stream.bytesToString();
      var jsonData = json.decode(responseData);
      return jsonData['results'][0]['species']['scientificNameWithoutAuthor'];
    } else {
      throw Exception('Failed to identify plants');
    }
  }
}