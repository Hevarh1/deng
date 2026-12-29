import 'dart:io';

import 'package:flutter/services.dart';
import 'package:gal/gal.dart';

/// A photo of the user's own, chosen in the phone's picker. The app sees only the
/// one that is picked, and nothing is sent anywhere.
abstract final class PhotoImport {
  static const _channel = MethodChannel('deng/photo');

  /// Lets the user choose a photo, and returns the path of an upright JPEG copy
  /// without any of its metadata; null if they choose none.
  static Future<String?> pick() => _channel.invokeMethod('pick');

  /// Puts the picture at [path] in the gallery, without asking for a permission on
  /// Android. False if the user was asked for a place and chose none.
  static Future<bool> save(String path) async {
    if (Platform.isIOS) {
      await Gal.putImage(path);
      return true;
    }
    return await _channel.invokeMethod<bool>('save', {'path': path}) ?? false;
  }
}
