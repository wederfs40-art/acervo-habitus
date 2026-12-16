import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class DespachantePage extends StatefulWidget {
  const DespachantePage({super.key});

  @override
  State<DespachantePage> createState() => _DespachantePageState();
}

class _DespachantePageState extends State<DespachantePage> {
  final List<Map<String, String>> _solicitacoes = [];

  Future<void> _novaSolicitacao() async {
    String servico = 'Emissão de CRAF';
    final protoCtrl = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setD) => AlertDialog(
          title: const Text('Nova Solicitação ao Despachante'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                initialValue: servico,
                decoration: const InputDecoration(
                  labelText: 'Serviço',
                  border: OutlineInputBorder(),
                ),
                items: const [
                  DropdownMenuItem(
                      value: 'Emissão de CRAF', child: Text('Emissão de CRAF')),
                  DropdownMenuItem(
                      value: 'Renovação de CR', child: Text('Renovação de CR')),
                  DropdownMenuItem(
                      value: 'Guia de Tráfego', child: Text('Guia de Tráfego')),
                  DropdownMenuItem(
                      value: 'Transferência de Arma',
                      child: Text('Transferência de Arma')),
                ],
                onChanged: (v) => setD(() => servico = v ?? 'Emissão de CRAF'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: protoCtrl,
                decoration: const InputDecoration(
                  labelText: 'Protocolo / Observação',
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
              child: const Text('Registrar'),
            ),
          ],
        ),
      ),
    );

    if (ok == true) {
      setState(() {
        _solicitacoes.insert(0, {
          'servico': servico,
          'proto': protoCtrl.text.trim().isEmpty
              ? 'Aguardando protocolo'
              : protoCtrl.text.trim(),
          'status': 'Em andamento',
        });
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Solicitações de Despachante',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _novaSolicitacao,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Nova Solicitação'),
      ),
      body: _solicitacoes.isEmpty
          ? const Center(
              child: Text('Nenhuma solicitação registrada.'),
            )
          : ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 88),
              itemCount: _solicitacoes.length,
              itemBuilder: (context, i) {
                final s = _solicitacoes[i];
                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    leading: const CircleAvatar(
                      backgroundColor: Color(0x22D4AF37),
                      child: Icon(
                        Icons.assignment_ind_rounded,
                        color: AppTheme.amberGold,
                      ),
                    ),
                    title: Text(
                      s['servico']!,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: Text('${s['proto']} • ${s['status']}'),
                  ),
                );
              },
            ),
    );
  }
}
