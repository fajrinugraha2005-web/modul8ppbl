import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubit/sensor_cubit.dart';
import '../models/sensor.dart';
import '../widgets/sensor_card.dart';
import 'riwayat.dart';

class Dashboard extends StatelessWidget {
  const Dashboard({super.key});

  Future<void> _inputManual(BuildContext context) async {
    var jenis = daftarJenis.keys.first;
    final lokasi = TextEditingController(text: 'Pos 1');
    final nilai = TextEditingController();
    final cubit = context.read<SensorCubit>();
    await showDialog(
      context: context,
      builder: (c) => StatefulBuilder(
        builder: (c, set) => AlertDialog(
          title: const Text('Input Pembacaan'),
          content: Column(mainAxisSize: MainAxisSize.min, children: [
            DropdownButton<String>(
              isExpanded: true,
              value: jenis,
              items: [
                for (final e in daftarJenis.entries)
                  DropdownMenuItem(value: e.key, child: Text(e.value.label)),
              ],
              onChanged: (v) => set(() => jenis = v!),
            ),
            TextField(controller: lokasi,
                decoration: const InputDecoration(labelText: 'Lokasi pos')),
            TextField(controller: nilai,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(labelText: 'Nilai')),
          ]),
          actions: [
            TextButton(onPressed: () => Navigator.pop(c), child: const Text('Batal')),
            FilledButton(
              onPressed: () {
                final v = double.tryParse(nilai.text.replaceAll(',', '.'));
                if (v == null || !v.isFinite || v < 0 || lokasi.text.trim().isEmpty) return;
                cubit.terima(jenis, v, lokasi.text.trim());
                Navigator.pop(c);
              },
              child: const Text('Simpan'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final data = context.watch<SensorCubit>().state;
    final cubit = context.read<SensorCubit>();
    return Scaffold(
      appBar: AppBar(title: const Text('Peringatan Dini'), actions: [
        IconButton(
          icon: const Icon(Icons.history),
          onPressed: () => Navigator.push(context,
              MaterialPageRoute(builder: (_) => const Riwayat())),
        ),
      ]),
      body: ListView(padding: const EdgeInsets.all(12), children: [
        SwitchListTile(
          title: const Text('Simulasi sensor (tiap 10 detik)'),
          value: cubit.simulasiAktif,
          onChanged: cubit.aturSimulasi,
        ),
        for (final e in daftarJenis.entries)
          SensorCard(jenis: e.value, data: data[e.key]),
      ]),
      floatingActionButton: FloatingActionButton(
          onPressed: () => _inputManual(context), child: const Icon(Icons.add)),
    );
  }
}