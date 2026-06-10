import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../models/models.dart';
import '../widgets/common_widgets.dart';
import 'payment_screen.dart';
import 'reviews_screen.dart';

// ── PromoCode model (shared) ─────────────────────────────────────────────────
class _Promo {
  final String code;
  final String title;
  final String discount;
  final String validity;
  final Color color;

  const _Promo(this.code, this.title, this.discount, this.validity, this.color);
}

const _promos = [
  _Promo('mypromocode2020', 'Personal offer', '10% off', '6 days remaining',
      AppTheme.primary),
  _Promo('summer2020', 'Summer Sale', '15%', '23 days remaining',
      Colors.amber),
  _Promo('personal22', 'Personal offer', '22% off', '6 days remaining',
      AppTheme.black),
];

// ── ProfileScreen ─────────────────────────────────────────────────────────────
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('My profile',
                      style: TextStyle(
                          fontSize: 28, fontWeight: FontWeight.w800)),
                  IconButton(
                      icon: const Icon(Icons.search), onPressed: () {}),
                ],
              ),
            ),
            // Avatar + name
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 32,
                    backgroundColor: AppTheme.grey,
                    backgroundImage: const NetworkImage(
                        'https://images.unsplash.com/photo-1494790108377-be9c29b29330?w=100'),
                    onBackgroundImageError: (_, __) {},
                    child: null,
                  ),
                  const SizedBox(width: 16),
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Matilda Brown',
                          style: TextStyle(
                              fontSize: 18, fontWeight: FontWeight.w700)),
                      Text('matildabrown@mail.com',
                          style: TextStyle(
                              color: AppTheme.greyText, fontSize: 13)),
                    ],
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                children: [
                  _tile(context, 'My orders', 'Already have 12 orders',
                      Icons.shopping_bag_outlined, () {
                    Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const MyOrdersScreen()));
                  }),
                  _tile(context, 'Shipping addresses', '3 addresses',
                      Icons.location_on_outlined, () {
                    Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const ShippingAddressScreen()));
                  }),
                  _tile(context, 'Payment methods', 'Visa  **34',
                      Icons.credit_card_outlined, () {
                    Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const PaymentMethodsScreen()));
                  }),
                  _tile(context, 'Promocodes', 'You have special promocodes',
                      Icons.local_offer_outlined, () {
                    Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const PromocodesScreen()));
                  }),
                  _tile(context, 'My reviews', 'Reviews for 4 items',
                      Icons.star_border, () {
                    Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const ReviewsScreen()));
                  }),
                  _tile(
                      context,
                      'Settings',
                      'Notifications, password',
                      Icons.settings_outlined, () {
                    Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const SettingsScreen()));
                  }),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _tile(BuildContext context, String title, String subtitle,
      IconData icon, VoidCallback onTap) {
    return Column(
      children: [
        ListTile(
          leading: Icon(icon, color: AppTheme.black, size: 22),
          title: Text(title,
              style: const TextStyle(fontWeight: FontWeight.w500)),
          subtitle: Text(subtitle,
              style: const TextStyle(color: AppTheme.greyText, fontSize: 12)),
          trailing: const Icon(Icons.chevron_right, color: AppTheme.greyText),
          onTap: onTap,
        ),
        const Divider(height: 1, indent: 16),
      ],
    );
  }
}

// ── PromocodesScreen ──────────────────────────────────────────────────────────
class PromocodesScreen extends StatelessWidget {
  const PromocodesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Promocodes'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('Your special promo codes',
              style: TextStyle(color: AppTheme.greyText, fontSize: 13)),
          const SizedBox(height: 16),
          ..._promos.map((p) => _promoCard(context, p)),
        ],
      ),
    );
  }

  Widget _promoCard(BuildContext context, _Promo p) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.greyBorder),
      ),
      child: Row(
        children: [
          // Colored left badge
          Container(
            width: 90,
            height: 88,
            decoration: BoxDecoration(
              color: p.color,
              borderRadius:
                  const BorderRadius.horizontal(left: Radius.circular(11)),
            ),
            child: Center(
              child: Text(p.discount,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: 16)),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(p.title,
                      style: const TextStyle(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 2),
                  Text(p.code,
                      style: TextStyle(
                          color: p.color,
                          fontSize: 13,
                          fontWeight: FontWeight.w500)),
                  const SizedBox(height: 2),
                  Text(p.validity,
                      style: const TextStyle(
                          color: AppTheme.greyText, fontSize: 12)),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 14),
            child: GestureDetector(
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Code "${p.code}" copied!'),
                    duration: const Duration(seconds: 1),
                  ),
                );
              },
              child: const Icon(Icons.copy, color: AppTheme.greyText, size: 20),
            ),
          ),
        ],
      ),
    );
  }
}

// ── MyOrdersScreen ────────────────────────────────────────────────────────────
class MyOrdersScreen extends StatefulWidget {
  const MyOrdersScreen({super.key});

  @override
  State<MyOrdersScreen> createState() => _MyOrdersScreenState();
}

class _MyOrdersScreenState extends State<MyOrdersScreen> {
  int _tab = 0;
  final _tabs = ['Delivered', 'Processing', 'Cancelled'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('My Orders'),
        actions: [
          IconButton(icon: const Icon(Icons.search), onPressed: () {})
        ],
      ),
      body: Column(
        children: [
          // Tab bar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: _tabs.asMap().entries.map((e) {
                final selected = e.key == _tab;
                return GestureDetector(
                  onTap: () => setState(() => _tab = e.key),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.only(right: 8),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: selected ? AppTheme.black : Colors.transparent,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                          color: selected
                              ? AppTheme.black
                              : AppTheme.greyBorder),
                    ),
                    child: Text(
                      e.value,
                      style: TextStyle(
                        color: selected ? Colors.white : AppTheme.greyText,
                        fontWeight: selected
                            ? FontWeight.w600
                            : FontWeight.normal,
                        fontSize: 13,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: AppData.orders.length,
              itemBuilder: (context, i) {
                final order = AppData.orders[i];
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    border: Border.all(color: AppTheme.greyBorder),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Order №${order.orderNumber}',
                              style: const TextStyle(
                                  fontWeight: FontWeight.w600)),
                          Text(order.date,
                              style: const TextStyle(
                                  color: AppTheme.greyText, fontSize: 12)),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text('Tracking number: ${order.trackingNumber}',
                          style: const TextStyle(
                              color: AppTheme.greyText, fontSize: 12)),
                      const SizedBox(height: 4),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Quantity: ${order.quantity}',
                              style: const TextStyle(
                                  color: AppTheme.greyText, fontSize: 12)),
                          Text(
                              'Total Amount: \$${order.totalAmount.toInt()}',
                              style: const TextStyle(
                                  color: AppTheme.greyText, fontSize: 12)),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          OutlinedButton(
                            onPressed: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (_) =>
                                        OrderDetailScreen(order: order))),
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(
                                  color: AppTheme.greyBorder),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8)),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 20, vertical: 8),
                            ),
                            child: const Text('Details',
                                style: TextStyle(color: AppTheme.black)),
                          ),
                          Text(order.status,
                              style: const TextStyle(
                                  color: Colors.green,
                                  fontWeight: FontWeight.w600)),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// ── OrderDetailScreen ─────────────────────────────────────────────────────────
class OrderDetailScreen extends StatelessWidget {
  final Order order;
  const OrderDetailScreen({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Order Details'),
        actions: [
          IconButton(icon: const Icon(Icons.search), onPressed: () {})
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Order №${order.orderNumber}',
                    style: const TextStyle(fontWeight: FontWeight.w600)),
                Text(order.date,
                    style: const TextStyle(
                        color: AppTheme.greyText, fontSize: 12)),
              ],
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Tracking number: ${order.trackingNumber}',
                    style: const TextStyle(
                        color: AppTheme.greyText, fontSize: 12)),
                Text(order.status,
                    style: const TextStyle(
                        color: Colors.green, fontWeight: FontWeight.w600)),
              ],
            ),
            const SizedBox(height: 16),
            Text('${order.quantity} items',
                style: const TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 12),
            ...List.generate(
                3,
                (i) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Row(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Container(
                              width: 80,
                              height: 80,
                              color: AppTheme.grey,
                              child: const Icon(Icons.image_outlined,
                                  color: AppTheme.greyText),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Item ${i + 1}',
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w600)),
                                const Text('Fashion item',
                                    style: TextStyle(
                                        color: AppTheme.greyText,
                                        fontSize: 12)),
                                const Text('Color: Gray  Size: L',
                                    style: TextStyle(
                                        color: AppTheme.greyText,
                                        fontSize: 12)),
                                const Text('Units: 1',
                                    style: TextStyle(
                                        color: AppTheme.greyText,
                                        fontSize: 12)),
                              ],
                            ),
                          ),
                          Text('\$${(i + 1) * 20}',
                              style: const TextStyle(
                                  fontWeight: FontWeight.w600)),
                        ],
                      ),
                    )),
            const Divider(),
            const SizedBox(height: 4),
            const Text('Order information',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
            const SizedBox(height: 10),
            _infoRow('Shipping Address',
                '3 Newbridge Court, Chino Hills,\nCA 91709, United States'),
            _infoRow('Payment method', '**** **** **** 3947'),
            _infoRow('Delivery method', 'FedEx, 3 days, \$15'),
            _infoRow('Discount', '10%, Personal promo code'),
            _infoRow('Total Amount',
                '\$${order.totalAmount.toInt()}',
                bold: true),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {},
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 48),
                      side: const BorderSide(color: AppTheme.greyBorder),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30)),
                    ),
                    child: const Text('Reorder',
                        style: TextStyle(color: AppTheme.black)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: RedButton(
                    text: 'Leave feedback',
                    onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const WriteReviewScreen())),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(String label, String value, {bool bold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 130,
            child: Text(label,
                style: const TextStyle(
                    color: AppTheme.greyText, fontSize: 13)),
          ),
          Expanded(
            child: Text(value,
                style: TextStyle(
                    fontSize: 13,
                    fontWeight:
                        bold ? FontWeight.w700 : FontWeight.normal)),
          ),
        ],
      ),
    );
  }
}

// ── SettingsScreen ────────────────────────────────────────────────────────────
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _sales = true;
  bool _newArrivals = false;
  bool _deliveryChanges = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Settings'),
        actions: [
          IconButton(icon: const Icon(Icons.search), onPressed: () {})
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 16, 16, 4),
              child: Text('Personal Information',
                  style: TextStyle(
                      fontSize: 15, fontWeight: FontWeight.w600)),
            ),
            ListTile(
              title: const Text('Full name & Date of birth'),
              subtitle: const Text('Matilda Brown',
                  style: TextStyle(color: AppTheme.greyText, fontSize: 12)),
              trailing: const Icon(Icons.chevron_right, color: AppTheme.greyText),
              onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => const PersonalInfoScreen())),
            ),
            const Divider(height: 1, indent: 16),
            ListTile(
              title: const Text('Password'),
              subtitle: const Text('Password settings',
                  style: TextStyle(color: AppTheme.greyText, fontSize: 12)),
              trailing: TextButton(
                onPressed: () => _showPasswordChange(context),
                child: const Text('Change',
                    style: TextStyle(color: AppTheme.greyText, fontSize: 13)),
              ),
              onTap: () => _showPasswordChange(context),
            ),
            const Divider(height: 1, indent: 16),
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 20, 16, 4),
              child: Text('Notifications',
                  style: TextStyle(
                      fontSize: 15, fontWeight: FontWeight.w600)),
            ),
            SwitchListTile(
              title: const Text('Sales'),
              value: _sales,
              activeColor: Colors.green,
              onChanged: (v) => setState(() => _sales = v),
            ),
            const Divider(height: 1, indent: 16),
            SwitchListTile(
              title: const Text('New arrivals'),
              value: _newArrivals,
              activeColor: Colors.green,
              onChanged: (v) => setState(() => _newArrivals = v),
            ),
            const Divider(height: 1, indent: 16),
            SwitchListTile(
              title: const Text('Delivery status changes'),
              value: _deliveryChanges,
              activeColor: Colors.green,
              onChanged: (v) => setState(() => _deliveryChanges = v),
            ),
          ],
        ),
      ),
    );
  }

  void _showPasswordChange(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => Padding(
        padding: EdgeInsets.only(
            left: 16,
            right: 16,
            top: 16,
            bottom: MediaQuery.of(context).viewInsets.bottom + 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                    color: AppTheme.greyBorder,
                    borderRadius: BorderRadius.circular(2))),
            const SizedBox(height: 16),
            const Text('Password Change',
                style:
                    TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
            const SizedBox(height: 20),
            const TextField(
              obscureText: true,
              decoration: InputDecoration(labelText: 'Old Password'),
            ),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () {},
                child: const Text('Forgot Password?',
                    style: TextStyle(
                        color: AppTheme.greyText, fontSize: 12)),
              ),
            ),
            const TextField(
              obscureText: true,
              decoration: InputDecoration(labelText: 'New Password'),
            ),
            const SizedBox(height: 12),
            const TextField(
              obscureText: true,
              decoration:
                  InputDecoration(labelText: 'Repeat New Password'),
            ),
            const SizedBox(height: 24),
            RedButton(
              text: 'SAVE PASSWORD',
              onPressed: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Password changed!')),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

// ── PersonalInfoScreen ────────────────────────────────────────────────────────
class PersonalInfoScreen extends StatefulWidget {
  const PersonalInfoScreen({super.key});

  @override
  State<PersonalInfoScreen> createState() => _PersonalInfoScreenState();
}

class _PersonalInfoScreenState extends State<PersonalInfoScreen> {
  final _nameCtrl =
      TextEditingController(text: 'Matilda Brown');
  final _dobCtrl =
      TextEditingController(text: '12/12/1989');

  @override
  void dispose() {
    _nameCtrl.dispose();
    _dobCtrl.dispose();
    super.dispose();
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
        title: const Text('Personal Information'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Avatar
            Center(
              child: Stack(
                children: [
                  const CircleAvatar(
                    radius: 48,
                    backgroundImage: NetworkImage(
                        'https://images.unsplash.com/photo-1494790108377-be9c29b29330?w=200'),
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Container(
                      width: 30,
                      height: 30,
                      decoration: const BoxDecoration(
                        color: AppTheme.primary,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.camera_alt,
                          size: 16, color: Colors.white),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),
            const Text('Personal Information',
                style:
                    TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
            const SizedBox(height: 12),
            TextField(
              controller: _nameCtrl,
              decoration: const InputDecoration(
                  labelText: 'Full name',
                  floatingLabelBehavior: FloatingLabelBehavior.always),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _dobCtrl,
              decoration: const InputDecoration(
                labelText: 'Date of birth',
                floatingLabelBehavior: FloatingLabelBehavior.always,
                suffixIcon:
                    Icon(Icons.calendar_today_outlined, size: 18),
              ),
              readOnly: true,
              onTap: () async {
                final d = await showDatePicker(
                  context: context,
                  initialDate: DateTime(1989, 12, 12),
                  firstDate: DateTime(1900),
                  lastDate: DateTime.now(),
                  builder: (ctx, child) => Theme(
                    data: Theme.of(ctx).copyWith(
                      colorScheme: const ColorScheme.light(
                          primary: AppTheme.primary),
                    ),
                    child: child!,
                  ),
                );
                if (d != null) {
                  _dobCtrl.text =
                      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';
                }
              },
            ),
            const SizedBox(height: 32),
            RedButton(
              text: 'SAVE CHANGES',
              onPressed: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Profile updated!')),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}