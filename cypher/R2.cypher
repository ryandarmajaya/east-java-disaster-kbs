MATCH (k:Kejadian)-[:BERJENIS]->(j:JenisBencana),
      (k)-[:TERJADI_DI]->(w:Kabupaten),
      (k)-[:DALAM_CUACA]->(c:CuacaMingguan)
WITH j, c.awal_minggu AS minggu, collect(DISTINCT w) AS wilayah
UNWIND wilayah AS a
CALL apoc.path.subgraphNodes(a, {
  relationshipFilter: 'BERTETANGGA_DENGAN',
  whitelistNodes: wilayah}) YIELD node
WITH j, minggu, a, collect(node) AS komponen
WITH j, minggu, a, komponen, [x IN komponen | x.nama] AS nama
WHERE size(komponen) >= 2
  AND a.nama = reduce(m = nama[0], x IN nama |
                      CASE WHEN x < m THEN x ELSE m END)
WITH percentileCont(size(komponen), 0.75) AS ambang,
     collect({jenis: j.nama, minggu: minggu,
              wakil: a.nama, anggota: komponen}) AS semua
UNWIND semua AS g
WITH g, ambang
WHERE size(g.anggota) >= ambang
MERGE (kl:KlasterWilayah {
  jenis: g.jenis, minggu: g.minggu, wakil: g.wakil})
  SET kl.ukuran = size(g.anggota),
      kl.aturan = 'R2'
WITH kl, g
UNWIND g.anggota AS w
MERGE (w)-[r:ANGGOTA_KLASTER]->(kl)
  SET r.aturan = 'R2';
