// ignore_for_file: use_build_context_synchronously

import 'package:flutter/material.dart';
import 'package:aqua_fill/e_receipt_page.dart';

class MyCartPage extends StatefulWidget {
  final String title;
  final String imagePath;
  final double price;
  final int quantity;
  final String selectedAddress;

  const MyCartPage({
    super.key,
    required this.title,
    required this.imagePath,
    required this.price,
    required this.quantity,
    required this.selectedAddress,
  });

  @override
  State<MyCartPage> createState() => _MyCartPageState();
}

class _MyCartPageState extends State<MyCartPage> {
  String _orderType = "Deliver"; // default
  TimeOfDay? _selectedPickUpTime;
  bool _usePoints = false;

  @override
  Widget build(BuildContext context) {
    double totalPrice = widget.price * widget.quantity;
    double deliveryCharge = _orderType == "Deliver" ? 20.0 : 0.0;
    double taxes = widget.quantity * 2.0; // 2 pesos per qty
    double discount = 10.0;

    int points = widget.quantity; // points earned
    double subtotal = totalPrice + deliveryCharge + taxes - discount;

    if (_usePoints) {
      subtotal -= points;
      if (subtotal < 0) subtotal = 0; // safety net
    }

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        automaticallyImplyLeading: false,
        elevation: 0,
        title: const Text(
          "My Cart",
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: Colors.black,
          ),
        ),
        centerTitle: true,
        leading: IconButton(
          onPressed: () {
            Navigator.pop(context);
          },
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: Colors.black,
            size: 20,
          ),
        ),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Image.asset(
                  widget.imagePath,
                  height: 70,
                  width: 70,
                  fit: BoxFit.contain,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.title,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text("Qty: ${widget.quantity}"),
                      Text("₱${widget.price.toStringAsFixed(2)} each"),
                    ],
                  ),
                ),
                Text(
                  "₱${totalPrice.toStringAsFixed(2)}",
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),

            const Divider(height: 32, thickness: 1, color: Color(0xFFEFEFEF)),

            Container(
              padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 0),
              decoration: BoxDecoration(
                color: Colors.grey[50],
                borderRadius: BorderRadius.circular(2),
              ),
              child: _summaryRow(
                "Default Price",
                "₱${totalPrice.toStringAsFixed(2)}",
              ),
            ),
            const SizedBox(height: 4),
            _summaryRow(
              "Delivery Charge",
              "₱${deliveryCharge.toStringAsFixed(2)}",
            ),
            _summaryRow("Taxes", "₱${taxes.toStringAsFixed(2)}"),
            _summaryRow("Discount", "-₱${discount.toStringAsFixed(2)}"),
            if (_usePoints) _summaryRow("Points Used", "-₱$points"),

            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 0),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(2),
              ),
              child: _summaryRow(
                "Subtotal",
                "₱${subtotal.toStringAsFixed(2)}",
                isBold: true,
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "Voucher Stick Available ($points)",
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.normal,
                  ),
                ),
                Switch(
                  value: _usePoints,
                  activeColor: Colors.blue,
                  onChanged: (value) {
                    setState(() {
                      _usePoints = value;
                    });
                  },
                ),
              ],
            ),

            const Divider(height: 32, thickness: 1, color: Color(0xFFEFEFEF)),

            const Text(
              "Order Type",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                _orderTypeButton("Deliver"),
                const SizedBox(width: 10),
                _orderTypeButton("Pick Up"),
              ],
            ),

            if (_orderType == "Pick Up") ...[
              const SizedBox(height: 16),
              const Text(
                "Choose Pick Up Time",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              GestureDetector(
                onTap: () async {
                  final TimeOfDay? pickedTime = await showTimePicker(
                    context: context,
                    initialTime: TimeOfDay.now(),
                  );
                  if (pickedTime != null) {
                    setState(() {
                      _selectedPickUpTime = pickedTime;
                    });
                  }
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    vertical: 14,
                    horizontal: 16,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(48),
                    border: Border.all(color: Colors.grey.shade400),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _selectedPickUpTime == null
                            ? "Select Time"
                            : _selectedPickUpTime!.format(context),
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const Icon(Icons.access_time, color: Colors.black54),
                    ],
                  ),
                ),
              ),
            ],

            const SizedBox(height: 20),

            const Text(
              "Address",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade400),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.location_on, color: Colors.black),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      _orderType == "Deliver"
                          ? widget.selectedAddress
                          : "Store Pickup Address: 123 Water St, City Center",
                      style: const TextStyle(fontSize: 14),
                    ),
                  ),
                  if (_orderType == "Deliver")
                    TextButton(
                      onPressed: () {},
                      child: const Text(
                        "Change",
                        style: TextStyle(color: Colors.grey),
                      ),
                    ),
                ],
              ),
            ),

            const SizedBox(height: 100),
          ],
        ),
      ),

      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.blue,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 14),
          ),
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => EReceiptPage(
                  orderId: "ORD123456",
                  orderType: _orderType,
                  deliveryAddress: _orderType == "Deliver"
                      ? widget.selectedAddress
                      : "Store Pickup Address: 123 Water St, City Center",
                  orderDate: DateTime.now(),
                  couponCode: "AQUA10",
                  subtotal: subtotal,
                  taxes: taxes,
                  deliveryCharge: deliveryCharge,
                  discount: discount,
                  voucherStick: _usePoints ? points.toDouble() : 0.0,
                ),
              ),
            );
          },
          child: const Text(
            "Place Order",
            style: TextStyle(fontSize: 16, color: Colors.white),
          ),
        ),
      ),
    );
  }

  Widget _summaryRow(String label, String value, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }

  Widget _orderTypeButton(String type) {
    final isSelected = _orderType == type;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _orderType = type;
          });
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? Colors.blue : const Color(0xFFF3F3F3),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: Colors.grey.shade400),
          ),
          child: Center(
            child: Text(
              type,
              style: TextStyle(
                color: isSelected ? Colors.white : const Color(0xFF008CFF),
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
