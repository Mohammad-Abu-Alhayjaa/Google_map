import 'package:flutter/material.dart';
import 'package:google_map/new_Map.dart';
import 'package:google_map/scoter_map.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        home: MapPage(),
        //home: GoogleMapWidget(),
        //home: MapPage(),
      ),
    );
  }
}
