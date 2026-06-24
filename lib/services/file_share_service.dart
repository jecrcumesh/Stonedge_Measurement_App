import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

class FileShareService {
  static Future<void> shareFile(
    BuildContext context,
    String filePath,
  ) async {

    final box = context.findRenderObject() as RenderBox?;

    await Share.shareXFiles(
      [XFile(filePath)],
      sharePositionOrigin:
          box!.localToGlobal(Offset.zero) &
          box.size,
    );
  }
}