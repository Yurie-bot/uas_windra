class Helm {
  String id;
  String nama;
  int harga;
  int stok;
  String foto;

  Helm({
    required this.id,
    required this.nama,
    required this.harga,
    required this.stok,
    required this.foto,
  });

  factory Helm.fromJson(Map<String, dynamic> json) => Helm(
    id: json['kd_helm'] ?? '',
    nama: json['nama'] ?? '',
    harga: int.tryParse(json['harga'].toString()) ?? 0,
    stok: int.tryParse(json['stok'].toString()) ?? 0,
    foto: json['foto'] ?? '',
  );

  Map<String, String> toForm() => {
    'kd_helm': id,
    'nama': nama,
    'harga': harga.toString(),
    'stok': stok.toString(),
    'foto': foto,
  };
}
