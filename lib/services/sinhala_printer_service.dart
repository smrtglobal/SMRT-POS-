import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:image/image.dart' as img;
import 'package:print_bluetooth_thermal/print_bluetooth_thermal.dart';

class SinhalaPrinterService {
  Future<List<BluetoothInfo>> getPairedPrinters() async {
    return await PrintBluetoothThermal.pairedBluetooths;
  }

  Future<bool> connect(String mac) async {
    final connected = await PrintBluetoothThermal.connectionStatus;
    if (connected) return true;
    return await PrintBluetoothThermal.connect(macPrinterAddress: mac);
  }

  Future<void> printBoundary(GlobalKey key, {required String mac}) async {
    if (mac.isEmpty) {
      throw Exception('Settings වලින් Bluetooth Printer එක තෝරන්න.');
    }
    final ok = await connect(mac);
    if (!ok) {
      throw Exception('Printer එකට connect වෙන්න බැරි වුණා.');
    }

    final boundary = key.currentContext?.findRenderObject() as RenderRepaintBoundary?;
    if (boundary == null) return;

    final ui.Image raw = await boundary.toImage(pixelRatio: 1.0);
    final ByteData? pngData = await raw.toByteData(format: ui.ImageByteFormat.png);
    if (pngData == null) return;

    final decoded = img.decodeImage(pngData.buffer.asUint8List());
    if (decoded == null) return;

    final resized = img.copyResize(decoded, width: 384);
    final gray = img.grayscale(resized);

    final int w = gray.width;
    final int h = gray.height;
    final int bytesPerRow = (w + 7) ~/ 8;

    final List<int> bytes = [
      0x1B, 0x40, // Init
      0x1B, 0x61, 0x01, // Center
      0x1D, 0x76, 0x30, 0x00,
      bytesPerRow & 0xFF,
      (bytesPerRow >> 8) & 0xFF,
      h & 0xFF,
      (h >> 8) & 0xFF,
    ];

    for (int y = 0; y < h; y++) {
      for (int xb = 0; xb < bytesPerRow; xb++) {
        int b = 0;
        for (int bit = 0; bit < 8; bit++) {
          final x = xb * 8 + bit;
          if (x < w && img.getLuminance(gray.getPixel(x, y)) < 160) {
            b |= (1 << (7 - bit));
          }
        }
        bytes.add(b);
      }
    }

    bytes.addAll([0x1B, 0x64, 0x04]); // Feed 4 lines
    await PrintBluetoothThermal.writeBytes(bytes);
  }
}
