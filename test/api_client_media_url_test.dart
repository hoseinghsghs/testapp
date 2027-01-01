import 'package:flutter_test/flutter_test.dart';
import 'package:testapp/core/network/api_client.dart';

void main() {
  test('rewrites local backend media URLs to the configured API host', () {
    final client = ApiClient();
    client.dio.options.baseUrl = 'http://10.0.2.2:8000/api';

    expect(
      client.resolveMediaUrl('http://127.0.0.1:8000/storage/products/photo.jpg'),
      'http://10.0.2.2:8000/storage/products/photo.jpg',
    );
  });

  test('resolves relative media paths against the API host', () {
    final client = ApiClient();
    client.dio.options.baseUrl = 'http://10.0.2.2:8000/api';

    expect(
      client.resolveMediaUrl('/storage/products/photo.jpg'),
      'http://10.0.2.2:8000/storage/products/photo.jpg',
    );
  });

  test('keeps external media URLs unchanged', () {
    final client = ApiClient();
    const url = 'https://cdn.example.com/photo.jpg';

    expect(client.resolveMediaUrl(url), url);
  });
}
