import 'package:flutter_test/flutter_test.dart';
import 'package:widget_flutter/models/user.dart';

void main() {
  test('reads a top-level access token and nested user data', () {
    final user = User.fromJson({
      'access_token': 'auth-token',
      'data': {
        'user': {'id': 42, 'role': 'merchant'},
      },
    });

    expect(user.token, 'auth-token');
    expect(user.id, 42);
    expect(user.role, 'merchant');
  });

  test('reads a token nested with user data', () {
    final user = User.fromJson({
      'data': {
        'user': {'id': 42, 'role': 'merchant', 'token': 'auth-token'},
      },
    });

    expect(user.token, 'auth-token');
  });
}
