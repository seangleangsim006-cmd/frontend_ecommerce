class ApiUrl {
  static String baseUrl = "https://backend-ecommerce-1-r2xw.onrender.com/api";
  static String storageBase =
      "https://backend-ecommerce-1-r2xw.onrender.com/storage";

  static String imageUrl(String? path) {
    final value = path?.trim() ?? '';
    if (value.isEmpty) return '';

    final uri = Uri.tryParse(value);
    if (uri != null && (uri.scheme == 'http' || uri.scheme == 'https')) {
      if (uri.host == 'localhost' ||
          uri.host == '127.0.0.1' ||
          uri.host == '0.0.0.0') {
        final storageUri = Uri.parse(storageBase);
        return uri
            .replace(
              scheme: storageUri.scheme,
              host: storageUri.host,
              port: storageUri.port,
            )
            .toString();
      }
      return uri.toString();
    }

    var relativePath = value.replaceAll('\\', '/');
    relativePath = relativePath.replaceFirst(RegExp(r'^/+'), '');
    if (relativePath.startsWith('storage/')) {
      relativePath = relativePath.substring('storage/'.length);
    }

    return '$storageBase/$relativePath';
  }
}
