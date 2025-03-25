import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';

class ApiService {
  final String apiUrl = 'https://my-api.plantnet.org/v2/identify/all?api-key=${dotenv.env['API_KEY']}';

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
}