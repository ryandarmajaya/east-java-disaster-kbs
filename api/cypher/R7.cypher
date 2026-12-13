MATCH (w:Kabupaten)-[:RAWAN_TERHADAP]->(g:KelompokBencana)
OPTIONAL MATCH (k:Kejadian)-[:DITANDAI]->
                 (:PenandaKejadian {nama: 'Berdampak besar'}),
               (k)-[:TERJADI_DI]->(w),
               (k)-[:BERJENIS]->(:JenisBencana)-[:TERMASUK]->(g)
WITH w, g, count(k) AS besar
WITH percentileCont(besar, 0.75) AS ambang,
     collect({w: w, g: g, besar: besar}) AS daftar
UNWIND daftar AS d
WITH ambang, d.w AS w, d.g AS g, d.besar AS besar
WHERE besar >= ambang
MERGE (w)-[r:PRIORITAS_UNTUK]->(g)
  SET r.besar = besar,
      r.aturan = 'R7';
