import 'package:flutter_test/flutter_test.dart';
import 'package:widget_flutter/core/constants/api_url.dart';

void main() {
  final originalStorageBase = ApiUrl.storageBase;

  setUp(() {
    ApiUrl.storageBase = 'http://10.0.2.2:8000/storage';
  });

  tearDown(() {
    ApiUrl.storageBase = originalStorageBase;
  });

  test('normalizes relative storage paths', () {
    expect(
      ApiUrl.imageUrl('products/food.jpg'),
      'http://10.0.2.2:8000/storage/products/food.jpg',
    );
    expect(
      ApiUrl.imageUrl('/storage/products/food.jpg'),
      'http://10.0.2.2:8000/storage/products/food.jpg',
    );
  });

  test('rewrites local absolute URLs for the Android emulator', () {
    expect(
      ApiUrl.imageUrl('http://localhost:8000/storage/products/food.jpg'),
      'http://10.0.2.2:8000/storage/products/food.jpg',
    );
  });

  test('rewrites local absolute URLs to the deployed storage host', () {
    ApiUrl.storageBase =
        'https://backend-ecommerce-1-r2xw.onrender.com/storage';

    expect(
      ApiUrl.imageUrl('http://localhost:8000/storage/restaurants/logo.jpg'),
      'https://backend-ecommerce-1-r2xw.onrender.com/storage/restaurants/logo.jpg',
    );
  });

  test('preserves remote absolute URLs and empty values', () {
    expect(
      ApiUrl.imageUrl('https://cdn.example.com/food.jpg'),
      'https://cdn.example.com/food.jpg',
    );
    expect(ApiUrl.imageUrl(null), isEmpty);
    expect(ApiUrl.imageUrl('  '), isEmpty);
  });
}
