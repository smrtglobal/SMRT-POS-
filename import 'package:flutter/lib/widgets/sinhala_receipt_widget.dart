import 'package:flutter/material.dart';

class CartItem {
  final String name;
  final int qty;
  final double price;

  CartItem({required this.name, required this.qty, required this.price});
  double get total => qty * price;
}

class SinhalaReceiptWidget extends StatelessWidget {
  final String shopName;
  final String address;
  final String phone;
  final String billNo;
  final DateTime dateTime;
  final List<CartItem> items;
  final double cash;

  const SinhalaReceiptWidget({
    super.key,
    required this.shopName,
    required this.address,
    required this.phone,
    required this.billNo,
    required this.dateTime,
    required this.items,
    required this.cash,
  });

  String _lkr(double v) => 'රු. ${v.toStringAsFixed(2)}';

  @override
  Widget build(BuildContext context) {
    final total = items.fold<double>(0, (sum, i) => sum + i.total);
    final balance = cash - total;

    return Container(
      width: 384, // 58mm printable width @ 203 dpi
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
      child: DefaultTextStyle(
        style: const TextStyle(
          fontFamily: 'NotoSinhala',
          color: Colors.black,
          fontSize: 17,
          height: 1.35,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              shopName,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
            ),
            if (address.isNotEmpty)
              Text(address, textAlign: TextAlign.center, style: const TextStyle(fontSize: 15)),
            if (phone.isNotEmpty)
              Text('දුරකථන: $phone', textAlign: TextAlign.center, style: const TextStyle(fontSize: 15)),
            const Divider(color: Colors.black, thickness: 1.5),
            Text('බිල් අංකය: $billNo'),
            Text(
              'දිනය: ${dateTime.year}-${dateTime.month.toString().padLeft(2, '0')}-${dateTime.day.toString().padLeft(2, '0')} '
              '${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}',
            ),
            const Divider(color: Colors.black, thickness: 1.5),
            const Row(
              children: [
                Expanded(flex: 5, child: Text('භාණ්ඩය', style: TextStyle(fontWeight: FontWeight.bold))),
                Expanded(flex: 2, child: Text('ප්‍රමාණය', textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.bold))),
                Expanded(flex: 4, child: Text('මුදල', textAlign: TextAlign.right, style: TextStyle(fontWeight: FontWeight.bold))),
              ],
            ),
            const Divider(color: Colors.black),
            ...items.map((i) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 3),
                  child: Row(
                    children: [
                      Expanded(flex: 5, child: Text(i.name)),
                      Expanded(flex: 2, child: Text('${i.qty}', textAlign: TextAlign.center)),
                      Expanded(flex: 4, child: Text(_lkr(i.total), textAlign: TextAlign.right)),
                    ],
                  ),
                )),
            const Divider(color: Colors.black, thickness: 1.5),
            _row('මුළු එකතුව', _lkr(total), bold: true, size: 20),
            _row('ලැබුණු මුදල', _lkr(cash)),
            _row('ඉතිරි මුදල', _lkr(balance), bold: true),
            const Divider(color: Colors.black, thickness: 1.5),
            const SizedBox(height: 6),
            const Text('ස්තූතියි! නැවත එන්න.', textAlign: TextAlign.center, style: TextStyle(fontSize: 17)),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _row(String k, String v, {bool bold = false, double size = 17}) {
    final st = TextStyle(fontSize: size, fontWeight: bold ? FontWeight.bold : FontWeight.normal);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [Text(k, style: st), Text(v, style: st)],
      ),
    );
  }
}
