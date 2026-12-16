import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class FinanceiroPage extends StatefulWidget {
  const FinanceiroPage({super.key});

  @override
  State<FinanceiroPage> createState() => _FinanceiroPageState();
}

class _FinanceiroPageState extends State<FinanceiroPage> {
  final List<Map<String, dynamic>> _itens = [];

  Future<void> _addComanda() async {
    final descCtrl = TextEditingController();
    final valCtrl = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Nova Comanda / Mensalidade'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: descCtrl,
              decoration: const InputDecoration(
                labelText: 'Descrição (ex: Comanda Estande / Anuidade)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: valCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Valor (R\$)',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Adicionar'),
          ),
        ],
      ),
    );

    if (ok == true && descCtrl.text.trim().isNotEmpty) {
      setState(() {
        _itens.insert(0, {
          'desc': descCtrl.text.trim(),
          'valor': double.tryParse(valCtrl.text.replaceAll(',', '.')) ?? 0.0,
          'pago': false,
        });
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Financeiro & Comanda',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addComanda,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Nova Comanda'),
      ),
      body: _itens.isEmpty
          ? const Center(
              child: Text('Nenhuma comanda ou mensalidade lançada.'),
            )
          : ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 88),
              itemCount: _itens.length,
              itemBuilder: (context, i) {
                final item = _itens[i];
                final pago = item['pago'] as bool;
                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    leading: Icon(
                      pago ? Icons.check_circle_rounded : Icons.receipt_rounded,
                      color: pago ? AppTheme.statusValid : AppTheme.amberGold,
                    ),
                    title: Text(
                      item['desc'] as String,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: Text(
                      'R\$ ${(item['valor'] as double).toStringAsFixed(2)} • ${pago ? 'Pago' : 'Em aberto'}',
                    ),
                    trailing: TextButton(
                      onPressed: () => setState(() => item['pago'] = !pago),
                      child: Text(pago ? 'Reabrir' : 'Pagar'),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
