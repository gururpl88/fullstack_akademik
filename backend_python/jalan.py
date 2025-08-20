from flask import Flask, request, jsonify
import sqlite3
from flask_cors import CORS

app = Flask(__name__)
CORS(app)

DB_NAME = 'akademik.db'

@app.route('/')
def home():
    return jsonify({"message": "API Python berjalan"})

# Fungsi koneksi database
def get_db_connection():
    conn = sqlite3.connect(DB_NAME)
    conn.row_factory = sqlite3.Row
    return conn

# GET semua siswa
@app.route('/api/siswa', methods=['GET'])
def get_siswa():
    conn = get_db_connection()
    siswa = conn.execute('SELECT * FROM siswa').fetchall()
    conn.close()
    return jsonify([dict(row) for row in siswa])

# POST tambah siswa
@app.route('/api/siswa', methods=['POST'])
def tambah_siswa():
    data = request.get_json()
    nama = data.get('nama')
    nis = data.get('nis')
    jurusan = data.get('jurusan')
    
    if not nama or not nis or not jurusan:
        return jsonify({'error': 'Data tidak ada'}), 400
    
    conn = get_db_connection()
    conn.execute(
        'INSERT INTO siswa (nama, nis, jurusan) VALUES (?, ?, ?)',
        (nama, nis, jurusan)
    )
    conn.commit()
    conn.close()
    
    return jsonify({'message': 'Siswa berhasil ditambahkan'}), 201

# PUT update siswa berdasarkan id
@app.route('/api/siswa/<int:id>', methods=['PUT'])
def update_siswa(id):
    data = request.get_json()

    # Ambil data dari request
    nama = data.get('nama')
    nis = data.get('nis')
    jurusan = data.get('jurusan')

    # Validasi input
    if not all([nama, nis, jurusan]):
        return jsonify({'error': 'Data tidak lengkap'}), 400

    try:
        with get_db_connection() as conn:
            cursor = conn.cursor()
            cursor.execute(
                'UPDATE siswa SET nama=?, nis=?, jurusan=? WHERE id=?',
                (nama, nis, jurusan, id)
            )
            conn.commit()

            if cursor.rowcount == 0:
                return jsonify({'error': 'Siswa tidak ditemukan'}), 404

    except Exception as e:
        return jsonify({'error': str(e)}), 500

    return jsonify({'message': 'Siswa berhasil diupdate'})


# DELETE hapus siswa berdasarkan id
@app.route('/api/siswa/<int:id>', methods=['DELETE'])
def delete_siswa(id):
    try:
        conn = get_db_connection()
        cursor = conn.cursor()
        
        cursor.execute('DELETE FROM siswa WHERE id = ?', (id,))
        
        if cursor.rowcount == 0:
            conn.close()
            return jsonify({'error': 'Siswa tidak ditemukan'}), 404
        
        conn.commit()
        conn.close()
        
        return jsonify({'message': 'Siswa berhasil dihapus'})
    
    except Exception as e:
        return jsonify({'error': str(e)}), 500


if __name__ == '__main__':
    app.run(host='10.151.176.113', port=5000)
