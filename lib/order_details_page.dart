import 'package:aqua_fill/my_cart_page.dart';
import 'package:flutter/material.dart';

class OrderDetailsPage extends StatefulWidget {
  final String profileStore;
  final String title;
  final String imagePath;
  final double price;
  final double rating;
  final int ratingCount;
  final String deliveryTime; // delivery rider availability

  const OrderDetailsPage({
    super.key,
    required this.title,
    required this.imagePath,
    required this.price,
    required this.rating,
    required this.ratingCount,
    required this.profileStore,
    required this.deliveryTime,
  });

  @override
  State<OrderDetailsPage> createState() => _OrderDetailsPageState();
}

class _OrderDetailsPageState extends State<OrderDetailsPage> {
  double? _selectedSize = 7.5;
  int _quantity = 1; // 🆕 selected quantity

  final List<double> sizes = [7.5, 12, 24, 32];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFE082),
      body: SafeArea(
        child: Stack(
          children: [
            // Product image
            Positioned(
              top: 50,
              left: 0,
              right: 0,
              child: Image.asset(
                widget.imagePath,
                height: 220,
                fit: BoxFit.contain,
              ),
            ),

            // Back & Favorite buttons
            Positioned(
              top: 10,
              left: 10,
              child: _circleButton(Icons.arrow_back, () {
                Navigator.pop(context);
              }),
            ),
            Positioned(
              top: 10,
              right: 10,
              child: _circleButton(Icons.favorite_border, () {}),
            ),

            // Bottom details container
            Align(
              alignment: Alignment.bottomCenter,
              child: Container(
                height: MediaQuery.of(context).size.height * 0.60,
                padding: const EdgeInsets.all(20),
                decoration: const BoxDecoration(
                  color: Colors.black,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(40),
                    topRight: Radius.circular(40),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Store logo + Price
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        CircleAvatar(
                          backgroundColor: const Color.fromARGB(
                            62,
                            240,
                            240,
                            240,
                          ),

                          child: Image.asset(
                            widget.profileStore,
                            height: 32,
                            width: 32,
                          ),
                        ),
                        Text(
                          "₱${widget.price.toStringAsFixed(2)}",
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.normal,
                          ),
                        ),
                      ],
                    ),

                    // Title
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          widget.title,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            CircleAvatar(
                              backgroundColor: const Color.fromARGB(
                                33,
                                240,
                                240,
                                240,
                              ),

                              child: Image.asset(
                                'assets/icons/message.png',
                                height: 22,
                                width: 22,
                                color: Colors.white,
                              ),
                            ),
                            SizedBox(width: 8),
                            CircleAvatar(
                              backgroundColor: const Color.fromARGB(
                                33,
                                240,
                                240,
                                240,
                              ),
                              child: Image.asset(
                                'assets/icons/call.png',
                                height: 22,
                                width: 22,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),

                    // Delivery availability info
                    Row(
                      children: [
                        const Icon(
                          Icons.delivery_dining,
                          color: Colors.green,
                          size: 18,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          "Rider available at ${widget.deliveryTime}",
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    // Ratings
                    Row(
                      children: [
                        Row(
                          children: List.generate(5, (index) {
                            double starValue = index + 1;
                            if (widget.rating >= starValue) {
                              return const Icon(
                                Icons.star,
                                color: Colors.amber,
                                size: 18,
                              );
                            } else if (widget.rating >= starValue - 0.5) {
                              return const Icon(
                                Icons.star_half,
                                color: Colors.amber,
                                size: 18,
                              );
                            } else {
                              return const Icon(
                                Icons.star_border,
                                color: Colors.amber,
                                size: 18,
                              );
                            }
                          }),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          "(${widget.ratingCount})",
                          style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    // Size selector
                    const Text(
                      "Size",
                      style: TextStyle(color: Colors.white, fontSize: 14),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: sizes.map((size) {
                        bool selected = _selectedSize == size;
                        return GestureDetector(
                          onTap: () {
                            setState(() {
                              _selectedSize = size;
                            });
                          },
                          child: Container(
                            margin: const EdgeInsets.only(right: 10),
                            padding: const EdgeInsets.symmetric(
                              vertical: 8,
                              horizontal: 14,
                            ),
                            decoration: BoxDecoration(
                              color: selected ? Colors.orange : Colors.white,
                              borderRadius: BorderRadius.circular(24),
                            ),
                            child: Text(
                              '${size.toString()} L',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: selected ? Colors.white : Colors.black,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),

                    const SizedBox(height: 20),

                    // 🆕 Quantity selector
                    const Text(
                      "Quantity",
                      style: TextStyle(color: Colors.white, fontSize: 14),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        vertical: 4,
                        horizontal: 16,
                      ),
                      decoration: BoxDecoration(
                        color: const Color.fromARGB(33, 240, 240, 240),
                        borderRadius: BorderRadius.circular(48),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          IconButton(
                            onPressed: () {
                              if (_quantity > 1) {
                                setState(() => _quantity--);
                              }
                            },
                            icon: const Icon(
                              Icons.remove_circle,
                              color: Colors.orange,
                              size: 24,
                            ),
                          ),
                          Text(
                            _quantity.toString(),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          IconButton(
                            onPressed: () {
                              setState(() => _quantity++);
                            },
                            icon: const Icon(
                              Icons.add_circle,
                              color: Colors.orange,
                              size: 24,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const Spacer(),

                    // 🆕 Total Price + Add to Cart Row
                    Container(
                      padding: const EdgeInsets.only(
                        left: 22,
                        right: 10,
                        bottom: 8,
                        top: 8,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(48),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          // Total Price
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                "Total Price",
                                style: TextStyle(
                                  fontSize: 13,
                                  color: Colors.grey,
                                ),
                              ),
                              Text(
                                "₱${(widget.price * _quantity).toStringAsFixed(2)}",
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.normal,
                                  color: Colors.black,
                                ),
                              ),
                            ],
                          ),

                          // Add to Cart Button
                          ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.blue,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(38),
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 48,
                                vertical: 14,
                              ),
                              side: const BorderSide(
                                width: 1,
                                color: Color.fromARGB(255, 61, 61, 61),
                              ),
                            ),
                            onPressed: () {
                              _showAddressBottomSheet(
                                context,
                                title: widget.title,
                                imagePath: widget.imagePath,
                                price: widget.price,
                                quantity: _quantity,
                              );
                            },
                            icon: Image.asset(
                              'assets/icons/cart.png',
                              height: 22,
                              width: 22,
                              color: Colors.white,
                            ),
                            label: const Text(
                              "Buy",
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _circleButton(IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white,
        ),
        child: Icon(icon, color: Colors.black, size: 20),
      ),
    );
  }
}

void _showAddressBottomSheet(
  BuildContext context, {
  required String title,
  required String imagePath,
  required double price,
  required int quantity,
}) {
  String? selectedAddress = "Current Location"; // default selected
  bool isAddingNew = false;
  String? selectedCategory;
  final TextEditingController newAddressController = TextEditingController();

  // 🔹 Only current location at start
  final List<Map<String, dynamic>> addresses = [
    {
      "type": "Current Location",
      "icon": Icons.my_location,
      "details": "Your live location here",
    },
  ];

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (BuildContext context) {
      return StatefulBuilder(
        builder: (context, setState) {
          return Container(
            margin: const EdgeInsets.only(left: 12, right: 12, bottom: 20),
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  // ignore: deprecated_member_use
                  color: Colors.black.withOpacity(0.15),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // drag handle
                Container(
                  width: 40,
                  height: 5,
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: Colors.grey[400],
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),

                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    "Select Delivery Address",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(height: 12),

                if (!isAddingNew) ...[
                  // 📦 Address Cards
                  ...addresses.map((address) {
                    final isSelected = selectedAddress == address["type"];
                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          selectedAddress = address["type"];
                        });
                      },
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.grey[100],
                          borderRadius: BorderRadius.circular(16),
                          border: isSelected
                              ? Border.all(color: Colors.blue, width: 2)
                              : null,
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              address["icon"],
                              color: Colors.black,
                              size: 28,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    address["type"],
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    address["details"],
                                    style: const TextStyle(
                                      fontSize: 13,
                                      color: Colors.black54,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            TextButton(
                              onPressed: () {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      "Edit ${address["type"]} address",
                                    ),
                                  ),
                                );
                              },
                              child: const Text(
                                "Edit",
                                style: TextStyle(color: Colors.grey),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),

                  // ➕ Add new address
                  TextButton.icon(
                    onPressed: () {
                      setState(() {
                        isAddingNew = true;
                      });
                    },
                    icon: const Icon(Icons.add, color: Colors.black),
                    label: const Text(
                      "Add New Address",
                      style: TextStyle(color: Colors.grey),
                    ),
                  ),
                ] else ...[
                  // 📝 New address form
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Enter New Address",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 12),

                        // Manual Input
                        TextField(
                          controller: newAddressController,
                          decoration: InputDecoration(
                            hintText: "Type your address...",
                            filled: true,
                            fillColor: Colors.white,
                            contentPadding: const EdgeInsets.symmetric(
                              vertical: 12,
                              horizontal: 12,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(color: Colors.grey),
                            ),
                          ),
                        ),

                        const SizedBox(height: 16),

                        // Map Placeholder
                        Container(
                          height: 150,
                          decoration: BoxDecoration(
                            color: Colors.grey[300],
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.grey.shade400),
                          ),
                          child: const Center(
                            child: Text(
                              "🗺️ Map Placeholder",
                              style: TextStyle(
                                color: Colors.black54,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 16),

                        // 🔹 Category Selector
                        const Text(
                          "Category",
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          children: [
                            _categoryChip(
                              "Home",
                              Icons.home,
                              selectedCategory,
                              (val) => setState(() => selectedCategory = val),
                            ),
                            _categoryChip(
                              "Office",
                              Icons.work,
                              selectedCategory,
                              (val) => setState(() => selectedCategory = val),
                            ),
                            _categoryChip(
                              "Friend's House",
                              Icons.people,
                              selectedCategory,
                              (val) => setState(() => selectedCategory = val),
                            ),
                            _categoryChip(
                              "Other",
                              Icons.location_on,
                              selectedCategory,
                              (val) => setState(() => selectedCategory = val),
                            ),
                          ],
                        ),

                        const SizedBox(height: 16),

                        // Save or Cancel
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            TextButton(
                              onPressed: () {
                                setState(() {
                                  isAddingNew = false;
                                  newAddressController.clear();
                                  selectedCategory = null;
                                });
                              },
                              child: const Text(
                                "Close",
                                style: TextStyle(color: Colors.grey),
                              ),
                            ),
                            TextButton(
                              onPressed: () {
                                if (newAddressController.text.isNotEmpty &&
                                    selectedCategory != null) {
                                  setState(() {
                                    addresses.add({
                                      "type": selectedCategory!,
                                      "icon": _getCategoryIcon(
                                        selectedCategory!,
                                      ),
                                      "details": newAddressController.text,
                                    });
                                    selectedAddress = selectedCategory!;
                                    isAddingNew = false;
                                    newAddressController.clear();
                                    selectedCategory = null;
                                  });
                                }
                              },

                              child: const Text(
                                "Save",
                                style: TextStyle(color: Colors.black),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],

                const SizedBox(height: 12),

                // ✅ Buttons Row
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.redAccent,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(24),
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 32,
                            vertical: 12,
                          ),
                        ),
                        onPressed: () => Navigator.pop(context),
                        child: const Text(
                          "Cancel",
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
                    ),
                    SizedBox(width: 8),
                    Expanded(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(24),
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 32,
                            vertical: 12,
                          ),
                        ),
                        onPressed: () {
                          Navigator.pop(context);
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => MyCartPage(
                                title: title,
                                imagePath: imagePath,
                                price: price,
                                quantity: quantity,
                                selectedAddress:
                                    selectedAddress ?? "Current Location",
                              ),
                            ),
                          );
                        },
                        child: const Text(
                          "Continue",
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      );
    },
  );
}

Widget _categoryChip(
  String label,
  IconData icon,
  String? selected,
  Function(String) onSelect,
) {
  final isSelected = selected == label;
  return ChoiceChip(
    label: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 18, color: isSelected ? Colors.white : Colors.black54),
        const SizedBox(width: 4),
        Text(label),
      ],
    ),
    selected: isSelected,
    selectedColor: Colors.blue,
    onSelected: (_) => onSelect(label),
    labelStyle: TextStyle(color: isSelected ? Colors.white : Colors.black87),
    backgroundColor: Colors.grey[200],
  );
}

IconData _getCategoryIcon(String category) {
  switch (category) {
    case "Home":
      return Icons.home;
    case "Office":
      return Icons.work;
    case "Friend's House":
      return Icons.people;
    default:
      return Icons.location_on;
  }
}
