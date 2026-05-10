import 'dart:convert';
import 'package:http/http.dart' as http;
import '../data/doctor_model.dart';

class DoctorApiService {

  // MockAPI endpoint
  final String _baseUrl =
      "https://69a784222cd1d0552690d32a.mockapi.io/doctors";

  // Pixabay API (replace with your API key)
  final String _pixabayUrl =
      "https://pixabay.com/api/?key=YOUR_PIXABAY_KEY&q=doctor&image_type=photo&per_page=50";

  // Fetch doctors from MockAPI
  Future<List<DoctorModel>> fetchDoctors() async {
    try {
      final response = await http.get(Uri.parse(_baseUrl));

      if (response.statusCode == 200) {
        List<dynamic> jsonResponse = json.decode(response.body);
        
        print(jsonResponse);

        return jsonResponse
            .map((data) => DoctorModel.fromJson(data))
            .toList();
      } else {
        throw Exception('Server error: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  // Fetch doctor images from Pixabay
  Future<List<String>> fetchDoctorImages() async {
    try {
      final response = await http.get(Uri.parse(_pixabayUrl));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        List hits = data['hits'];

        return hits.map<String>((img) => img['webformatURL']).toList();
      } else {
        throw Exception('Failed to load images');
      }
    } catch (e) {
      throw Exception('Image API error: $e');
    }
  }
}