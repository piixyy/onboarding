import 'dart:convert';
import 'package:http/http.dart' as http;

class ImageService {
  static const String _apiKey = '54713741-e50769e02207671413b3774df';

  static Future<String> getFoodImage(String mealName) async {
    final query = Uri.encodeComponent(mealName);
    final url = 'https://pixabay.com/api/?key=$_apiKey&q=$query&image_type=photo&category=food&per_page=3';

    try {
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['hits'].isNotEmpty) {
          // Return the first high-quality web format image
          return data['hits'][0]['webformatURL'];
        }
      }
    } catch (e) {
      print("Image fetch error: $e");
    }
    // Fallback image if search fails
    return 'https://images.unsplash.com/photo-1490818387583-1baba5e638af?q=80&w=1000&auto=format&fit=crop';
  }
}