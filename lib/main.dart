import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'services/shop_settings_service.dart';
import 'services/sinhala_printer_service.dart';
import 'widgets/sinhala_receipt_widget.dart';

void main() => runApp(const PosApp());

class PosApp extends StatelessWidget {
  const PosApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(fontFamily: 'NotoSinhala', colorSchemeSeed: Colors.teal),
      home: const PosHomePage(),
    );
  }
}

class PosHomePage extends StatefulWidget {
  const PosHomePage({super.key});

  @override
  State<PosHomePage> createState() => _PosHomePageState();
}

class _PosHomePageState extends State<PosHomePage> {
  final _settingsSvc = ShopSettingsService();
  final _printerSvc = SinhalaPrinterService();
  final _receiptKey = GlobalKey();

  final _nameCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();
  final _qtyCtrl = TextEditingController(text: '1');
  final _cashCtrl = TextEditingController();

  String shopName = 'මගේ කඩේ';
  String address = 'සීදුව, ශ්‍රී ලංකාව';
  String phone = '077-0000000';
  String printerMac = '';
  int billCounter = 1;
  bool printing = false;

  final List<CartItem> cart = [];

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    await [
      Permission.bluetoothScan,
      Permission.bluetoothConnect,
      Permission.locationWhenInUse,
    ].request();
    final s = await _settingsSvc.loadSettings();
    setState(() {
      shopName = s['shopName']!;
      address = s['address']!;
      phone = s['phone']!;
      printerMac = s['printerMac']!;
    });
  }

  void _addItem() {
    final name = _nameCtrl.text.trim();
    final price = double.tryParse(_priceCtrl.text.trim()) ?? 0;
    final qty = int.tryParse(_qtyCtrl.text.trim()) ?? 1;
    if (name.isEmpty || price <= 0) return;
    setState(() {
      cart.add(CartItem(name: name, qty: qty, price: price));
      _nameCtrl.clear();
      _priceCtrl.clear();
      _qtyCtrl.text = '1';
    });
  }

  Future<void> _printBill() async {
    if (cart.isEmpty) return;
    setState(() => printing = true);
    try {
      await _printerSvc.printBoundary(_receiptKey, mac: printerMac);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('බිල සාර්ථකව Print වුණා!')),
      );
      setState(() {
        billCounter++;
        cart.clear();
        _cashCtrl.clear();
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    } finally {
      if (mounted) setState(() => printing = false);
    }
  }

  Future<void> _openSettings() async {
    final shopCtrl = TextEditingController(text: shopName);
    final addrCtrl = TextEditingController(text: address);
    final phoneCtrl = TextEditingController(text: phone);
    final macCtrl = TextEditingController(text: printerMac);
    final paired = await _printerSvc.getPairedPrinters();

    if (!mounted) return;
    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Shop & Printer Settings'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: shopCtrl, decoration: const InputDecoration(labelText: 'කඩේ නම')),
              TextField(controller: addrCtrl, decoration: const InputDecoration(labelText: 'ලිපිනය')),
              TextField(controller: phoneCtrl, decoration: const InputDecoration(labelText: 'දුරකථන අංකය')),
              TextField(controller: macCtrl, decoration: const InputDecoration(labelText: 'Printer MAC (XX:XX:XX:XX:XX:XX)')),
              if (paired.isNotEmpty) ...[
                const SizedBox(height: 8),
                ...paired.map((p) => ListTile(
                      dense: true,
                      title: Text(p.name.isEmpty ? p.macAddress : p.name),
                      subtitle: Text(p.macAddress),
                      onTap: () => macCtrl.text = p.macAddress,
                    )),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              await _settingsSvc.saveSettings(
                shopName: shopCtrl.text,
                address: addrCtrl.text,
                phone: phoneCtrl.text,
                printerMac: macCtrl.text,
              );
              setState(() {
                shopName = shopCtrl.text.trim();
                address = addrCtrl.text.trim();
                phone = phoneCtrl.text.trim();
                printerMac = macCtrl.text.trim();
              });
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final total = cart.fold<double>(0, (s, i) => s + i.total);
    final cash = double.tryParse(_cashCtrl.text.trim()) ?? total;

    return Scaffold(
      appBar: AppBar(
        title: Text(shopName),
        actions: [
          IconButton(onPressed: _openSettings, icon: const Icon(Icons.settings)),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8),
            child: Row(
              children: [
                Expanded(flex: 4, child: TextField(controller: _nameCtrl, decoration: const InputDecoration(labelText: 'භාණ්ඩය'))),
                const SizedBox(width: 6),
                Expanded(flex: 2, child: TextField(controller: _qtyCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Qty'))),
                const SizedBox(width: 6),
                Expanded(flex: 3, child: TextField(controller: _priceCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'රු.'))),
                IconButton(onPressed: _addItem, icon: const Icon(Icons.add_circle, size: 32)),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: cart.length,
              itemBuilder: (_, i) {
                final item = cart[i];
                return ListTile(
                  title: Text('${item.name} x${item.qty}'),
                  trailing: Text('රු. ${item.total.toStringAsFixed(2)}'),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              children: [
                Text('මුළු එකතුව: රු. ${total.toStringAsFixed(2)}', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                TextField(controller: _cashCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'ලැබුණු මුදල (රු.)')),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: printing ? null : _printBill,
                    icon: const Icon(Icons.print),
                    label: Text(printing ? 'Print වෙමින් පවතී...' : '58mm Bill Print කරන්න'),
                  ),
                ),
              ],
            ),
          ),
          // Offscreen 384px Sinhala receipt renderer
          Offstage(
            offstage: true,
            child: RepaintBoundary(
              key: _receiptKey,
              child: SinhalaReceiptWidget(
                shopName: shopName,
                address: address,
                phone: phone,
                billNo: '#${billCounter.toString().padLeft(6, '0')}',
                dateTime: DateTime.now(),
                items: cart,
                cash: cash,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
