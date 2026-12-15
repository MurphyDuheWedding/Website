import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

String buildGoogleMapsUrl(String address) {
  final encodedAddress = Uri.encodeComponent(address.trim());

  return 'https://www.google.com/maps/dir/'
      '?api=1'
      '&destination=$encodedAddress'
      '&travelmode=driving'
      '&dir_action=navigate';
}

Future<bool> navigateToAddress(String address) async {
  return launchUrl(
    Uri.parse(buildGoogleMapsUrl(address)),
    mode: LaunchMode.externalApplication,
    webOnlyWindowName: '_blank',
  );
}

void main() {
  runApp(const MyApp());
}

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
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("COMING SOON!")),
      body: Column(),
      // TextButton(
      //   child: Text("Navigate"),
      //   onPressed: () =>
      //       navigateToAddress('5010 US-431, Brownsboro, AL 35741, USA'),
      // ),
    );
  }
}
