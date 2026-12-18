class Jenis {
  final String label, satuan;
  final double waspada, siaga;
  const Jenis(this.label, this.satuan, this.waspada, this.siaga);
  String status(double v) => v >= siaga ? 'Siaga' : v >= waspada ? 'Waspada' : 'Aman';
}

const daftarJenis = {
  'ketinggian_air': Jenis('Ketinggian Air', 'cm', 150, 250),
  'pergeseran_tanah': Jenis('Pergeseran Tanah', 'mm', 10, 30),
  'curah_hujan': Jenis('Curah Hujan', 'mm/jam', 20, 50),
};

class PembacaanSensor {
  final int? id;
  final String jenisSensor, lokasiPos, waktu;
  final double nilai;
  PembacaanSensor({this.id, required this.jenisSensor, required this.nilai,
      required this.lokasiPos, required this.waktu});

  Map<String, dynamic> toMap() => {'id': id, 'jenis_sensor': jenisSensor,
      'nilai': nilai, 'lokasi_pos': lokasiPos, 'waktu': waktu};

  factory PembacaanSensor.fromMap(Map<String, dynamic> m) => PembacaanSensor(
      id: m['id'] as int?,
      jenisSensor: m['jenis_sensor'] as String,
      nilai: (m['nilai'] as num).toDouble(),
      lokasiPos: m['lokasi_pos'] as String,
      waktu: m['waktu'] as String);
}