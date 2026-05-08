import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class TrackingPage extends StatelessWidget {
  final String orderId;
  const TrackingPage({super.key, required this.orderId});

  final Color brandColor = const Color(0xFFF06533);

  // دالة تحويل النص إلى رتبة عددية لسهولة المقارنة
  int _getStatusLevel(String status) {
    String s = status.trim();
    if (s == 'تم التسليم') return 5;
    if (s == 'جاري التوصيل') return 4;
    if (s == 'جاري التحضير') return 3;
    if (s == 'تم قبول الطلب') return 2;
    if (s == 'قيد الانتظار') return 1;
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text("تتبع الطلب 🚚", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: brandColor, centerTitle: true, elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance.collection('orders').doc(orderId).snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData || snapshot.data!.data() == null) return const Center(child: CircularProgressIndicator());
          
          var orderData = snapshot.data!.data() as Map<String, dynamic>;
          String status = (orderData['status'] ?? 'قيد الانتظار').toString();
          
          // الحصول على مستوى الحالة الحالي
          int currentLevel = _getStatusLevel(status);

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Container(
              padding: const EdgeInsets.all(25),
              decoration: BoxDecoration(
                color: Colors.white, borderRadius: BorderRadius.circular(25),
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 20)],
              ),
              child: Column(
                children: [
                  // 1. تم إرسال الطلب (دائماً مكتملة)
                  _buildStep(Icons.send, "تم إرسال الطلب", "استلمنا طلبك بنجاح", true),
                  _buildLine(currentLevel >= 2), // الخط يلون إذا تم قبول الطلب
                  
                  // 2. قبول الطلب
                  _buildStep(Icons.check_circle, "قبول الطلب", "وافق صاحب المطعم", currentLevel >= 2),
                  _buildLine(currentLevel >= 3), // الخط يلون إذا بدأ التحضير
                  
                  // 3. جاري التحضير
                  _buildStep(Icons.soup_kitchen, "جاري التحضير", "الشيف بدأ العمل", currentLevel >= 3),
                  _buildLine(currentLevel >= 4), // الخط يلون إذا بدأ التوصيل
                  
                  // 4. جاري التوصيل
                  _buildStep(Icons.delivery_dining, "جاري التوصيل", "المندوب في الطريق", currentLevel >= 4),
                  _buildLine(currentLevel >= 5), // الخط يلون إذا تم التسليم

                  // 5. تم التسليم
                  _buildStep(Icons.verified, "تم التسليم", "بالهناء والشفاء", currentLevel >= 5),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildStep(IconData icon, String title, String sub, bool isDone) {
    return Row(children: [
      AnimatedContainer(
        duration: const Duration(milliseconds: 500), 
        width: 45, height: 45,
        decoration: BoxDecoration(
          color: isDone ? Colors.green : Colors.grey[200], 
          shape: BoxShape.circle
        ),
        // هنا السر: يظهر علامة الصح فقط إذا كانت الخطوة مكتملة
        child: Icon(isDone ? Icons.check : icon, 
          color: isDone ? Colors.white : Colors.grey, 
          size: 22),
      ),
      const SizedBox(width: 15),
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: TextStyle(fontWeight: FontWeight.bold, color: isDone ? Colors.green[700] : Colors.grey)),
        Text(sub, style: TextStyle(fontSize: 12, color: isDone ? Colors.grey[600] : Colors.grey[400])),
      ])
    ]);
  }

  Widget _buildLine(bool isDone) {
    return Container(
      alignment: Alignment.centerRight, 
      margin: const EdgeInsets.only(right: 22), 
      width: 3, 
      height: 35, 
      color: isDone ? Colors.green : Colors.grey[200]
    );
  }
}