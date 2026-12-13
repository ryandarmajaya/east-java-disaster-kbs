MATCH (k:Kejadian)
WHERE k.rumah_rusak_berat > 0
WITH percentileCont(k.rumah_rusak_berat, 0.75) AS ambang
MERGE (p:PenandaKejadian {nama: 'Berdampak besar'})
WITH ambang, p
MATCH (k:Kejadian)
WHERE k.meninggal > 0 OR k.hilang > 0 OR k.rumah_rusak_berat >= ambang
MERGE (k)-[r:DITANDAI]->(p)
  SET r.aturan = 'R3';
