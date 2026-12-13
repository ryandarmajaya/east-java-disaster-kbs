MATCH (w:Kabupaten)-[:PRIORITAS_UNTUK]->(g:KelompokBencana),
      (w)-[b:BERULANG_PADA]->(j:JenisBencana)-[:TERMASUK]->(g)
OPTIONAL MATCH (w)-[:BERTETANGGA_DENGAN]->(t:Kabupaten)
               -[:PRIORITAS_UNTUK]->(g)
WITH w, j, b, t
ORDER BY t.nama
WITH w, j, b, collect(DISTINCT t.nama) AS koordinasi
MERGE (r:Rekomendasi {
  wilayah: w.nama, jenis: j.nama, musim: b.musim})
  SET r.jumlah_tahun = b.jumlah_tahun,
      r.koordinasi = koordinasi,
      r.aturan = 'R8'
MERGE (w)-[d:DIREKOMENDASIKAN]->(r)
  SET d.aturan = 'R8';
