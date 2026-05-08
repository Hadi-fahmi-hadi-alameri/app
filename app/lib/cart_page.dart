import 'package:flutter/material.dart';
import 'customer_info_page.dart';

class CartPage extends StatefulWidget {
  final List<Map<String, dynamic>> cartItems;
  const CartPage({super.key, required this.cartItems});

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  final Color brandColor = const Color(0xFFE85D22);

  // دالة الحذف وتحديث الحالة
  void _removeItem(int index) {
    setState(() {
      widget.cartItems.removeAt(index);
    });
    // إظهار رسالة تأكيد صغيرة
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("تم حذف المنتج من السلة"),
        duration: Duration(seconds: 1),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // إعادة حساب المبالغ عند كل تحديث للحالة
    double subtotal = widget.cartItems.fold(0, (sum, item) => sum + (double.tryParse(item['price'].toString()) ?? 0));
    double deliveryFee = subtotal > 0 ? 10.0 : 0.0;
    double tax = subtotal * 0.15;
    double total = subtotal + deliveryFee + tax;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text("سلة المشتريات 🛒", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: brandColor,
        centerTitle: true,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: widget.cartItems.isEmpty
          ? _buildEmptyState()
          : Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.all(15),
                    itemCount: widget.cartItems.length,
                    itemBuilder: (context, i) => _buildCartItem(widget.cartItems[i], i),
                  ),
                ),
                _buildOrderSummary(context, subtotal, deliveryFee, tax, total),
              ],
            ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.shopping_basket_outlined, size: 100, color: Colors.grey[300]),
          const SizedBox(height: 20),
          const Text("سلتك فارغة حالياً", style: TextStyle(fontSize: 18, color: Colors.grey)),
          const SizedBox(height: 10),
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(backgroundColor: brandColor),
            child: const Text("العودة للقائمة", style: TextStyle(color: Colors.white)),
          )
        ],
      ),
    );
  }

  // تم إضافة الـ index هنا لمعرفة أي عنصر سنحذف
  Widget _buildCartItem(Map<String, dynamic> item, int index) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.network(
              item['image_url'],
              width: 70,
              height: 70,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => const Icon(Icons.fastfood, size: 40),
            ),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item['name'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 5),
                Text("${item['price']} ريال", style: TextStyle(color: brandColor, fontWeight: FontWeight.w600)),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
            onPressed: () => _removeItem(index), // استدعاء دالة الحذف
          )
        ],
      ),
    );
  }

  Widget _buildOrderSummary(BuildContext context, double subtotal, double delivery, double tax, double total) {
    return Container(
      padding: const EdgeInsets.all(25),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
        boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 15)],
      ),
      child: Column(
        children: [
          _summaryRow("المجموع:", "${subtotal.toStringAsFixed(2)} ريال"),
          _summaryRow("رسوم التوصيل:", "${delivery.toStringAsFixed(2)} ريال"),
          _summaryRow("الضريبة (15%):", "${tax.toStringAsFixed(2)} ريال"),
          const Divider(height: 25),
          _summaryRow("الإجمالي النهائي:", "${total.toStringAsFixed(2)} ريال", isTotal: true),
          const SizedBox(height: 20),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: brandColor,
              minimumSize: const Size(double.infinity, 55),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
              elevation: 5,
            ),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (c) => CustomerInfoPage(cartItems: widget.cartItems, total: total)),
            ),
            child: const Text(
              "تأكيد الطلب الآن 🚀",
              style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  Widget _summaryRow(String label, String value, {bool isTotal = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(fontSize: isTotal ? 18 : 14, fontWeight: isTotal ? FontWeight.bold : FontWeight.normal)),
          Text(value, style: TextStyle(fontSize: isTotal ? 18 : 14, fontWeight: isTotal ? FontWeight.bold : FontWeight.normal, color: isTotal ? brandColor : Colors.black)),
        ],
      ),
    );
  }
}