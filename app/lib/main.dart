import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
// تأكد من استيراد ملف صفحة تسجيل الدخول (سننشئه في الخطوة القادمة)
import 'login_page.dart'; 

void main() async {
  // 1. التأكد من ربط واجهات فلاتر قبل تشغيل أي كود خارجي
  WidgetsFlutterBinding.ensureInitialized();
  
  // 2. تهيئة الفايربيس (هنا يتم الاتصال بملف google-services.json)
  await Firebase.initializeApp();
  
  runApp(const MathaqiApp());
}

class MathaqiApp extends StatelessWidget {
  const MathaqiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'مذاقي - Mathaqi',
      // تحديد اللغة الافتراضية للعربية لضبط اتجاه النصوص (RTL)
      locale: const Locale('ar', 'SA'),
      theme: ThemeData(
        primarySwatch: Colors.orange,
        fontFamily: 'Cairo', // يفضل استخدام خط عربي مثل Cairo لجعل التصميم احترافي
        useMaterial3: true,
      ),
      // الصفحة التي سيبدأ منها التطبيق (صفحة تسجيل الدخول)
      home: const LoginPage(), 
    );
  }
}