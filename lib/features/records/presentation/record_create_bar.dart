import 'package:material_ui/material_ui.dart';

class RecordCreateBar extends StatefulWidget {
  const RecordCreateBar({super.key, required this.action});

  final Widget action;

  @override
  State<RecordCreateBar> createState() => _RecordCreateBarState();
}

class _RecordCreateBarState extends State<RecordCreateBar>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeMetrics() => setState(() {});

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (View.of(context).viewInsets.bottom > 0) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      child: SizedBox(width: double.infinity, height: 52, child: widget.action),
    );
  }
}
