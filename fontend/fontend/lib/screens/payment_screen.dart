import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';

// ── PaymentMethodsScreen ─────────────────────────────────────────────────────
class PaymentMethodsScreen extends StatefulWidget {
  final int selectedIndex;
  final void Function(int)? onSelect;

  const PaymentMethodsScreen({
    super.key,
    this.selectedIndex = 0,
    this.onSelect,
  });

  @override
  State<PaymentMethodsScreen> createState() => _PaymentMethodsScreenState();
}

class _PaymentMethodsScreenState extends State<PaymentMethodsScreen> {
  late int _defaultCard;

  final _cards = [
    {
      'number': '3947',
      'holder': 'Jennyfer Doe',
      'expiry': '05/23',
      'isVisa': false,
      'color': const Color(0xFF2D2D2D),
    },
    {
      'number': '4546',
      'holder': 'Jennyfer Doe',
      'expiry': '11/22',
      'isVisa': true,
      'color': const Color(0xFF9E9E9E),
    },
  ];

  @override
  void initState() {
    super.initState();
    _defaultCard = widget.selectedIndex;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Payment methods'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Your payment cards',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
            const SizedBox(height: 16),
            ...List.generate(_cards.length, (i) {
              final c = _cards[i];
              return Column(
                children: [
                  _buildCard(
                    index: i,
                    color: c['color'] as Color,
                    number: c['number'] as String,
                    holder: c['holder'] as String,
                    expiry: c['expiry'] as String,
                    isVisa: c['isVisa'] as bool,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Checkbox(
                        value: _defaultCard == i,
                        onChanged: (v) {
                          setState(() => _defaultCard = i);
                          widget.onSelect?.call(i);
                        },
                        activeColor: AppTheme.primary,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(4)),
                      ),
                      const Text('Use as default payment method',
                          style: TextStyle(fontSize: 13)),
                    ],
                  ),
                  const SizedBox(height: 16),
                ],
              );
            }),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddCard(context),
        backgroundColor: AppTheme.black,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _buildCard({
    required int index,
    required Color color,
    required String number,
    required String holder,
    required String expiry,
    required bool isVisa,
  }) {
    final isSelected = _defaultCard == index;
    return GestureDetector(
      onTap: () {
        setState(() => _defaultCard = index);
        widget.onSelect?.call(index);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: double.infinity,
        height: 160,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(16),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                      color: AppTheme.primary.withOpacity(0.4),
                      blurRadius: 12,
                      offset: const Offset(0, 4))
                ]
              : [
                  BoxShadow(
                      color: Colors.black.withOpacity(0.15),
                      blurRadius: 8,
                      offset: const Offset(0, 2))
                ],
          border: isSelected
              ? Border.all(color: AppTheme.primary, width: 2)
              : null,
        ),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Icon(Icons.credit_card,
                    color: Colors.white.withOpacity(0.8)),
                if (isVisa)
                  const Text('VISA',
                      style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w900,
                          fontSize: 20,
                          letterSpacing: 1))
                else
                  // Mastercard circles
                  SizedBox(
                    width: 42,
                    height: 28,
                    child: Stack(
                      children: [
                        Positioned(
                          left: 0,
                          child: Container(
                            width: 26,
                            height: 26,
                            decoration: const BoxDecoration(
                              color: Color(0xFFEB001B),
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                        Positioned(
                          right: 0,
                          child: Container(
                            width: 26,
                            height: 26,
                            decoration: BoxDecoration(
                              color: const Color(0xFFF79E1B)
                                  .withOpacity(0.85),
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
            Text('* * * *   * * * *   * * * *   $number',
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    letterSpacing: 2,
                    fontWeight: FontWeight.w500)),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Card Holder Name',
                        style:
                            TextStyle(color: Colors.white54, fontSize: 10)),
                    Text(holder,
                        style: const TextStyle(
                            color: Colors.white, fontSize: 13)),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    const Text('Expiry Date',
                        style:
                            TextStyle(color: Colors.white54, fontSize: 10)),
                    Text(expiry,
                        style: const TextStyle(
                            color: Colors.white, fontSize: 13)),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showAddCard(BuildContext context) {
    final nameCtrl = TextEditingController();
    final numberCtrl = TextEditingController();
    final expiryCtrl = TextEditingController();
    final cvvCtrl = TextEditingController();
    bool setDefault = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => StatefulBuilder(
        builder: (ctx, setSheet) => Padding(
          padding: EdgeInsets.only(
              left: 16,
              right: 16,
              top: 16,
              bottom: MediaQuery.of(context).viewInsets.bottom + 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                        color: AppTheme.greyBorder,
                        borderRadius: BorderRadius.circular(2))),
              ),
              const SizedBox(height: 16),
              const Center(
                child: Text('Add new card',
                    style: TextStyle(
                        fontSize: 16, fontWeight: FontWeight.w600)),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: 'Name on card'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: numberCtrl,
                decoration: InputDecoration(
                  labelText: 'Card number',
                  hintText: '5546 8205 3693 3947',
                  suffixIcon: Container(
                    margin: const EdgeInsets.all(8),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppTheme.primary,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: const Text('MC',
                        style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 12)),
                  ),
                ),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: expiryCtrl,
                      decoration: const InputDecoration(
                          labelText: 'Expire Date', hintText: '05/23'),
                      keyboardType: TextInputType.datetime,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: TextField(
                      controller: cvvCtrl,
                      obscureText: true,
                      decoration: InputDecoration(
                        labelText: 'CVV',
                        hintText: '567',
                        suffixIcon: IconButton(
                          icon: const Icon(Icons.help_outline, size: 18),
                          onPressed: () {},
                        ),
                      ),
                      keyboardType: TextInputType.number,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Checkbox(
                    value: setDefault,
                    onChanged: (v) => setSheet(() => setDefault = v!),
                    activeColor: AppTheme.primary,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(4)),
                  ),
                  const Text('Set as default payment method',
                      style: TextStyle(fontSize: 13)),
                ],
              ),
              const SizedBox(height: 8),
              RedButton(
                text: 'ADD CARD',
                onPressed: () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Card added!')),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── ShippingAddressScreen ─────────────────────────────────────────────────────
class ShippingAddressScreen extends StatefulWidget {
  final int selectedIndex;
  final void Function(int)? onSelect;

  const ShippingAddressScreen({
    super.key,
    this.selectedIndex = 0,
    this.onSelect,
  });

  @override
  State<ShippingAddressScreen> createState() => _ShippingAddressScreenState();
}

class _ShippingAddressScreenState extends State<ShippingAddressScreen> {
  late int _selectedAddress;
  final _addresses = [
    {
      'name': 'Jane Doe',
      'address': '3 Newbridge Court',
      'city': 'Chino Hills, CA 91709, United States'
    },
    {
      'name': 'John Doe',
      'address': '3 Newbridge Court',
      'city': 'Chino Hills, CA 91709, United States'
    },
    {
      'name': 'John Doe',
      'address': '51 Riverside',
      'city': 'Chino Hills, CA 91709, United States'
    },
  ];

  @override
  void initState() {
    super.initState();
    _selectedAddress = widget.selectedIndex;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Shipping Addresses'),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _addresses.length,
        itemBuilder: (context, i) {
          final addr = _addresses[i];
          final isSelected = i == _selectedAddress;
          return GestureDetector(
            onTap: () {
              setState(() => _selectedAddress = i);
              widget.onSelect?.call(i);
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                border: Border.all(
                    color: isSelected ? AppTheme.primary : AppTheme.greyBorder,
                    width: isSelected ? 1.5 : 1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(addr['name']!,
                          style: const TextStyle(fontWeight: FontWeight.w600)),
                      TextButton(
                        onPressed: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => AddShippingAddressScreen(
                                      existing: addr,
                                    ))),
                        child: const Text('Edit',
                            style: TextStyle(color: AppTheme.primary)),
                      ),
                    ],
                  ),
                  Text(addr['address']!,
                      style: const TextStyle(
                          color: AppTheme.greyText, fontSize: 13)),
                  Text(addr['city']!,
                      style: const TextStyle(
                          color: AppTheme.greyText, fontSize: 13)),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Checkbox(
                        value: isSelected,
                        onChanged: (v) {
                          setState(() => _selectedAddress = i);
                          widget.onSelect?.call(i);
                        },
                        activeColor: AppTheme.primary,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(4)),
                      ),
                      const Text('Use as the shipping address',
                          style: TextStyle(fontSize: 13)),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(context,
            MaterialPageRoute(builder: (_) => const AddShippingAddressScreen())),
        backgroundColor: AppTheme.black,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}

// ── AddShippingAddressScreen ──────────────────────────────────────────────────
class AddShippingAddressScreen extends StatelessWidget {
  final Map<String, String>? existing;

  const AddShippingAddressScreen({super.key, this.existing});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(existing != null ? 'Edit Address' : 'Adding Shipping Address'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              decoration: const InputDecoration(labelText: 'Full name'),
              controller: TextEditingController(
                  text: existing?['name'] ?? ''),
            ),
            const SizedBox(height: 12),
            TextField(
              decoration: const InputDecoration(
                  labelText: 'Address', hintText: '3 Newbridge Court'),
              controller: TextEditingController(
                  text: existing?['address'] ?? ''),
            ),
            const SizedBox(height: 12),
            const TextField(
                decoration: InputDecoration(
                    labelText: 'City', hintText: 'Chino Hills')),
            const SizedBox(height: 12),
            const TextField(
                decoration: InputDecoration(
                    labelText: 'State/Province/Region',
                    hintText: 'California')),
            const SizedBox(height: 12),
            const TextField(
                decoration: InputDecoration(
                    labelText: 'Zip Code (Postal Code)', hintText: '91709')),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: const TextField(
                    decoration: InputDecoration(
                        labelText: 'Country', hintText: 'United States'),
                  ),
                ),
                const Icon(Icons.chevron_right, color: AppTheme.greyText),
              ],
            ),
            const SizedBox(height: 28),
            RedButton(
              text: 'SAVE ADDRESS',
              onPressed: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Address saved!')),
                );
              },
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}