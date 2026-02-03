import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart';

class NativeNavigationService {
  static const MethodChannel _channel = MethodChannel('com.example.demo/navigation');

  final Function(int) onTabSelected;

  NativeNavigationService({required this.onTabSelected}) {
    _channel.setMethodCallHandler(_handleMethodCall);
  }

  Future<void> _handleMethodCall(MethodCall call) async {
    if (call.method == 'tabSelected') {
      final int index = call.arguments as int;
      onTabSelected(index);
    }
  }

  Future<void> showNavBar() async {
    try {
      await _channel.invokeMethod('showNavBar');
    } on PlatformException catch (e) {
      debugPrint("Failed to show nav bar: '${e.message}'.");
    }
  }

  Future<void> hideNavBar() async {
    try {
      await _channel.invokeMethod('hideNavBar');
    } on PlatformException catch (e) {
      debugPrint("Failed to hide nav bar: '${e.message}'.");
    }
  }
}
