import 'package:material_ui/material_ui.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(24),
        children: const [
          Card(
            child: ListTile(
              leading: Icon(Icons.info_outline),
              title: Text('MeloPego'),
              subtitle: Text('Tus datos se guardan en este dispositivo.'),
            ),
          ),
        ],
      ),
    );
  }
}
