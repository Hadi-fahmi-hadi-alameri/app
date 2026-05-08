import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'tracking_page.dart';

class CustomerInfoPage extends StatefulWidget {
  final List<Map<String, dynamic>> cartItems;
  final double total;

  const CustomerInfoPage({super.key, required this.cartItems, required this.total});

  @override
  State<CustomerInfoPage> createState() => _CustomerInfoPageState();
}

class _CustomerInfoPageState extends State<CustomerInfoPage> {
  final _formKey = GlobalKey<FormState>();
  final nameController = TextEditingController();
  final phoneController = TextEditingController();
  final addressController = TextEditingController();
  
  final Color brandColor = const Color(0xFFE85D22);

  void _sendOrder() async {
    if (_formKey.currentState!.validate()) {
      // إظهار مؤشر تحميل
      showDialog(context: context, builder: (c) => const Center(child: CircularProgressIndicator()));

      try {
        DocumentReference docRef = await FirebaseFirestore.instance.collection('orders').add({
          'customerName': nameController.text,
          'phone': phoneController.text,
          'address': addressController.text,
          'items': widget.cartItems,
          'totalPrice': widget.total,
          'status': 'قيد الانتظار',
          'createdAt': Timestamp.now(),
        });

        if (mounted) {
          Navigator.pop(context); // إغلاق مؤشر التحميل
          Navigator.pushReplacement(
            context, 
            MaterialPageRoute(builder: (c) => TrackingPage(orderId: docRef.id))
          );
        }
      } catch (e) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("عذراً، حدث خطأ أثناء إرسال الطلب")));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text("بيانات التوصيل", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: brandColor,
        centerTitle: true,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // رأس الصفحة مع ملخص بسيط
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: brandColor,
                borderRadius: const BorderRadius.vertical(bottom: Radius.circular(30)),
              ),
              child: Column(
                children: [
                  const Icon(Icons.location_on_outlined, size: 50, color: Colors.white),
                  const SizedBox(height: 10),
                  const Text("أين تريد استلام طلبك؟", style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                  Text("إجمالي الطلب: ${widget.total} ريال", style: const TextStyle(color: Colors.white70)),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    _buildInputField(
                      controller: nameController,
                      label: "الاسم بالكامل",
                      icon: Icons.person_outline,
                      hint: "         "
                    ),
                    const SizedBox(height: 15),
                    _buildInputField(
                      controller: phoneController,
                      label: "رقم الجوال",
                      icon: Icons.phone_android_outlined,
                      hint: "",
                      keyboardType: TextInputType.phone,
                    ),
                    const SizedBox(height: 15),
                    _buildInputField(
                      controller: addressController,
                      label: "عنوان التوصيل",
                      icon: Icons.map_outlined,
                      hint: "اسم الحي، ورقم المنزل",
                      maxLines: 3,
                    ),
                    const SizedBox(height: 40),
                    
                    // زر الإرسال الاحترافي
                    SizedBox(
                      width: double.infinity,
                      height: 55,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: brandColor,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                          elevation: 5,
                        ),
                        onPressed: _sendOrder,
                        child: const Text("إتمام الطلب الآن 🥘", 
                          style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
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

  Widget _buildInputField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    required String hint,
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
      ),
      child: TextFormField(
        controller: controller,
        maxLines: maxLines,
        keyboardType: keyboardType,
        validator: (value) => value!.isEmpty ? "هذا الحقل مطلوب" : null,
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          prefixIcon: Icon(icon, color: brandColor),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
          filled: true,
          fillColor: Colors.white,
        ),
      ),
    );
  }
}