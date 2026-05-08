import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'cart_page.dart';
import 'login_page.dart';

class ProductsPage extends StatefulWidget {
  const ProductsPage({super.key});

  @override
  State<ProductsPage> createState() => _ProductsPageState();
}

class _ProductsPageState extends State<ProductsPage> {
  final Color brandColor = const Color(0xFFF06533); // تم توحيد اللون مع شعارك البرتقالي
  final Color bgColor = const Color(0xFFF8F9FA);
  List<Map<String, dynamic>> cartItems = [];
  String selectedCategory = "الكل";

  void _logout() async {
    try {
      await FirebaseAuth.instance.signOut();
      if (!mounted) return;
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const LoginPage()),
        (route) => false,
      );
    } catch (e) {
      debugPrint("خطأ في تسجيل الخروج: $e");
    }
  }

  void _addToCart(Map<String, dynamic> item) {
    setState(() => cartItems.add(item));
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("تمت إضافة ${item['name']} للسلة ✅"),
        backgroundColor: brandColor,
        duration: const Duration(milliseconds: 600),
      ),
    );
  }

  void _removeFromCart(String name) {
    setState(() {
      int index = cartItems.indexWhere((item) => item['name'] == name);
      if (index != -1) {
        cartItems.removeAt(index);
      }
    });
  }

  int _getItemCount(String name) {
    return cartItems.where((item) => item['name'] == name).length;
  }

  double _getTotalPrice() {
    double total = 0;
    for (var item in cartItems) {
      var price = item['price'];
      if (price is num) {
        total += price.toDouble();
      } else {
        total += double.tryParse(price.toString()) ?? 0;
      }
    }
    return total;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: brandColor,
        iconTheme: const IconThemeData(color: Colors.white),
        // تعديل: عكس اتجاه سهم الخروج ليناسب اللغة العربية
        leading: IconButton(
          icon: Transform.flip(
            flipX: true, 
            child: const Icon(Icons.logout_rounded),
          ),
          onPressed: _logout,
        ),
        title: const Text("مذاقي ✨", 
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 22)),
        centerTitle: true,
      ),
      body: Stack(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(20, 15, 20, 10),
                child: Text("اكتشف أشهى الأطباق 🥘", 
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87)),
              ),
              
              // تعديل: إضافة صنف "حلى" ضمن القائمة
              SizedBox(
                height: 50,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 15),
                  children: ["الكل", "وجبات رئيسية", "مقبلات", "سلطات", "حلى", "مشروبات"].map((category) {
                    bool isSelected = selectedCategory == category;
                    return GestureDetector(
                      onTap: () => setState(() => selectedCategory = category),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        margin: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        decoration: BoxDecoration(
                          color: isSelected ? brandColor : Colors.white,
                          borderRadius: BorderRadius.circular(15),
                          boxShadow: isSelected ? [BoxShadow(color: brandColor.withOpacity(0.3), blurRadius: 4)] : [],
                          border: Border.all(color: isSelected ? brandColor : Colors.grey.withOpacity(0.2)),
                        ),
                        alignment: Alignment.center,
                        child: Text(category, 
                          style: TextStyle(color: isSelected ? Colors.white : Colors.grey[700], fontWeight: FontWeight.bold)),
                      ),
                    );
                  }).toList(),
                ),
              ),

              const SizedBox(height: 10),

              Expanded(
                child: StreamBuilder<QuerySnapshot>(
                  stream: FirebaseFirestore.instance.collection('products').snapshots(),
                  builder: (context, snapshot) {
                    if (snapshot.hasError) return const Center(child: Text("حدث خطأ"));
                    if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());

                    var docs = snapshot.data!.docs.where((doc) {
                      var data = doc.data() as Map<String, dynamic>;
                      return selectedCategory == "الكل" || data['category'] == selectedCategory;
                    }).toList();

                    return GridView.builder(
                      padding: EdgeInsets.only(left: 15, right: 15, top: 10, bottom: cartItems.isNotEmpty ? 100 : 20),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        childAspectRatio: 0.75,
                        crossAxisSpacing: 15,
                        mainAxisSpacing: 15,
                      ),
                      itemCount: docs.length,
                      itemBuilder: (context, index) {
                        var data = docs[index].data() as Map<String, dynamic>;
                        String name = data['name'] ?? '';
                        String price = data['price']?.toString() ?? '0';
                        String imageUrl = data['image_url'] ?? '';
                        int count = _getItemCount(name);

                        return Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Stack(
                                  children: [
                                    ClipRRect(
                                      borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                                      child: Image.network(imageUrl, width: double.infinity, height: double.infinity, fit: BoxFit.cover),
                                    ),
                                    if (count > 0)
                                      Positioned(
                                        top: 10, right: 10,
                                        child: CircleAvatar(
                                          radius: 12, backgroundColor: brandColor,
                                          child: Text("$count", style: const TextStyle(color: Colors.white, fontSize: 12)),
                                        ),
                                      )
                                  ],
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.all(10),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14), maxLines: 1, overflow: TextOverflow.ellipsis),
                                    const SizedBox(height: 4),
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text("$price ريال", style: TextStyle(color: brandColor, fontWeight: FontWeight.w900)),
                                        Row(
                                          children: [
                                            if (count > 0)
                                              GestureDetector(
                                                onTap: () => _removeFromCart(name),
                                                child: Icon(Icons.remove_circle, color: brandColor, size: 28),
                                              ),
                                            if (count > 0) const SizedBox(width: 4),
                                            GestureDetector(
                                              onTap: () => _addToCart({'name': name, 'price': price, 'image_url': imageUrl}),
                                              child: Icon(Icons.add_circle, color: brandColor, size: 28),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),

          if (cartItems.isNotEmpty)
            Positioned(
              bottom: 20, left: 20, right: 20,
              child: InkWell(
                onTap: () => Navigator.push(
                  context, 
                  MaterialPageRoute(builder: (c) => CartPage(cartItems: cartItems))
                ),
                child: Container(
                  height: 60,
                  decoration: BoxDecoration(
                    color: brandColor,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.3), blurRadius: 15, offset: const Offset(0, 5))],
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "إتمام الطلب (${cartItems.length} أصناف)",
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                      ),
                      Text(
                        "${_getTotalPrice().toStringAsFixed(2)} ريال",
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}