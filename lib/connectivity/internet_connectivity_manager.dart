import 'dart:async';
import 'dart:io';

import 'package:material_ui/material_ui.dart';

enum InternetStatus { checking, connected, disconnected }

class InternetConnectivityManager extends ValueNotifier<InternetStatus> {
  InternetConnectivityManager({Future<bool> Function()? probe})
    : _probe = probe ?? _hasInternetAccess,
      super(InternetStatus.checking);

  static final instance = InternetConnectivityManager();

  final Future<bool> Function() _probe;

  Timer? _timer;
  bool _checking = false;
  int _consecutiveFailures = 0;

  bool get isChecking => _checking || value == InternetStatus.checking;

  void start() {
    if (_timer != null) return;
    unawaited(checkNow(forceCheckingState: true));
    _timer = Timer.periodic(const Duration(seconds: 12), (_) {
      unawaited(checkNow());
    });
  }

  void pause() {
    _timer?.cancel();
    _timer = null;
  }

  void resume() {
    start();
    unawaited(checkNow(forceCheckingState: true));
  }

  Future<bool> checkNow({bool forceCheckingState = false}) async {
    if (_checking) return value == InternetStatus.connected;
    _checking = true;
    if (forceCheckingState && value != InternetStatus.disconnected) {
      value = InternetStatus.checking;
    } else {
      notifyListeners();
    }

    final connected = await _probe();
    if (connected) {
      _consecutiveFailures = 0;
      value = InternetStatus.connected;
    } else {
      _consecutiveFailures++;
      // One quick confirmation avoids dialog flicker during network handover.
      if (_consecutiveFailures == 1 && value == InternetStatus.connected) {
        await Future<void>.delayed(const Duration(seconds: 2));
        final confirmed = await _probe();
        if (confirmed) {
          _consecutiveFailures = 0;
          value = InternetStatus.connected;
        } else {
          _consecutiveFailures = 2;
          value = InternetStatus.disconnected;
        }
      } else {
        value = InternetStatus.disconnected;
      }
    }
    _checking = false;
    notifyListeners();
    return value == InternetStatus.connected;
  }

  static Future<bool> _hasInternetAccess() async {
    const endpoints = <String>[
      'https://www.gstatic.com/generate_204',
      'https://www.google.com/generate_204',
    ];
    for (final endpoint in endpoints) {
      final client = HttpClient()
        ..connectionTimeout = const Duration(seconds: 4);
      try {
        final status = await (() async {
          final request = await client.getUrl(Uri.parse(endpoint));
          request.followRedirects = false;
          final response = await request.close();
          return response.statusCode;
        })().timeout(const Duration(seconds: 4));
        if (status == HttpStatus.noContent) return true;
      } catch (_) {
        // Try the next lightweight endpoint.
      } finally {
        client.close(force: true);
      }
    }
    return false;
  }

  @override
  void dispose() {
    pause();
    super.dispose();
  }
}
