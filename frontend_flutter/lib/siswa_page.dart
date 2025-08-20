import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'update_page.dart';


class SiswaPage extends StatefulWidget {
  final String baseUrl;
  SiswaPage({required this.baseUrl});

  @override
  _SiswaPageState createState() => _SiswaPageState();
}

class _SiswaPageState extends State<SiswaPage> {
  List siswa = [];
  final _namaController = TextEditingController();
  final _nisController = TextEditingController();
  final _jurusanController = TextEditingController();

  Future<void> fetchSiswa() async {
    final response = await http.get(Uri.parse('${widget.baseUrl}/api/siswa'));
    if (response.statusCode == 200) {
      setState(() {
        siswa = jsonDecode(response.body);
      });
    }
  }

  Future<void> createSiswa() async {
    final response = await http.post(
      Uri.parse('${widget.baseUrl}/api/siswa'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'nama': _namaController.text,
        'nis': _nisController.text,
        'jurusan': _jurusanController.text,
      }),
    );
    if (response.statusCode == 201) {
      fetchSiswa();
      _namaController.clear();
      _nisController.clear();
      _jurusanController.clear();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Siswa berhasil ditambahkan')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menambahkan siswa')),
      );
    }
  }

  Future<void> updateSiswa(int id, String nama, String nis, String jurusan) async {
    final response = await http.put(
      Uri.parse('${widget.baseUrl}/api/siswa/$id'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'nama': nama,
        'nis': nis,
        'jurusan': jurusan,
      }),
    );
    if (response.statusCode == 200) {
      fetchSiswa();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Siswa berhasil diupdate')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal mengupdate siswa')),
      );
    }
  }

  Future<void> deleteSiswa(int id) async {
    final response = await http.delete(
      Uri.parse('${widget.baseUrl}/api/siswa/$id'),
    );
    if (response.statusCode == 200) {
      fetchSiswa();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Siswa berhasil dihapus')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menghapus siswa')),
      );
    }
  }

  void showUpdateDialog(Map siswaItem) {
    final TextEditingController namaController = TextEditingController(text: siswaItem['nama']);
    final TextEditingController nisController = TextEditingController(text: siswaItem['nis']);
    final TextEditingController jurusanController = TextEditingController(text: siswaItem['jurusan']);

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Edit Siswa'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: namaController,
                decoration: InputDecoration(labelText: 'Nama'),
              ),
              TextField(
                controller: nisController,
                decoration: InputDecoration(labelText: 'NIS'),
              ),
              TextField(
                controller: jurusanController,
                decoration: InputDecoration(labelText: 'Jurusan'),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context); // tutup dialog
              },
              child: Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () {
                updateSiswa(
                  siswaItem['id'],
                  namaController.text,
                  nisController.text,
                  jurusanController.text,
                );
                Navigator.pop(context); // tutup dialog
              },
              child: Text('Simpan'),
            ),
          ],
        );
      },
    );
  }

  @override
  void initState() {
    super.initState();
    fetchSiswa();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Daftar Siswa')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _namaController,
                    decoration: InputDecoration(labelText: 'Nama'),
                  ),
                ),
                Expanded(
                  child: TextField(
                    controller: _nisController,
                    decoration: InputDecoration(labelText: 'NIS'),
                  ),
                ),
                Expanded(
                  child: TextField(
                    controller: _jurusanController,
                    decoration: InputDecoration(labelText: 'Jurusan'),
                  ),
                ),
                ElevatedButton(
                  onPressed: createSiswa,
                  child: Text('Tambah'),
                ),
              ],
            ),
          ),
          Expanded(
            child: siswa.isEmpty
                ? Center(child: CircularProgressIndicator())
                : ListView.builder(
                    itemCount: siswa.length,
                    itemBuilder: (context, index) {
                      return ListTile(
                        title: Text(siswa[index]['nama']),
                        subtitle: Text(
                            'NIS: ${siswa[index]['nis']} | Jurusan: ${siswa[index]['jurusan']}'),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit, color: Colors.blue),
                              onPressed: () async {
                                final result = await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => UpdatePage(
                                  baseUrl: widget.baseUrl,
                                  siswa: siswa[index],
                                  ),
                                ),
                                );
                                if (result == true) {
                                  fetchSiswa(); // Refresh data setelah update
                                }
                              },
                            ),
                            IconButton(
                              icon: Icon(Icons.delete, color: Colors.red),
                              onPressed: () => deleteSiswa(siswa[index]['id']),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
