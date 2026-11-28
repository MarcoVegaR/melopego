import 'package:material_ui/material_ui.dart';

import '../domain/venezuelan_bank.dart';

Future<VenezuelanBank?> showBankPicker(BuildContext context, String? bankCode) {
  return showModalBottomSheet<VenezuelanBank>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (_) => _BankPicker(bankCode: bankCode),
  );
}

class _BankPicker extends StatefulWidget {
  const _BankPicker({required this.bankCode});

  final String? bankCode;

  @override
  State<_BankPicker> createState() => _BankPickerState();
}

class _BankPickerState extends State<_BankPicker> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final banks = VenezuelanBank.search(_query);

    return FractionallySizedBox(
      heightFactor: .9,
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: SafeArea(
          top: false,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Selecciona un banco',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    ),
                    IconButton(
                      tooltip: 'Cerrar selector de bancos',
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: TextField(
                  decoration: const InputDecoration(
                    labelText: 'Buscar banco',
                    hintText: 'Nombre, código o alias',
                    prefixIcon: Icon(Icons.search),
                  ),
                  onChanged: (value) => setState(() => _query = value),
                ),
              ),
              Expanded(
                child: banks.isEmpty
                    ? const Center(child: Text('No encontramos bancos.'))
                    : ListView.builder(
                        keyboardDismissBehavior:
                            ScrollViewKeyboardDismissBehavior.onDrag,
                        itemCount: banks.length,
                        itemBuilder: (context, index) {
                          final bank = banks[index];
                          final selected = bank.code == widget.bankCode;
                          return ListTile(
                            leading: const Icon(Icons.account_balance_outlined),
                            title: Text(bank.displayName),
                            subtitle: Text(bank.code),
                            selected: selected,
                            trailing: selected ? const Icon(Icons.check) : null,
                            onTap: () => Navigator.pop(context, bank),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
