import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';
import '../state/app_state.dart';
import 'payment_screen.dart';

class CheckoutScreen extends StatefulWidget {
  final double total;
  final double discount;
  final String? promoCode;

  const CheckoutScreen({
    super.key,
    required this.total,
    this.discount = 0,
    this.promoCode,
  });

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  String _selectedDelivery = 'FedEx';
  int _selectedAddress = 0;
  int _selectedCard = 0;

  final _addresses = [
    {
      'name': 'Jane Doe',
      'line1': '3 Newbridge Court',
      'line2': 'Chino Hills, CA 91709, United States',
    },
    {
      'name': 'John Doe',
      'line1': '3 Newbridge Court',
      'line2': 'Chino Hills, CA 91709, United States',
    },
  ];

  final _cards = [
    {'number': '3947', 'type': 'MC'},
    {'number': '4546', 'type': 'Visa'},
  ];

  final _deliveryOptions = [
    {'name': 'FedEx', 'days': '3-5 days', 'price': 15.0},
    {'name': 'USPS', 'days': '1-3 days', 'price': 20.0},
    {'name': 'DHL', 'days': '2-5 days', 'price': 18.0},
  ];

  double get _deliveryPrice {
    return _deliveryOptions.firstWhere(
      (d) => d['name'] == _selectedDelivery,
    )['price'] as double;
  }

  double get _summary {
    return widget.total - widget.discount + _deliveryPrice;
  }

  @override
  Widget build(BuildContext context) {
    final addr = _addresses[_selectedAddress];
    final card = _cards[_selectedCard];

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Checkout',
          style: TextStyle(
            color: AppTheme.black,
            fontWeight: FontWeight.w800,
            fontSize: 22,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Shipping address',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 12),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                border: Border.all(color: AppTheme.greyBorder),
                borderRadius: BorderRadius.circular(8),
                color: Colors.white,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          addr['name']!,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 17,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          addr['line1']!,
                          style: const TextStyle(
                            color: AppTheme.greyText,
                            fontSize: 14,
                          ),
                        ),
                        Text(
                          addr['line2']!,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppTheme.greyText,
                            fontSize: 14,
                            height: 1.3,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  TextButton(
                    onPressed: () async {
                      final result = await Navigator.push<int>(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ShippingAddressScreen(
                            selectedIndex: _selectedAddress,
                            onSelect: (i) {
                              setState(() => _selectedAddress = i);
                            },
                          ),
                        ),
                      );

                      if (result != null) {
                        setState(() => _selectedAddress = result);
                      }
                    },
                    child: const Text(
                      'Change',
                      style: TextStyle(
                        color: AppTheme.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 26),

            const Text(
              'Payment',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 12),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                border: Border.all(color: AppTheme.greyBorder),
                borderRadius: BorderRadius.circular(8),
                color: Colors.white,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        Container(
                          width: 42,
                          height: 28,
                          decoration: BoxDecoration(
                            color: card['type'] == 'MC'
                                ? AppTheme.primary
                                : const Color(0xFF1A1FE8),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Center(
                            child: Text(
                              card['type']!,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Flexible(
                          child: Text(
                            '**** **** **** ${card['number']}',
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 15),
                          ),
                        ),
                      ],
                    ),
                  ),
                  TextButton(
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => PaymentMethodsScreen(
                          selectedIndex: _selectedCard,
                          onSelect: (i) => setState(() => _selectedCard = i),
                        ),
                      ),
                    ),
                    child: const Text(
                      'Change',
                      style: TextStyle(
                        color: AppTheme.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 26),

            const Text(
              'Delivery method',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 12),

            Row(
              children: _deliveryOptions.map((d) {
                final name = d['name'] as String;
                final selected = name == _selectedDelivery;

                return Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _selectedDelivery = name),
                    child: Container(
                      margin: const EdgeInsets.only(right: 8),
                      padding: const EdgeInsets.symmetric(
                        vertical: 14,
                        horizontal: 4,
                      ),
                      decoration: BoxDecoration(
                        border: Border.all(
                          color:
                              selected ? AppTheme.primary : AppTheme.greyBorder,
                          width: selected ? 1.5 : 1,
                        ),
                        borderRadius: BorderRadius.circular(8),
                        color: Colors.white,
                      ),
                      child: Column(
                        children: [
                          Text(
                            name,
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              color:
                                  selected ? AppTheme.primary : AppTheme.black,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            d['days'] as String,
                            style: const TextStyle(
                              color: AppTheme.greyText,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),

            const SizedBox(height: 28),
            const Divider(),

            _summaryRow('Order:', '\$${widget.total.toStringAsFixed(0)}'),
            if (widget.discount > 0)
              _summaryRow(
                'Promo (${widget.promoCode ?? ''}):',
                '-\$${widget.discount.toStringAsFixed(0)}',
                valueColor: Colors.green,
              ),
            _summaryRow(
              'Delivery:',
              '\$${_deliveryPrice.toStringAsFixed(0)}',
            ),
            _summaryRow(
              'Summary:',
              '\$${_summary.toStringAsFixed(0)}',
              bold: true,
            ),

            const SizedBox(height: 24),

            RedButton(
              text: 'SUBMIT ORDER',
              onPressed: () {
                final state = context.read<AppState>();

                state.createOrder(
                  totalAmount: _summary,
                  status: 'Delivered',
                );

                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const SuccessScreen(),
                  ),
                );
              },
            ),

            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _summaryRow(
    String label,
    String value, {
    bool bold = false,
    Color? valueColor,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              color: bold ? AppTheme.black : AppTheme.greyText,
              fontWeight: bold ? FontWeight.w800 : FontWeight.normal,
              fontSize: bold ? 18 : 16,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontWeight: bold ? FontWeight.w800 : FontWeight.normal,
              fontSize: bold ? 20 : 16,
              color: valueColor ?? AppTheme.black,
            ),
          ),
        ],
      ),
    );
  }
}

class SuccessScreen extends StatelessWidget {
  const SuccessScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 80,
                      height: 90,
                      decoration: BoxDecoration(
                        color: Colors.amber,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                        Icons.shopping_bag,
                        color: Colors.white,
                        size: 50,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      width: 70,
                      height: 80,
                      decoration: BoxDecoration(
                        color: AppTheme.primary,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                        Icons.shopping_bag,
                        color: Colors.white,
                        size: 44,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 32),
                const Text(
                  'Success!',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Your order will be delivered soon.\nThank you for choosing our app!',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppTheme.greyText,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 32),
                RedButton(
                  text: 'CONTINUE SHOPPING',
                  onPressed: () =>
                      Navigator.popUntil(context, (r) => r.isFirst),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}