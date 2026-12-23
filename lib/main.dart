//seth
import 'package:material_ui/material_ui.dart';

import 'ui/home.dart';

void main() {
  runApp(const ZinknoteApp());
}

class ZinknoteApp extends StatelessWidget {
  const ZinknoteApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(title: 'Zinknote', home: const Home());
  }
}
