import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/services/api_client.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('imageUri keeps absolute blob image URLs', () async {
    SharedPreferences.setMockInitialValues({});
    await ApiClient.instance.initialize();

    const blobUrl =
        'https://store.public.blob.vercel-storage.com/products/menu.png';

    expect(ApiClient.instance.imageUri(blobUrl).toString(), blobUrl);
  });

  test('imageUri resolves local upload paths against the API host', () async {
    SharedPreferences.setMockInitialValues({});
    await ApiClient.instance.initialize();

    expect(
      ApiClient.instance.imageUri('/uploads/products/menu.png').toString(),
      'https://uji-level-kuliner-food.vercel.app/uploads/products/menu.png',
    );
  });
}
