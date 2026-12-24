//seth
import 'package:material_ui/material_ui.dart';
import 'package:zinknote/ui/home.dart';

void main() {
  runApp(const ZinknoteApp());
}

class ZinknoteApp extends StatelessWidget {
  const ZinknoteApp({super.key});
  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      title: 'Zinknote',
      debugShowCheckedModeBanner: false,
      home: Home(),
    );
  }
}
