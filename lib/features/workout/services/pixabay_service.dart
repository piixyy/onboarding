import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';

class PixabayService {
  // Replace with your actual key from Pixabay.com
  final String apiKey = '54713741-e50769e02207671413b3774df'; 

  Future<String> getWorkoutImage(String query) async {
    try {
      final String url = 
  'https://pixabay.com/api/?key=$apiKey&q=${Uri.encodeComponent("$query fitness")}&image_type=photo&category=sports&editors_choice=true';
      
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['hits'].isNotEmpty) {
          return data['hits'][0]['webformatURL']; 
        }
      }
    } catch (e) {
      debugPrint("Pixabay Error: $e");
    }
    // Fallback image if Pixabay fails or limit is reached
    return 'https://images.unsplash.com/photo-1517836357463-d25dfeac3438'; 
  }
}