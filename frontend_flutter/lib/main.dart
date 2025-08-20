import 'package:flutter/material.dart';
import 'siswa_page.dart';

void main(){
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context){
  return MaterialApp(
    title: 'Akademik',
    theme: ThemeData(
      primarySwatch: Colors.cyan,
    ),
    home: HomePage(),
  );
  }
}

class HomePage extends StatelessWidget {
  final String baseUrl = 'http://10.151.176.113:5000';
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Akademik'),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ElevatedButton(
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => SiswaPage(baseUrl: baseUrl))),
              child: Text('Siswa'),
            ),
          ],
        ),

      ),

    );
  }
}