import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:student_tutor_app/utils/constants.dart';

/// Service for uploading images to the server
class ImageUploadService {
  final String _baseUrl = kApiBaseUrl;

  /// Upload image and get URL
  /// POST /api/upload/image
  Future<String> uploadImage({
    required File imageFile,
    required String token,
  }) async {
    try {
      print('📤 Uploading image...');

      // Create multipart request
      final uri = Uri.parse('$_baseUrl/api/upload/image');
      final request = http.MultipartRequest('POST', uri);

      // Add authorization header
      request.headers['Authorization'] = 'Bearer $token';

      // Add image file
      final stream = http.ByteStream(imageFile.openRead());
      final length = await imageFile.length();
      final multipartFile = http.MultipartFile(
        'image',
        stream,
        length,
        filename: imageFile.path.split('/').last,
      );
      request.files.add(multipartFile);

      // Send request
      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      print('📥 Upload response status: ${response.statusCode}');
      print('📥 Upload response body: ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = json.decode(response.body);

        // Backend might return different structures, handle both
        if (data['success'] == true && data['data'] != null) {
          final imageUrl = data['data']['imageUrl'] ?? data['data']['url'];
          if (imageUrl != null) {
            print('✅ Image uploaded successfully: $imageUrl');
            return imageUrl as String;
          }
        } else if (data['imageUrl'] != null) {
          print('✅ Image uploaded successfully: ${data['imageUrl']}');
          return data['imageUrl'] as String;
        } else if (data['url'] != null) {
          print('✅ Image uploaded successfully: ${data['url']}');
          return data['url'] as String;
        }

        throw Exception('Image URL not found in response');
      } else {
        final errorData = json.decode(response.body);
        throw Exception(errorData['message'] ?? 'Failed to upload image');
      }
    } catch (e) {
      print('❌ Image upload error: $e');
      rethrow;
    }
  }

  /// Upload image as base64 (alternative method)
  /// POST /api/upload/image-base64
  Future<String> uploadImageBase64({
    required String base64Image,
    required String token,
  }) async {
    try {
      print('📤 Uploading image as base64...');

      final response = await http.post(
        Uri.parse('$_baseUrl/api/upload/image-base64'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: json.encode({
          'image': base64Image,
        }),
      );

      print('📥 Upload response status: ${response.statusCode}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = json.decode(response.body);

        if (data['success'] == true && data['data'] != null) {
          final imageUrl = data['data']['imageUrl'] ?? data['data']['url'];
          if (imageUrl != null) {
            print('✅ Image uploaded successfully: $imageUrl');
            return imageUrl as String;
          }
        } else if (data['imageUrl'] != null) {
          return data['imageUrl'] as String;
        } else if (data['url'] != null) {
          return data['url'] as String;
        }

        throw Exception('Image URL not found in response');
      } else {
        final errorData = json.decode(response.body);
        throw Exception(errorData['message'] ?? 'Failed to upload image');
      }
    } catch (e) {
      print('❌ Image upload error: $e');
      rethrow;
    }
  }
}

