import 'package:material_ui/material_ui.dart';

void main() => runApp(const UFetchApp());

class UFetchApp extends StatelessWidget {
  const UFetchApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'U-Fetch',
      theme: ThemeData(colorScheme: .fromSeed(seedColor: Colors.deepPurple)),
      home: Scaffold(appBar: AppBar(title: const Text('U-Fetch'))),
    );
  }
}
