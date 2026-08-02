import 'package:flutter/material.dart';
import '../screens/splash/splash_screen.dart';


class AlmNestApp extends StatelessWidget {

  const AlmNestApp({super.key});


  @override
  Widget build(BuildContext context) {

    return MaterialApp(

      debugShowCheckedModeBanner: false,

      title: "AlmNest",

      theme: ThemeData(

        useMaterial3: true,

      ),


      home: const SplashScreen(),

    );

  }
}