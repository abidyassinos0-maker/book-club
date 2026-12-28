import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'app.dart';
import 'services/api_client.dart';
import 'services/book_club_repository.dart';

void main() {
  const configuredUrl = String.fromEnvironment('API_BASE_URL');
  final baseUrl = configuredUrl.isNotEmpty
      ? configuredUrl
      : (kIsWeb ? 'http://localhost:8080' : 'http://10.0.2.2:8080');
  runApp(
    BookClubApp(repository: BookClubRepository(ApiClient(baseUrl: baseUrl))),
  );
}
