import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class UpdatePage extends StatefulWidget {
  final String baseUrl;
  final Map siswa;

  const UpdatePage({super.key, required this.baseUrl, required this.siswa});

  @override
  State<UpdatePage> createState() => _UpdatePageState();
}

class _UpdatePageState extends State<UpdatePage> {
  late TextEditingController _namaController;
  late TextEditingController _nisController;
  late TextEditingController _jurusanController;

  @override
  void initState() {
    super.initState();
    _namaController = TextEditingController(text: widget.siswa['nama']);
    _nisController = TextEditingController(text: widget.siswa['nis'].toString());
    _jurusanController = TextEditingController(text: widget.siswa['jurusan']);
  }

  Future<void> updateSiswa() async {
    final response = await http.put(
      Uri.parse('${widget.baseUrl}/api/siswa/${widget.siswa['id']}'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'nama': _namaController.text,
        'nis': _nisController.text,
        'jurusan': _jurusanController.text,
      }),
    );

    if (response.statusCode == 200) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Siswa berhasil diupdate')),
        );
        Navigator.pop(context, true); // Kembalikan status sukses
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gagal mengupdate siswa')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Edit Siswa')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _namaController,
              decoration: const InputDecoration(labelText: 'Nama'),
            ),
            TextField(
              controller: _nisController,
              decoration: const InputDecoration(labelText: 'NIS'),
            ),
            TextField(
              controller: _jurusanController,
              decoration: const InputDecoration(labelText: 'Jurusan'),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: updateSiswa,
              child: const Text('Simpan Perubahan'),
            ),
          ],
        ),
      ),
    );
  }
}
