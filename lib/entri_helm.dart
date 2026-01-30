import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'globals.dart';
import 'helm.dart';

class EntriHelm extends StatefulWidget {
  final Helm? data;
  const EntriHelm({super.key, this.data});

  @override
  State<EntriHelm> createState() => _EntriHelmState();
}

class _EntriHelmState extends State<EntriHelm> {
  final formKey = GlobalKey<FormState>();
  final idC = TextEditingController();
  final namaC = TextEditingController();
  final hargaC = TextEditingController();
  final stokC = TextEditingController();
  final fotoC = TextEditingController();

  final List<String> fotoList = ["helm_kyt.png", "arai.png"];

  @override
  void initState() {
    super.initState();
    if (widget.data != null) {
      idC.text = widget.data!.id;
      namaC.text = widget.data!.nama;
      hargaC.text = widget.data!.harga.toString();
      stokC.text = widget.data!.stok.toString();
      fotoC.text = widget.data!.foto;
    } else {
      generateIdHelm();
    }
  }

  Future<void> generateIdHelm() async {
    try {
      final res = await http.get(Uri.parse("$baseUrl?op=list"));
      if (res.statusCode == 200) {
        final List json = jsonDecode(res.body);
        final nextNumber = json.length + 1;
        final formatted = nextNumber.toString().padLeft(3, '0');
        idC.text = "H$formatted";
      }
    } catch (e) {
      print("Gagal generate ID: $e");
      idC.text = "H999";
    }
  }

  Future<void> simpan() async {
    final body = {
      'kd_helm': idC.text,
      'nama': namaC.text,
      'harga': hargaC.text,
      'stok': stokC.text,
      'foto': fotoC.text,
    };
    final op = widget.data == null ? 'insert' : 'update';
    print("Kirim ke PHP: $body");

    try {
      final res = await http.post(Uri.parse("$baseUrl?op=$op"), body: body);
      print("Respons dari PHP: ${res.body}");
      Navigator.pop(context);
    } catch (e) {
      print("Gagal kirim data: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Color.fromRGBO(79, 77, 77, 1),
        title: Text(widget.data == null ? "Tambah Helm" : "Edit Helm"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: idC,
                decoration: const InputDecoration(labelText: "Kode Helm"),
                readOnly: true,
              ),
              TextFormField(
                controller: namaC,
                decoration: const InputDecoration(labelText: "Nama Helm"),
                validator: (val) =>
                    val == null || val.isEmpty ? "Nama Helm wajib diisi" : null,
              ),
              TextFormField(
                controller: hargaC,
                decoration: const InputDecoration(labelText: "harga"),
                validator: (val) =>
                    val == null || val.isEmpty ? "Harga wajib diisi" : null,
              ),
              TextFormField(
                controller: stokC,
                decoration: const InputDecoration(labelText: "Stok"),
                keyboardType: TextInputType.number,
                validator: (val) =>
                    val == null || val.isEmpty ? "Stok wajib diisi" : null,
              ),
              DropdownButtonFormField<String>(
                value: fotoC.text.isNotEmpty ? fotoC.text : null,
                items: fotoList
                    .map((f) => DropdownMenuItem(value: f, child: Text(f)))
                    .toList(),
                onChanged: (val) => setState(() => fotoC.text = val ?? ''),
                decoration: const InputDecoration(labelText: "Pilih Foto Helm"),
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                label: const Text("Simpan"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color.fromARGB(255, 88, 91, 89),
                ),
                onPressed: () {
                  if (formKey.currentState!.validate()) {
                    simpan();
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
