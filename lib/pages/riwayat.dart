import 'package:flutter/material.dart';
import '../db/database_helper.dart';
import '../models/sensor.dart';
import '../theme/app_theme.dart';

class Riwayat extends StatefulWidget {
  const Riwayat({super.key});
  @override
  State<Riwayat> createState() => _RiwayatState();
}

class _RiwayatState extends State<Riwayat> {
  late Future<List<PembacaanSensor>> _data;

  @override
  void initState() {
    super.initState();
    _data = DatabaseHelper.instance.ambilSemua();
  }

  void _muatUlang() {
    if (!mounted) return;
    setState(() {
      _data = DatabaseHelper.instance.ambilSemua();
    });
  }

  Future<void> _koreksi(PembacaanSensor p) async {
    final c = TextEditingController(text: '${p.nilai}');
    final baru = await showDialog<double>(
      context: context,
      builder: (d) => AlertDialog(
        title: const Text('Koreksi Nilai'),
        content: TextField(controller: c,
            keyboardType: const TextInputType.numberWithOptions(decimal: true)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(d), child: const Text('Batal')),
          TextButton(
              onPressed: () => Navigator.pop(
                  d, double.tryParse(c.text.replaceAll(',', '.'))),
              child: const Text('Simpan')),
        ],
      ),
    );
    if (baru == null || !baru.isFinite || baru < 0) return;
    await DatabaseHelper.instance.ubahNilai(p.id!, baru);
    _muatUlang();
  }

  // Data sudah terurut terbaru, jadi kecocokan pertama = pembacaan terbaru.
  Widget _indikator(List<PembacaanSensor> data) => Wrap(
        spacing: 4,
        alignment: WrapAlignment.center,
        children: daftarJenis.entries.map((e) {
          final i = data.indexWhere((p) => p.jenisSensor == e.key);
          final s = i < 0 ? '-' : e.value.status(data[i].nilai);
          return Chip(
            label: Text('${e.value.label.split(' ').last}: $s',
                style: const TextStyle(fontSize: 11, color: Colors.white)),
            backgroundColor: i < 0 ? Colors.grey : AppTheme.warnaStatus(s),
          );
        }).toList(),
      );

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<PembacaanSensor>>(
      future: _data,
      builder: (context, snap) {
        final data = snap.data ?? [];
        return Scaffold(
          appBar: AppBar(
            title: const Text('Riwayat Sensor'),
            bottom: PreferredSize(
                preferredSize: const Size.fromHeight(96), child: _indikator(data)),
            actions: [
              IconButton(icon: const Icon(Icons.refresh), onPressed: _muatUlang),
            ],
          ),
          body: snap.connectionState == ConnectionState.waiting
              ? const Center(child: CircularProgressIndicator())
              : snap.hasError
                  ? Center(child: Text('Gagal memuat: ${snap.error}'))
                  : data.isEmpty
                      ? const Center(child: Text('Belum ada riwayat.'))
                      : ListView.builder(
                          itemCount: data.length,
                          itemBuilder: (context, i) {
                            final p = data[i];
                            final j = daftarJenis[p.jenisSensor]!;
                            return Dismissible(
                              key: ValueKey(p.id),
                              direction: DismissDirection.endToStart,
                              background: Container(
                                color: Colors.red,
                                alignment: Alignment.centerRight,
                                padding: const EdgeInsets.only(right: 20),
                                child: const Icon(Icons.delete, color: Colors.white),
                              ),
                              confirmDismiss: (_) async {
                                await DatabaseHelper.instance.hapus(p.id!);
                                _muatUlang();
                                return false;
                              },
                              child: ListTile(
                                title: Text('${j.label}: ${p.nilai} ${j.satuan}'),
                                subtitle: Text('${p.lokasiPos}\n'
                                    '${p.waktu.substring(0, 19).replaceFirst('T', ' ')}'),
                                trailing: const Icon(Icons.edit),
                                onTap: () => _koreksi(p),
                              ),
                            );
                          },
                        ),
        );
      },
    );
  }
}