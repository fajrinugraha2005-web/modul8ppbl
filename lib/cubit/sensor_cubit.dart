import 'dart:async';
import 'dart:math';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../db/database_helper.dart';
import '../models/sensor.dart';

class SensorCubit extends Cubit<Map<String, PembacaanSensor>> {
  SensorCubit() : super({});
  Timer? _timer;
  bool get simulasiAktif => _timer != null;

  Future<void> terima(String jenis, double nilai, String lokasi) async {
    final p = PembacaanSensor(jenisSensor: jenis, nilai: nilai,
        lokasiPos: lokasi, waktu: DateTime.now().toIso8601String());
    emit({...state, jenis: p});
    await DatabaseHelper.instance.tambah(p);
  }

  void aturSimulasi(bool aktif) {
    _timer?.cancel();
    _timer = null;
    if (aktif) {
      final acak = Random();
      _timer = Timer.periodic(const Duration(seconds: 10), (_) {
        final jenis = daftarJenis.keys.elementAt(acak.nextInt(3));
        final maks = daftarJenis[jenis]!.siaga * 1.2;
        terima(jenis, (acak.nextDouble() * maks).roundToDouble(),
            'Pos ${acak.nextInt(3) + 1}');
      });
    }
    emit({...state});
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}