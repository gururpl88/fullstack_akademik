import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'update_page.dart';

class SiswaPage extends StatefulWidget {
  final String baseUrl;
  const SiswaPage({super.key, required this.baseUrl});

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
        const SnackBar(content: Text('Siswa berhasil ditambahkan')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gagal menambahkan siswa')),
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
        const SnackBar(content: Text('Siswa berhasil dihapus')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gagal menghapus siswa')),
      );
    }
  }

  @override
  void initState() {
    super.initState();
    fetchSiswa();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Daftar Siswa (Tabel)')),
      body: Column(
        children: [
          // Form tambah siswa
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _namaController,
                    decoration: const InputDecoration(labelText: 'Nama'),
                  ),
                ),
                Expanded(
                  child: TextField(
                    controller: _nisController,
                    decoration: const InputDecoration(labelText: 'NIS'),
                  ),
                ),
                Expanded(
                  child: TextField(
                    controller: _jurusanController,
                    decoration: const InputDecoration(labelText: 'Jurusan'),
                  ),
                ),
                ElevatedButton(
                  onPressed: createSiswa,
                  child: const Text('Tambah'),
                ),
              ],
            ),
          ),

          // Tabel siswa
          Expanded(
            child: siswa.isEmpty
                ? const Center(child: CircularProgressIndicator())
                : SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: SizedBox(
                      width: 700,
                      child: Column(
                        children: [
                          // Header tabel
                          Container(
                            color: Colors.cyan,
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            child: Row(
                              children: const [
                                Expanded(
                                    flex: 2,
                                    child: Text("Nama",
                                        style: TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.bold))),
                                Expanded(
                                    flex: 1,
                                    child: Text("NIS",
                                        style: TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.bold))),
                                Expanded(
                                    flex: 2,
                                    child: Text("Jurusan",
                                        style: TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.bold))),
                                Expanded(
                                    flex: 1,
                                    child: Text("Aksi",
                                        style: TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.bold))),
                              ],
                            ),
                          ),

                          // Isi tabel
                          Expanded(
                            child: ListView.builder(
                              itemCount: siswa.length,
                              itemBuilder: (context, index) {
                                return Container(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 8),
                                  decoration: BoxDecoration(
                                    border: Border(
                                      bottom: BorderSide(
                                          color: Colors.grey.shade300),
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      Expanded(
                                          flex: 2,
                                          child: Text(siswa[index]['nama'])),
                                      Expanded(
                                          flex: 1,
                                          child: Text(siswa[index]['nis'].toString())),
                                      Expanded(
                                          flex: 2,
                                          child:
                                              Text(siswa[index]['jurusan'])),
                                      Expanded(
                                        flex: 1,
                                        child: Row(
                                          children: [
                                            IconButton(
                                              icon: const Icon(Icons.edit,
                                                  color: Colors.blue),
                                              onPressed: () async {
                                                final result =
                                                    await Navigator.push(
                                                  context,
                                                  MaterialPageRoute(
                                                    builder: (_) => UpdatePage(
                                                      baseUrl: widget.baseUrl,
                                                      siswa: siswa[index],
                                                    ),
                                                  ),
                                                );
                                                if (result == true) {
                                                  fetchSiswa();
                                                }
                                              },
                                            ),
                                            IconButton(
                                              icon: const Icon(Icons.delete,
                                                  color: Colors.red),
                                              onPressed: () => deleteSiswa(
                                                  siswa[index]['id']),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
