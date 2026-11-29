import 'package:flutter/material.dart';
import 'package:murphy_duhe_wedding/nav_url_builder.dart';
import 'package:url_launcher/url_launcher.dart';

void main() {
  runApp(const MyApp());
}

final String navURL = buildGoogleMapsUrl("5010 US-431, Brownsboro, AL 35741");

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(title: 'Flutter Demo', home: const MyHomePage());
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});
  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  Future<bool> navigateToAddress() async {
    final uri = Uri.https('www.google.com', '/maps/dir/', {
      'api': '1',
      'destination': navURL,
      'travelmode': 'driving',
      'dir_action': 'navigate',
    });

    return await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("COMING SOON!")),
      body: TextButton(
        child: Text("Navigate"),
        onPressed: () => navigateToAddress(),
      ),
    );
  }
}
