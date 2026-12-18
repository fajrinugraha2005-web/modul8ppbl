import 'package:flutter/material.dart';
import '../models/sensor.dart';
import '../theme/app_theme.dart';

class SensorCard extends StatelessWidget {
  final Jenis jenis;
  final PembacaanSensor? data;
  const SensorCard({super.key, required this.jenis, this.data});

  @override
  Widget build(BuildContext context) {
    final d = data;
    final status = d == null ? '-' : jenis.status(d.nilai);
    return Card(
      child: ListTile(
        title: Text(jenis.label),
        subtitle: Text(d == null
            ? 'Belum ada data'
            : '${d.nilai} ${jenis.satuan} • ${d.lokasiPos}'),
        trailing: Text(status,
            style: TextStyle(
                color: d == null ? null : AppTheme.warnaStatus(status),
                fontWeight: FontWeight.bold)),
      ),
    );
  }
}