import 'package:aqua_fill/account_page.dart';
import 'package:aqua_fill/order_details_page.dart';
import 'package:flutter/material.dart';

class WaterStoreAppScreen extends StatefulWidget {
  const WaterStoreAppScreen({super.key});

  @override
  State<WaterStoreAppScreen> createState() => _WaterStoreAppScreenState();
}

class _WaterStoreAppScreenState extends State<WaterStoreAppScreen> {
  final PageController _pageController = PageController(viewportFraction: 0.75);
  int _selectedIndex = 0; // ✅ track selected tab

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1E1E1E),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E1E1E),
        elevation: 0,
        leading: Padding(
          padding: const EdgeInsets.only(left: 2),
          child: Image.asset(
            "assets/icons/app_logo.png",
            height: 28,
            width: 28,
          ),
        ),
        actions: [
          IconButton(
            icon: Image.asset(
              "assets/icons/menu.png",
              color: Colors.white,
              height: 28,
              width: 28,
            ),
            onPressed: () {},
          ),
          IconButton(
            icon: Image.asset(
              "assets/icons/shopping-bag.png",
              color: Colors.white,
              height: 28,
              width: 28,
            ),
            onPressed: () {},
          ),
        ],
      ),

      // ✅ Change body based on selected index
      body: _selectedIndex == 0 ? _homeBody() : const AccountPage(),

      bottomNavigationBar: Container(
        height: 60,
        decoration: const BoxDecoration(
          color: Colors.blue,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(40),
            topRight: Radius.circular(40),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            IconButton(
              icon: Image.asset(
                "assets/icons/home.png",
                color: _selectedIndex == 0 ? Colors.white : Colors.black,
                height: 30,
                width: 30,
              ),
              onPressed: () {
                setState(() => _selectedIndex = 0);
              },
            ),
            IconButton(
              icon: Image.asset(
                "assets/icons/profile.png",
                color: _selectedIndex == 1 ? Colors.white : Colors.black,
                height: 30,
                width: 30,
              ),
              onPressed: () {
                setState(() => _selectedIndex = 1);
              },
            ),
          ],
        ),
      ),
    );
  }

  /// ✅ Home Body
  Widget _homeBody() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Category Tabs
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 25),
          child: _CategoryTabs(),
        ),

        // Water Stations Card with scaling
        Expanded(
          child: PageView.builder(
            controller: _pageController,
            itemCount: 2,
            physics: const BouncingScrollPhysics(),
            itemBuilder: (context, index) {
              return AnimatedBuilder(
                animation: _pageController,
                builder: (context, child) {
                  double scale = 1.0;
                  if (_pageController.position.haveDimensions) {
                    scale = (_pageController.page! - index).abs();
                    scale = (1 - (scale * 0.2)).clamp(0.8, 1.0);
                  }
                  return Transform.scale(scale: scale, child: child);
                },
                child: _buildWaterStationCard(
                  profileStore: "assets/icons/app_logo.png",
                  imagePath: "assets/images/water_jug_gallon.png",
                  title: index == 0 ? "Aqua Clean" : "Water Fresh",
                  subtitle: index == 0
                      ? "Pure & Safe Drinking Water"
                      : "Fresh & Healthy Supply",
                  rating: index == 0 ? 4.5 : 3.8,
                  ratingCount: index == 0 ? 328 : 145,
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildWaterStationCard({
    required String profileStore,
    required String imagePath,
    required String title,
    required String subtitle,
    required double rating,
    required int ratingCount,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 30, horizontal: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                backgroundColor: const Color.fromARGB(255, 240, 240, 240),
                child: Image.asset(profileStore, height: 32, width: 42),
              ),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Ratings
          Row(
            children: [
              Row(
                children: List.generate(5, (index) {
                  double starValue = index + 1;
                  if (rating >= starValue) {
                    return const Icon(
                      Icons.star,
                      color: Colors.amber,
                      size: 18,
                    );
                  } else if (rating >= starValue - 0.5) {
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
              const SizedBox(width: 8),
              Text(
                "$rating ($ratingCount)",
                style: const TextStyle(fontSize: 13, color: Colors.grey),
              ),
            ],
          ),

          const SizedBox(height: 4),
          Text(
            subtitle,
            style: const TextStyle(color: Colors.grey, fontSize: 14),
          ),
          const SizedBox(height: 10),

          Expanded(child: Image.asset(imagePath)),

          // Order Now Button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                ),
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => OrderDetailsPage(
                      profileStore: profileStore,
                      title: title,
                      imagePath: imagePath,
                      price: 25.99,
                      rating: rating,
                      ratingCount: ratingCount,
                      deliveryTime: "2:00 PM",
                    ),
                  ),
                );
              },
              child: const Text(
                "Order Now",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Categories
class _CategoryTabs extends StatefulWidget {
  const _CategoryTabs();

  @override
  State<_CategoryTabs> createState() => _CategoryTabsState();
}

class _CategoryTabsState extends State<_CategoryTabs> {
  final ScrollController _scrollController = ScrollController();
  final List<String> categories = [
    "Recommended",
    "Near by you",
    "By Address",
    "New Stations",
  ];

  double _scrollPosition = 0.0;
  double _maxScrollExtent = 0.0;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(() {
      setState(() {
        _scrollPosition = _scrollController.position.pixels;
        _maxScrollExtent = _scrollController.position.maxScrollExtent;
      });
    });
  }

  void _scrollLeft() {
    _scrollController.animateTo(
      (_scrollPosition - 100).clamp(0.0, _maxScrollExtent),
      duration: const Duration(milliseconds: 300),
      curve: Curves.ease,
    );
  }

  void _scrollRight() {
    _scrollController.animateTo(
      (_scrollPosition + 100).clamp(0.0, _maxScrollExtent),
      duration: const Duration(milliseconds: 300),
      curve: Curves.ease,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        if (_scrollPosition > 0)
          IconButton(
            icon: const Icon(
              Icons.arrow_back_ios_new_rounded,
              color: Colors.white,
            ),
            onPressed: _scrollLeft,
          ),
        Expanded(
          child: SingleChildScrollView(
            controller: _scrollController,
            scrollDirection: Axis.horizontal,
            child: Row(
              children: categories.map((cat) {
                bool isActive = cat == "Recommended";
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Text(
                    cat,
                    style: TextStyle(
                      color: isActive ? Colors.orange : Colors.white,
                      fontSize: 16,
                      fontWeight: isActive
                          ? FontWeight.bold
                          : FontWeight.normal,
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ),
        if (_scrollPosition < _maxScrollExtent)
          IconButton(
            icon: const Icon(
              Icons.arrow_forward_ios_rounded,
              color: Colors.white,
            ),
            onPressed: _scrollRight,
          ),
      ],
    );
  }
}
