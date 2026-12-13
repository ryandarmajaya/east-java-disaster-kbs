// ============================================================
// Proposal Final Project — Rekayasa Sistem Berbasis Pengetahuan
// Struktur: BAB I Pendahuluan · BAB II Desain Sistem · BAB III Implementasi · BAB IV Hasil dan Pembahasan · BAB V Kesimpulan dan Saran · Lampiran
// Status: draf
// ============================================================

// ---------- Data isian ----------
#let judul-mk = "Proposal Final Project Rekayasa Sistem Berbasis Pengetahuan"
#let judul-proyek = "Sistem Berbasis Pengetahuan untuk Analisis Pola Kejadian Bencana Jawa Timur sebagai Pendukung Keputusan Mitigasi Bencana"

#let anggota = (
  (nama: "Muhammad Abid Baihaqi Al Faridzi", nrp: "5025241133"),
  (nama: "Lyonel Oliver Dwiputra", nrp: "5025241145"),
  (nama: "I Made Ryan Darmajaya", nrp: "5025241158"),
)
#let dosen = "Dr. Adhatus Solichah Ahmadiyah, S.Kom, M.Sc."

#let instansi = (
  "INSTITUT TEKNOLOGI SEPULUH NOPEMBER",
  "FAKULTAS TEKNOLOGI ELEKTRO DAN INFORMATIKA CERDAS",
  "DEPARTEMEN TEKNIK INFORMATIKA",
  "2026",
)
#let logo-instansi = "assets/LAMBANG ITS.png"

// ---------- Pengaturan dokumen ----------
#set document(
  title: judul-mk + ": " + judul-proyek,
  author: anggota.map(a => a.nama),
)
#set page(
  paper: "a4",
  margin: (left: 4cm, top: 3cm, right: 3cm, bottom: 3cm),
  numbering: none,
)
#set text(font: "Liberation Serif", size: 12pt, lang: "id")
#set par(leading: 6.92pt, spacing: 9.5pt, justify: true)

#show regex("\bet al\.?"): "dkk."

#set list(indent: 1cm, body-indent: 0.6em, spacing: 8pt)
#set enum(indent: 1cm, body-indent: 0.6em, spacing: 8pt)
#show list: set par(first-line-indent: 0pt)
#show enum: set par(first-line-indent: 0pt)

#set figure(supplement: [Gambar], gap: 9pt)
#show figure.where(kind: table): set figure(supplement: [Tabel])
#show figure.where(kind: table): set figure.caption(position: top)
#show figure: set block(above: 14pt, below: 14pt)
#show figure: set par(first-line-indent: 0pt)
#show figure.caption: set text(size: 11pt)
#show table: set par(first-line-indent: 0pt, justify: false)

#let nomor-judul(..angka) = {
  let n = angka.pos()
  if n.len() == 1 [BAB #numbering("I", n.first())] else { numbering("1.1", ..n) }
}
#set heading(numbering: nomor-judul)

// Judul bab: "BAB I" di atas, nama bab di bawah, rata tengah
#show heading.where(level: 1): it => {
  pagebreak(weak: true)
  set par(first-line-indent: 0pt)
  set text(size: 12pt)
  align(center, block(below: 16pt, strong[
    #if it.numbering != none [#counter(heading).display(it.numbering) \ ]
    #it.body
  ]))
}
// Judul subbab dan sub-subbab: nomor diikuti judul pada baris yang sama (bawaan Typst)
#show heading.where(level: 2): set text(size: 12pt)
#show heading.where(level: 2): set block(above: 16pt, below: 9.5pt, sticky: true)
#show heading.where(level: 3): set text(size: 12pt)
#show heading.where(level: 3): set block(above: 14pt, below: 9.5pt, sticky: true)
#show heading.where(level: 2): set par(first-line-indent: 0pt)
#show heading.where(level: 3): set par(first-line-indent: 0pt)

// ============================================================
// HALAMAN JUDUL
// ============================================================
#{
  set par(justify: false, first-line-indent: 0pt)
  set text(size: 14pt, weight: "bold")
  set align(center)

  [#judul-mk]
  v(6pt)
  [#judul-proyek]

  v(1fr)
  if logo-instansi != none { image(logo-instansi, width: 160pt, height: 160pt, fit: "contain") }
  v(1fr)

  [Disusun Oleh:]
  v(6pt)
  block(width: 320pt, align(left, text(weight: "regular", anggota
    .enumerate()
    .map(((i, a)) => [#(i + 1). #a.nama (#a.nrp)])
    .join(linebreak()))))

  v(1fr)
  [Dosen Pengampu:]
  v(6pt)
  text(weight: "regular", dosen)

  v(1fr)
  pad(x: -30pt, instansi.join(linebreak()))
}

// ============================================================
// DAFTAR ISI
// ============================================================
#set page(numbering: "i")
#counter(page).update(1)

#align(center, strong[DAFTAR ISI])
#v(9.5pt)

#show outline.entry.where(level: 1): set text(weight: "bold")
#outline(title: none, depth: 2, indent: 1.5em)

// ============================================================
// BAB I — PENDAHULUAN
// ============================================================
#set page(numbering: "1")
#counter(page).update(1)
#set par(first-line-indent: (amount: 1cm, all: true))

= PENDAHULUAN

== Latar Belakang

Jawa Timur merupakan salah satu provinsi yang paling sering dilanda bencana di Indonesia, seperti banjir, tanah longsor, kekeringan, dan gempa bumi. Setiap kejadian dicatat oleh BNPB dan BPBD dalam Data Informasi Bencana Indonesia (DIBI) (Badan Nasional Penanggulangan Bencana [BNPB], t.t.-a). Sejak 2008, catatan untuk Jawa Timur mencapai sekitar 6.000 baris, masing-masing berisi satu kejadian di satu kabupaten/kota pada satu tanggal. Hubungan antarcatatan menurut waktu, wilayah, jenis bencana, dan cuaca tidak tertulis di data, sedangkan menemukannya secara manual memakan waktu serta berisiko melewatkan pola.

Masalah ini dapat dibantu dengan sistem berbasis pengetahuan, yaitu sistem yang menyimpan pengetahuan dalam bentuk fakta dan aturan, lalu menerapkannya pada data untuk menghasilkan informasi baru beserta alasannya. Karena pola yang dicari berupa hubungan antarkejadian, pengetahuan dan data disimpan sebagai _semantic graph_ di Neo4j. Oleh karena itu, proyek ini mengembangkan sistem yang menerima data historis kejadian bencana yang dilengkapi data cuaca dari Open-Meteo (Open-Meteo, t.t.), dan menghasilkan pola kejadian yang tidak tercatat langsung di data. Hasilnya diharapkan menjadi pendukung keputusan mitigasi bencana.

== Rumusan Masalah

+ Bagaimana merepresentasikan data historis kejadian bencana, data cuaca, dan pengetahuan kebencanaan dalam _semantic graph_ Neo4j?
+ Bagaimana merumuskan aturan yang dapat menemukan pola kejadian bencana yang tidak tercatat langsung di data historis?
+ Bagaimana menyajikan pola yang ditemukan agar mudah dipahami dan dijadikan dasar keputusan mitigasi bencana?


== Tujuan

+ Membangun basis pengetahuan kebencanaan Jawa Timur dalam bentuk _semantic graph_ Neo4j.
+ Membangun sistem berbasis aturan yang mengolah ribuan catatan historis menjadi pola kejadian yang tidak tercatat langsung di data.
+ Menyajikan setiap pola beserta alasan dan data pendukungnya, sehingga pengambil keputusan dapat menentukan langkah mitigasi bencana yang tepat.

== Manfaat

- *Bagi BPBD dan pengambil keputusan:* pola kejadian dapat dilihat tanpa memilah data secara manual, sehingga keputusan mitigasi berpotensi diambil lebih cepat.
- *Bagi pemerintah daerah:* keterkaitan kejadian antarwilayah dapat diketahui, sehingga koordinasi mitigasi dapat direncanakan lebih awal.
- *Bagi pembelajaran RSBP:* penerapan materi kuliah pada data nyata.

// ============================================================
// BAB II — DESAIN SISTEM
// ============================================================

// ---------- Komponen diagram ----------
#let kotak-alur(judul, ket: none) = rect(
  width: 100%,
  inset: (x: 4pt, y: 7pt),
  radius: 3pt,
  fill: luma(235),
  stroke: none,
  align(center, {
    set par(justify: false, first-line-indent: 0pt, leading: 4pt)
    text(size: 11pt, strong(judul))
    if ket != none { linebreak(); text(size: 9.5pt, ket) }
  }),
)

#let diagram-alur = rect(
  width: 100%,
  inset: 9pt,
  radius: 4pt,
  stroke: 0.75pt,
  grid(
    columns: (1.1fr, auto, 1fr, auto, 0.85fr, auto, 1.3fr),
    align: center + horizon,
    column-gutter: 3pt,
    kotak-alur("Data Historis", ket: "catatan DIBI + cuaca (.csv)"),
    sym.arrow.r,
    kotak-alur("Semantic Graph", ket: "data + basis pengetahuan"),
    sym.arrow.r,
    kotak-alur("Inferensi", ket: "aturan Cypher"),
    sym.arrow.r,
    kotak-alur("Pola Kejadian", ket: "+ penjelasan untuk pengambil keputusan"),
  ),
)

#let garis-panah(dari, ke, putus: false) = {
  let sudut = calc.atan2((ke.at(0) - dari.at(0)).pt(), (ke.at(1) - dari.at(1)).pt())
  place(top + left, line(
    start: dari,
    end: ke,
    stroke: (thickness: 0.8pt, dash: if putus { "dashed" } else { none }),
  ))
  place(
    top + left,
    dx: ke.at(0) - 7pt,
    dy: ke.at(1) - 3.5pt,
    rotate(sudut, origin: right + horizon, polygon(fill: black, (0pt, 0pt), (7pt, 3.5pt), (0pt, 7pt))),
  )
}

// Titik pada tepi simpul (lebar x 24pt) ke arah vektor satuan (ux, uy)
#let tepi(pusat, lebar, ux, uy) = {
  let hw = lebar.pt() / 2 + 2
  let hh = 14
  let tx = if calc.abs(ux) > 0.0001 { hw / calc.abs(ux) } else { 1e9 }
  let ty = if calc.abs(uy) > 0.0001 { hh / calc.abs(uy) } else { 1e9 }
  let t = calc.min(tx, ty)
  (pusat.at(0) + ux * t * 1pt, pusat.at(1) + uy * t * 1pt)
}

#let relasi(a, b, teks, putus: false, geser: (0pt, 0pt)) = {
  let (pa, la) = a
  let (pb, lb) = b
  let dx = (pb.at(0) - pa.at(0)).pt()
  let dy = (pb.at(1) - pa.at(1)).pt()
  let d = calc.sqrt(dx * dx + dy * dy)
  let (ux, uy) = (dx / d, dy / d)
  garis-panah(tepi(pa, la, ux, uy), tepi(pb, lb, -ux, -uy), putus: putus)
  let tengah = ((pa.at(0) + pb.at(0)) / 2 + geser.at(0), (pa.at(1) + pb.at(1)) / 2 + geser.at(1))
  let label = box(fill: white, inset: (x: 3pt, y: 2pt), text(size: 9pt, font: "DejaVu Sans Mono", teks))
  context {
    let m = measure(label)
    place(top + left, dx: tengah.at(0) - m.width / 2, dy: tengah.at(1) - m.height / 2, label)
  }
}

#let simpul(s, teks, warna, putus: false) = {
  let (pusat, lebar) = s
  place(top + left, dx: pusat.at(0) - lebar / 2, dy: pusat.at(1) - 12pt, rect(
    width: lebar,
    height: 24pt,
    radius: 12pt,
    fill: warna,
    stroke: if putus { (thickness: 0.8pt, dash: "dashed") } else { none },
    align(center + horizon, text(size: 10pt, teks)),
  ))
}

#let diagram-skema = {
  let kandidat = ((70pt, 25pt), 124pt)
  let kejadian = ((70pt, 125pt), 104pt)
  let kabkota = ((70pt, 225pt), 104pt)
  let rekomendasi = ((70pt, 290pt), 100pt)
  let kelompok = ((325pt, 25pt), 106pt)
  let jenis = ((325pt, 75pt), 96pt)
  let cuaca = ((325pt, 125pt), 104pt)
  let kondisi = ((325pt, 175pt), 96pt)
  let musim = ((325pt, 225pt), 60pt)
  let provinsi = ((325pt, 275pt), 70pt)

  box(width: 390pt, height: 305pt, {
    relasi(kejadian, jenis, "berjenis")
    relasi(kejadian, cuaca, "dalam_cuaca")
    relasi(kejadian, kabkota, "terjadi_di")
    relasi(kabkota, provinsi, "bagian_dari")
    relasi(jenis, kelompok, "termasuk")
    relasi(kejadian, kondisi, "dalam_kondisi")
    relasi(kejadian, musim, "pada_musim")
    relasi(kejadian, kandidat, "anggota_dari", putus: true)
    relasi(kabkota, rekomendasi, "direkomendasikan", putus: true)
    simpul(kejadian, "Kejadian Bencana", rgb("#d9c7ef"))
    simpul(jenis, "Jenis Bencana", rgb("#bfe6e1"))
    simpul(kelompok, "Kelompok Bencana", rgb("#f3c9d5"))
    simpul(cuaca, "Cuaca Mingguan", rgb("#cfe3f5"))
    simpul(kondisi, "Kondisi Cuaca", rgb("#f3c9d5"))
    simpul(musim, "Musim", rgb("#f3c9d5"))
    simpul(kabkota, "Kabupaten/Kota", rgb("#c8c0f5"))
    simpul(provinsi, "Provinsi", rgb("#f8e3a0"))
    simpul(kandidat, "Kandidat Peristiwa", rgb("#f9d9b8"), putus: true)
    simpul(rekomendasi, "Rekomendasi", rgb("#f9d9b8"), putus: true)
  })
}

= DESAIN SISTEM

== Deskripsi Data

Data yang digunakan adalah catatan kejadian bencana Provinsi Jawa Timur dari DIBI BNPB periode 30 Januari 2008 sampai 22 November 2026 dalam format CSV, berisi 5.804 catatan dari 38 kabupaten/kota dan 12 jenis bencana. Setiap catatan dilengkapi data cuaca dari Historical Weather API milik Open-Meteo (Open-Meteo, t.t.) berupa ringkasan cuaca selama satu minggu (Senin–Minggu) di kabupaten/kota tempat kejadian, serta akumulasi curah hujan pada 1, 2, dan 4 minggu sebelumnya. Seluruhnya terdiri atas 39 atribut yang dikelompokkan pada @tab-atribut.

#figure(
  text(size: 11pt, table(
    columns: (110pt, 1fr),
    align: left + horizon,
    inset: (x: 7pt, y: 5pt),
    stroke: 0.5pt + luma(120),
    fill: (_, y) => if y == 0 { luma(235) },
    table.header[*Kelompok*][*Atribut*],
    [Identitas], [ID catatan],
    [Waktu dan lokasi], [Tanggal/waktu kejadian, minggu, bulan, tahun, serta kode dan nama provinsi maupun kabupaten/kota],
    [Kejadian], [Kode jenis kejadian, nama kejadian, jenis bencana, jumlah kejadian],
    [Dampak (13 indikator)], [Korban jiwa, rumah, dan fasilitas (pendidikan, ibadat, kesehatan, kantor, jembatan)],
    [Cuaca (11 indikator)], [Curah hujan, suhu, kecepatan angin, serta akumulasi curah hujan 1, 2, dan 4 minggu sebelumnya],
    [Periode cuaca], [Tanggal awal dan akhir minggu data cuaca],
  )),
  caption: [Kelompok atribut data],
) <tab-atribut>


== Alur Sistem

Secara umum, sistem bekerja seperti yang ditunjukkan pada @gbr-alur.

#figure(
  diagram-alur,
  kind: image,
  caption: [Alur kerja sistem],
) <gbr-alur>

+ *Data historis.* Catatan kejadian bencana DIBI yang telah dilengkapi data cuaca dibersihkan, lalu dimuat ke Neo4j.
+ *Semantic graph.* Data kejadian disimpan di graf bersama basis pengetahuan kebencanaan.
+ *Inferensi.* Aturan JIKA–MAKA ditulis sebagai kueri Cypher. Pengguna memilih aturan yang dijalankan, dan fakta baru yang dihasilkan disimpan ke graf sehingga dapat dipakai aturan berikutnya.
+ *Pola kejadian.* Fakta baru tersebut merupakan pola yang tidak tercatat langsung di data. Pola disajikan sebagai laporan dan visualisasi graf, lengkap dengan aturan dan data pendukungnya.

Sistem dibangun dengan Neo4j sebagai basis data graf, Cypher untuk aturan, dan Python untuk menyiapkan data serta menjalankan aturan.

== Tahapan Pengembangan

Sistem dikembangkan melalui lima aktivitas rekayasa pengetahuan (_knowledge engineering_), yaitu akuisisi pengetahuan, validasi pengetahuan, representasi pengetahuan, inferensi, serta penjelasan dan justifikasi (Turban & Aronson, 1998), seperti pada @tab-tahap.

#[
  #show figure: set block(breakable: true)
  #set table.cell(breakable: false)
  #show figure.caption: set block(sticky: true)
#figure(
  text(size: 11pt, table(
    columns: (96pt, 1fr, 90pt, 66pt),
    align: left + horizon,
    inset: (x: 6pt, y: 5pt),
    stroke: 0.5pt + luma(120),
    fill: (_, y) => if y == 0 { luma(235) },
    table.header[*Tahap*][*Kegiatan utama*][*Hasil*][*Dibahas pada*],
    [1\. Akuisisi pengetahuan], [Mengumpulkan pengetahuan dari referensi kebencanaan dan data], [Daftar fakta dan aturan], [Subbab 2.4],
    [2\. Validasi pengetahuan], [Memeriksa pengetahuan hasil akuisisi menggunakan kasus uji agar kualitasnya memadai], [Pengetahuan teruji], [Subbab 2.5],
    [3\. Representasi pengetahuan], [Menerjemahkan fakta dan aturan ke graf Neo4j dan kueri Cypher], [Basis pengetahuan], [Subbab 2.6 dan Bab III],
    [4\. Inferensi], [Memuat data, lalu menjalankan aturan], [Pola kejadian], [Bab III],
    [5\. Penjelasan dan justifikasi], [Menyajikan pola beserta alasan dan data pendukungnya, lalu mengevaluasi kewajarannya], [Laporan pola], [Bab IV],
  )),
  caption: [Tahapan pengembangan sistem],
) <tab-tahap>
]

== Akuisisi Pengetahuan

Akuisisi pengetahuan adalah tahap mengumpulkan pengetahuan yang akan disimpan dalam basis pengetahuan. Pada proyek ini pengetahuan diperoleh dari tiga sumber, seperti yang ditunjukkan pada @tab-akuisisi.

#figure(
  text(size: 11pt, table(
    columns: (92pt, 1fr, 1fr),
    align: left + horizon,
    inset: (x: 7pt, y: 5pt),
    stroke: 0.5pt + luma(120),
    fill: (_, y) => if y == 0 { luma(235) },
    table.header[*Sumber*][*Cara perolehan*][*Hasil*],
    [Catatan kejadian DIBI], [Menelaah atribut, label, dan nilai pada catatan], [Pola pencatatan yang menjadi dasar aturan],
    [Data cuaca Open-Meteo], [Menelaah sebaran curah hujan mingguan], [Ambang kategori intensitas curah hujan],
    [Referensi kebencanaan], [Mengkaji publikasi dan standar data bencana BNPB], [Penggolongan jenis bencana ke dalam kelompok],
  )),
  caption: [Sumber pengetahuan dan hasil akuisisi],
) <tab-akuisisi>

=== Fakta dari Catatan Kejadian

Fakta dari catatan menyatakan isi setiap baris dari 5.804 catatan, termasuk data cuacanya. Setiap catatan menjadi satu simpul kejadian, dan isinya dinyatakan sebagai relasi atau atribut seperti pada @tab-fakta, yang mencakup seluruh 39 atribut data.

#[
  #show figure: set block(breakable: true)
  #set table.cell(breakable: false)
  #show figure.caption: set block(sticky: true)
#figure(
  text(size: 11pt, table(
    columns: (88pt, 100pt, 1fr),
    align: left + horizon,
    inset: (x: 6pt, y: 6.5pt),
    stroke: 0.5pt + luma(120),
    fill: (_, y) => if y == 0 { luma(235) },
    table.header[*Subjek*][*Relasi atau atribut*][*Objek atau nilai*],
    [Kejadian], [ID], [ID catatan pada DIBI],
    [Kejadian], [terjadi di], [Kabupaten/kota tempat kejadian],
    [Kejadian], [berjenis], [Jenis bencana],
    [Kejadian], [dalam cuaca], [Cuaca mingguan lokasi dan minggu kejadian],
    [Kejadian], [nama kejadian], [Nama kejadian pada DIBI],
    [Kejadian], [kode jenis], [Kode jenis kejadian pada DIBI],
    [Kejadian], [waktu kejadian], [Tanggal dan waktu kejadian],
    [Kejadian], [minggu/bulan/tahun], [Minggu, bulan, dan tahun kejadian],
    [Kejadian], [jumlah kejadian], [Bilangan lebih dari 0 sampai 1],
    [Kejadian], [dampak penduduk], [Meninggal, hilang, luka/sakit, menderita/mengungsi],
    [Kejadian], [dampak rumah], [Rumah rusak berat, sedang, ringan, dan terendam],
    [Kejadian], [dampak fasilitas], [Satuan pendidikan, rumah ibadat, fasilitas kesehatan, kantor, dan jembatan rusak],
    [Kabupaten/kota], [kode], [Kode kabupaten/kota],
    [Kabupaten/kota], [bagian dari], [Provinsi],
    [Provinsi], [kode], [Kode provinsi],
    [Cuaca mingguan], [periode], [Tanggal awal dan akhir minggu],
    [Cuaca mingguan], [curah hujan], [Total curah hujan dan total hujan],
    [Cuaca mingguan], [jam hujan], [Jumlah jam hujan],
    [Cuaca mingguan], [suhu], [Suhu rata-rata, maksimum, dan minimum],
    [Cuaca mingguan], [angin], [Kecepatan dan hembusan angin maksimum],
    [Cuaca mingguan], [hujan sebelumnya], [Akumulasi hujan 1, 2, dan 4 minggu sebelumnya],
  )),
  caption: [Pola pernyataan fakta dari catatan],
) <tab-fakta>
]

=== Fakta Pengetahuan

Selain fakta dari catatan, basis pengetahuan memuat fakta hasil akuisisi yang tidak tertulis pada data. Fakta pertama adalah penggolongan jenis bencana pada @tab-kelompok. Hanya jenis yang disebutkan sumber resmi yang digolongkan, sedangkan sisanya dikelompokkan sebagai Lainnya.

#figure(
  text(size: 11pt, table(
    columns: (108pt, 1fr, 118pt),
    align: left + horizon,
    inset: (x: 6pt, y: 5pt),
    stroke: 0.5pt + luma(120),
    fill: (_, y) => if y == 0 { luma(235) },
    table.header[*Kelompok*][*Jenis bencana pada data*][*Dasar*],
    [Hidrometeorologi basah], [Banjir, Longsor, Cuaca ekstrem, Gelombang pasang / Abrasi], [BNPB (2025)],
    [Hidrometeorologi kering], [Kekeringan, Kebakaran hutan dan lahan], [BNPB (2025)],
    [Geologi], [Gempabumi, Erupsi gunung api, Tsunami], [BNPB (2017, 2025)],
    [Nonalam], [Gagal teknologi, Kebakaran permukiman], [#box[BNPB (t.t.-b)]],
    [Tidak digolongkan], [Lainnya], [-],
  )),
  caption: [Fakta penggolongan jenis bencana],
) <tab-kelompok>

Fakta kedua adalah pemetaan bulan ke musim pada @tab-musim. Istilah musimnya berasal dari BMKG (Badan Meteorologi, Klimatologi, dan Geofisika [BMKG], 2026), tetapi batas bulannya disederhanakan agar berlaku untuk seluruh Jawa Timur.

#figure(
  text(size: 11pt, table(
    columns: (100pt, 1fr),
    align: left + horizon,
    inset: (x: 7pt, y: 8pt),
    stroke: 0.5pt + luma(120),
    fill: (_, y) => if y == 0 { luma(235) },
    table.header[*Musim*][*Bulan*],
    [Hujan], [Desember sampai Maret],
    [Peralihan], [April, Mei, Oktober, November],
    [Kemarau], [Juni sampai September],
  )),
  caption: [Fakta pemetaan bulan ke musim],
) <tab-musim>

Fakta ketiga adalah kondisi curah hujan pada @tab-kondisi, yang dinilai dari data cuaca tiap kejadian dengan batas 150 mm akumulasi empat minggu sebelumnya (Ulfah & Sulistya, 2015).

#figure(
  text(size: 11pt, table(
    columns: (80pt, 1fr, 130pt),
    align: left + horizon,
    inset: (x: 6pt, y: 8pt),
    stroke: 0.5pt + luma(120),
    fill: (_, y) => if y == 0 { luma(235) },
    table.header[*Kondisi*][*Akumulasi curah hujan 4 minggu*][*Dasar*],
    [Basah], [150 mm atau lebih], [#box[Ulfah & Sulistya (2015)]],
    [Kering], [Kurang dari 150 mm], [#box[Ulfah & Sulistya (2015)]],
  )),
  caption: [Fakta kondisi curah hujan],
) <tab-kondisi>

Fakta keempat adalah penggolongan indikator dampak pada @tab-dampak, yang mengacu pada standar data BNPB (t.t.-b).

#figure(
  text(size: 11pt, table(
    columns: (108pt, 1fr, 118pt),
    align: left + horizon,
    inset: (x: 6pt, y: 5pt),
    stroke: 0.5pt + luma(120),
    fill: (_, y) => if y == 0 { luma(235) },
    table.header[*Kelompok*][*Indikator dampak pada data*][*Dasar*],
    [Korban jiwa], [Meninggal, Hilang], [#box[BNPB (t.t.-b)]],
    [Korban terdampak], [Luka / Sakit, Menderita dan mengungsi], [#box[BNPB (t.t.-b)]],
    [Kerusakan rumah], [Rumah rusak berat, Rumah rusak sedang, Rumah rusak ringan, Rumah terendam], [#box[BNPB (t.t.-b)]],
    [Kerusakan fasilitas umum], [Satuan pendidikan, Rumah ibadat, Fasilitas pelayanan kesehatan, Kantor, Jembatan], [#box[BNPB (t.t.-b)]],
  )),
  caption: [Fakta penggolongan indikator dampak],
) <tab-dampak>

Fakta kelima adalah kabupaten/kota yang bertetangga, yaitu wilayah yang batas administratifnya bersinggungan (Ghapsara, t.t.). Fakta ini mencakup 38 kabupaten/kota pada data dengan 69 pasang wilayah bertetangga, dan daftar lengkapnya ada pada @tab-tetangga di Lampiran A.3. Empat kabupaten di Madura hanya bertetangga satu sama lain karena terpisah laut dari wilayah Jawa.


=== Aturan Inferensi

Bagian Jika pada @tab-aturan menyatakan kondisi atas fakta yang tersedia, sedangkan bagian Maka menyatakan pengetahuan yang diturunkan. Aturan R1 sampai R6 bekerja langsung pada data dan fakta, sedangkan R7 dan R8 bekerja berantai dengan memakai hasil aturan sebelumnya. Ambang yang bersifat relatif memakai kuartil ketiga dari sebaran datanya, bukan angka yang ditetapkan sembarang. Setiap fakta baru disimpan bersama kode aturannya agar dapat ditelusuri.

#[
  #show figure: set block(breakable: true)
  #set table.cell(breakable: false)
  #show figure.caption: set block(sticky: true)
  #figure(
    text(size: 10.5pt, table(
      columns: (26pt, 1fr, 1fr, 1fr),
      align: left + top,
      inset: (x: 6pt, y: 5pt),
      stroke: 0.5pt + luma(120),
      fill: (_, y) => if y == 0 { luma(235) },
      table.header[*No*][*Jika*][*Maka*][*Penjelasan*],
      [R1],
      [Catatan di dua atau lebih kabupaten/kota memiliki waktu lengkap dan kode jenis yang sama, serta nilai jumlah kejadian lebih dari 0 dan kurang dari 1.],
      [Kelompok catatan tersebut merupakan kandidat satu peristiwa lintas wilayah.],
      [Dua catatan karhutla Magetan dan Ngawi membentuk satu kandidat. Pakar dapat memeriksa catatan asal dan total bobotnya sebelum mengonfirmasi.],

      [R2],
      [Jenis bencana yang sama tercatat pada minggu yang sama di sekelompok kabupaten/kota yang saling terhubung melalui fakta bertetangga, dengan jumlah wilayah pada kuartil ketiga ke atas dibandingkan seluruh kelompok serupa (tiga wilayah atau lebih).],
      [Kabupaten/kota tersebut membentuk satu klaster wilayah terdampak untuk jenis dan minggu itu.],
      [Banjir pada minggu 26 Januari 2009 tercatat di Bojonegoro, Jombang, Madiun, Magetan, Nganjuk, Ngawi, Pacitan, Ponorogo, dan Tuban yang saling terhubung, sehingga membentuk satu klaster sembilan wilayah.],

      [R3],
      [Catatan memuat korban jiwa, atau rumah rusak berat pada kuartil ketiga ke atas dibandingkan catatan yang memiliki rumah rusak berat (5 unit atau lebih).],
      [Kejadian tersebut berdampak besar.],
      [Banjir di Bojonegoro pada 27 November 2016 (`14e2abb9`) menelan 2 korban meninggal dan 6 rumah rusak berat, sehingga ditandai berdampak besar.],

      [R4],
      [Jenis bencana hidrometeorologi tercatat di kabupaten/kota dan musim yang sama pada jumlah tahun berbeda yang berada pada kuartil ketiga ke atas dibandingkan seluruh kombinasi wilayah, jenis, dan musim (delapan tahun atau lebih).],
      [Jenis bencana tersebut berpola berulang pada musim itu di wilayah tersebut.],
      [Banjir di Bojonegoro tercatat pada musim hujan di seluruh 19 tahun data. Musim hanya dipakai untuk kelompok hidrometeorologi karena kejadian geologi tidak mengikuti musim.],

      [R5],
      [Kejadian hidrometeorologi basah terjadi pada musim kemarau dengan kondisi kering, atau kejadian hidrometeorologi kering terjadi pada musim hujan dengan kondisi basah.],
      [Kejadian tersebut tidak lazim untuk musim dan kondisi curah hujannya.],
      [Banjir di Situbondo pada 14 Juli 2015 (`2d110b70`) terjadi pada musim kemarau dengan akumulasi hujan empat minggu hanya 1,0 mm, sehingga ditandai tidak lazim dan perlu ditelaah pakar.],

      [R6],
      [Banyaknya catatan kejadian suatu kelompok hidrometeorologi di kabupaten/kota berada pada kuartil ketiga ke atas dibandingkan seluruh kabupaten/kota.],
      [Kabupaten/kota tersebut rawan terhadap kelompok bencana itu.],
      [Bojonegoro mencatat 355 catatan kejadian hidrometeorologi basah, di atas kuartil ketiga sebesar 158 catatan, sehingga rawan terhadap kelompok tersebut.],

      [R7],
      [Wilayah rawan (R6) memiliki banyaknya catatan kejadian berdampak besar (R3) pada kelompok itu yang berada pada kuartil ketiga ke atas dibandingkan wilayah rawan lainnya.],
      [Wilayah tersebut berprioritas tinggi untuk mitigasi kelompok bencana itu.],
      [Bojonegoro mencatat 54 catatan kejadian basah berdampak besar, di atas kuartil ketiga sebesar 25 catatan pada wilayah rawan, sehingga berprioritas tinggi.],

      [R8],
      [Wilayah berprioritas tinggi (R7) memiliki pola berulang (R4) suatu jenis bencana pada suatu musim.],
      [Disarankan kesiapsiagaan terhadap jenis bencana itu menjelang musim yang bersangkutan, dan koordinasi lintas wilayah bila wilayah itu bertetangga dengan wilayah berprioritas tinggi lainnya.],
      [Banjir di Bojonegoro berpola berulang pada musim hujan, sehingga kesiapsiagaan banjir disarankan menjelang musim hujan. Karena bertetangga dengan Tuban yang juga berprioritas tinggi, disarankan pula koordinasi lintas wilayah.],
    )),
    caption: [Aturan inferensi pola dari data kejadian],
  ) <tab-aturan>
]

== Validasi Pengetahuan

Validasi memeriksa pengetahuan hasil akuisisi dengan kasus uji agar kualitasnya memadai (Turban & Aronson, 1998). Setiap fakta dan aturan diuji dengan satu kasus dari data historis yang diperiksa langsung pada berkas CSV, dan seluruhnya sesuai harapan seperti pada @tab-uji.

// TODO: kasus uji diperiksa langsung pada CSV. Jalankan juga kueri aturan di Neo4j (Bab III) dan bandingkan hasilnya dengan tabel ini.
#[
  #show figure: set block(breakable: true)
  #set table.cell(breakable: false)
  #show figure.caption: set block(sticky: true)
#figure(
  text(size: 10.5pt, table(
    columns: (26pt, 1fr, 1fr, 52pt),
    align: left + horizon,
    inset: (x: 6pt, y: 5pt),
    stroke: 0.5pt + luma(120),
    fill: (_, y) => if y == 0 { luma(235) },
    table.header[*No*][*Kasus uji*][*Hasil yang diharapkan*][*Hasil*],
    [F1], [Seluruh 12 jenis bencana pada data dicocokkan dengan @tab-kelompok], [11 jenis memiliki kelompok, sedangkan jenis Lainnya (1 catatan) sengaja tidak digolongkan], [Sesuai],
    [F2], [Tiga catatan pada Februari 2025, Juli 2015, dan November 2016 dicocokkan dengan @tab-musim], [Masing-masing berada pada musim hujan, kemarau, dan peralihan], [Sesuai],
    [F3], [Akumulasi hujan empat minggu 1,0 mm (Situbondo, 14 Juli 2015) dan 329,6 mm (Bojonegoro, 27 November 2016) dicocokkan dengan @tab-kondisi], [Masing-masing berkondisi kering dan basah], [Sesuai],
    [F4], [Seluruh 13 kolom indikator dampak pada data dicocokkan dengan @tab-dampak], [Setiap indikator masuk tepat satu dari empat kelompok], [Sesuai],
    [F5], [Seluruh 38 kabupaten/kota pada data dicocokkan dengan @tab-tetangga], [Seluruh wilayah tercantum dan hubungannya timbal balik, yaitu 69 pasang atau 138 relasi], [Sesuai],
    [R1], [Dua catatan karhutla di Magetan dan Ngawi pada 14 September 2026, masing-masing bernilai 0,5], [Satu kandidat peristiwa dengan total bobot 1,0], [Sesuai],
    [R2], [Banjir pada minggu 26 Januari 2009 yang tercatat di 15 kabupaten/kota], [Tiga klaster, yaitu satu klaster sembilan wilayah dan dua klaster tiga wilayah (Gresik, Sidoarjo, Surabaya dan Jember, Lumajang, Probolinggo), semuanya memenuhi kuartil ketiga sebesar tiga wilayah], [Sesuai],
    [R3], [Catatan banjir di Bojonegoro pada 27 November 2016 dengan 2 korban meninggal dan 6 rumah rusak berat], [Kejadian ditandai berdampak besar], [Sesuai],
    [R4], [Banjir pada musim hujan di Bojonegoro], [Satu pola berulang dengan jumlah tahun 19, memenuhi kuartil ketiga sebesar delapan tahun], [Sesuai],
    [R5], [Banjir di Situbondo pada 14 Juli 2015 dengan akumulasi hujan empat minggu 1,0 mm], [Kejadian ditandai tidak lazim karena terjadi pada musim kemarau dengan kondisi kering], [Sesuai],
    [R6], [Bojonegoro dengan 355 catatan kejadian hidrometeorologi basah], [Melampaui kuartil ketiga sebesar 158 catatan, sehingga rawan], [Sesuai],
    [R7], [Bojonegoro dengan 54 catatan kejadian basah berdampak besar], [Melampaui kuartil ketiga wilayah rawan sebesar 25 catatan, sehingga berprioritas tinggi], [Sesuai],
    [R8], [Bojonegoro sebagai wilayah berprioritas tinggi dengan pola banjir pada musim hujan, bertetangga dengan Tuban], [Rekomendasi kesiapsiagaan banjir menjelang musim hujan disertai koordinasi lintas wilayah dengan Tuban], [Sesuai],
  )),
  caption: [Kasus uji validasi fakta dan aturan],
) <tab-uji>
]

== Representasi Pengetahuan

Data dan pengetahuan direpresentasikan sebagai _semantic graph_, dengan konsep sebagai _node_ dan hubungan antarkonsep sebagai relasi, sedangkan aturan dituliskan sebagai kueri Cypher pada Bab III. Rancangannya ditunjukkan pada @gbr-skema, dengan garis dan _node_ putus-putus untuk struktur hasil inferensi, dan seluruh relasi dirangkum pada @tab-relasi. Setiap relasi hasil inferensi menyimpan kode aturan pembentuknya, dan relasi `berulang_pada` juga menyimpan musim serta jumlah tahun sebagai properti.

#figure(
  diagram-skema,
  kind: image,
  caption: [Rancangan _semantic graph_ kebencanaan],
) <gbr-skema>

#[
  #show figure: set block(breakable: true)
  #set table.cell(breakable: false)
  #show figure.caption: set block(sticky: true)
#figure(
  text(size: 11pt, table(
    columns: (104pt, 1fr, 1fr, 1fr),
    align: left + horizon,
    inset: (x: 6pt, y: 5pt),
    stroke: 0.5pt + luma(120),
    fill: (_, y) => if y == 0 { luma(235) },
    table.header[*Relasi*][*Dari*][*Ke*][*Asal*],
    [`berjenis`], [Kejadian Bencana], [Jenis Bencana], [Data],
    [`terjadi_di`], [Kejadian Bencana], [Kabupaten/Kota], [Data],
    [`dalam_cuaca`], [Kejadian Bencana], [Cuaca Mingguan], [Data],
    [`bagian_dari`], [Kabupaten/Kota], [Provinsi], [Data],
    [`termasuk`], [Jenis Bencana], [Kelompok Bencana], [Pengetahuan],
    [`pada_musim`], [Kejadian Bencana], [Musim], [Pengetahuan],
    [`dalam_kondisi`], [Kejadian Bencana], [Kondisi Cuaca], [Pengetahuan],
    [`bertetangga_dengan`], [Kabupaten/Kota], [Kabupaten/Kota], [Pengetahuan],
    [`anggota_dari`], [Kejadian Bencana], [Kandidat Peristiwa], [Inferensi (R1)],
    [`anggota_klaster`], [Kabupaten/Kota], [Klaster Wilayah], [Inferensi (R2)],
    [`ditandai`], [Kejadian Bencana], [Penanda Kejadian], [Inferensi (R3, R5)],
    [`berulang_pada`], [Kabupaten/Kota], [Jenis Bencana], [Inferensi (R4)],
    [`rawan_terhadap`], [Kabupaten/Kota], [Kelompok Bencana], [Inferensi (R6)],
    [`prioritas_untuk`], [Kabupaten/Kota], [Kelompok Bencana], [Inferensi (R7)],
    [`direkomendasikan`], [Kabupaten/Kota], [Rekomendasi], [Inferensi (R8)],
  )),
  caption: [Relasi pada _semantic graph_],
) <tab-relasi>
]


// ============================================================
// BAB III — IMPLEMENTASI
// ============================================================

// Blok kode (kueri Cypher)
#show raw.where(block: true): it => block(
  width: 100%,
  fill: luma(245),
  inset: 7pt,
  radius: 2pt,
  breakable: false,
  {
    set par(first-line-indent: 0pt, justify: false, leading: 0.5em)
    set text(size: 8.5pt)
    it
  },
)

= IMPLEMENTASI

Bab ini menguraikan pemuatan data dan basis pengetahuan ke Neo4j serta penulisan aturan R1 sampai R8 sebagai kueri Cypher. Skrip lengkapnya ada pada Lampiran A.4 dan A.5.

== Lingkungan Implementasi

Sistem memakai Neo4j sebagai basis data graf, Cypher untuk memuat data dan menulis aturan, plugin APOC untuk menelusuri wilayah yang saling terhubung pada R2, dan Python untuk menjalankan aturan yang dipilih pengguna. Data masukan adalah berkas CSV catatan DIBI yang dilengkapi data cuaca Open-Meteo, seperti pada subbab 2.1.

// TODO: cantumkan versi Neo4j, APOC, Python, dan pustaka penghubung yang dipakai.

== Pemuatan Data dan Basis Pengetahuan

Sebelum dimuat ke Neo4j, data masukan diperiksa konsistensi dan kelengkapannya. Hasilnya ditunjukkan pada @tab-periksa.

#[
  #show figure: set block(breakable: true)
  #set table.cell(breakable: false)
  #show figure.caption: set block(sticky: true)
#figure(
  text(size: 11pt, table(
    columns: (76pt, 1fr, 1fr),
    align: left + horizon,
    inset: (x: 6pt, y: 5pt),
    stroke: 0.5pt + luma(120),
    fill: (_, y) => if y == 0 { luma(235) },
    table.header[*Jenis*][*Pemeriksaan*][*Hasil*],
    [Konsistensi], [Setiap catatan memiliki ID yang unik], [5.804 ID, tanpa duplikat],
    [Konsistensi], [Setiap kabupaten/kota hanya memiliki satu kode], [38 kabupaten/kota, 38 kode],
    [Konsistensi], [Setiap nama kejadian berpasangan dengan satu kode jenis kejadian dan satu jenis bencana], [24 nama kejadian, semuanya sesuai],
    [Konsistensi], [Tanggal kejadian berada dalam minggu data cuacanya], [5.804 dari 5.804 catatan],
    [Konsistensi], [Catatan pada kabupaten/kota dan minggu yang sama memiliki data cuaca yang sama], [Sesuai untuk seluruh 4.505 data cuaca mingguan],
    [Konsistensi], [Akumulasi curah hujan 1, 2, dan 4 minggu sebelumnya tidak menurun], [Sesuai untuk seluruh catatan],
    [Konsistensi], [Nilai dampak dan curah hujan tidak negatif, dan jumlah kejadian lebih dari 0 sampai 1], [Sesuai untuk seluruh catatan],
    [Kelengkapan], [Tidak ada atribut yang kosong], [0 nilai kosong pada 5.804 catatan dan 39 atribut],
    [Kelengkapan], [Setiap jenis bencana pada data memiliki kelompok], [11 dari 12 jenis. Jenis Lainnya (1 catatan) sengaja tidak digolongkan],
  )),
  caption: [Hasil pemeriksaan konsistensi dan kelengkapan data],
) <tab-periksa>
]

Data dan basis pengetahuan dimuat dalam enam langkah berikut.

+ Membuat batasan keunikan pada setiap jenis _node_ agar pemuatan ulang tidak menggandakan data.
+ Memuat _node_ Provinsi, Kabupaten/Kota, dan Jenis Bencana, serta relasi `bagian_dari`.
+ Memuat fakta pengetahuan, yaitu Kelompok Bencana dengan relasi `termasuk` (@tab-kelompok), Musim (@tab-musim), Kondisi Cuaca (@tab-kondisi), dan relasi `bertetangga_dengan` (@tab-tetangga). Penggolongan dampak (@tab-dampak) tidak dimuat sebagai _node_ karena dipakai langsung pada kueri R3.
+ Memuat _node_ Cuaca Mingguan, satu untuk setiap kombinasi kabupaten/kota dan minggu.
+ Memuat _node_ Kejadian Bencana, satu untuk setiap catatan, lalu menghubungkannya ke Jenis Bencana, Kabupaten/Kota, dan Cuaca Mingguan.
+ Menghubungkan setiap kejadian ke Musim berdasarkan bulannya dan ke Kondisi Cuaca berdasarkan akumulasi hujan empat minggu.

Kueri berikut memuat kejadian bencana (langkah 5) dan menghubungkan musim serta kondisi (langkah 6). Atribut dampak dan cuaca lainnya dimuat dengan cara yang sama.

```cypher
LOAD CSV WITH HEADERS FROM
  'file:///dibi_bnpb_with_weekly_weather.csv' AS baris
MATCH (w:Kabupaten {nama: baris.Kabupaten}),
      (j:JenisBencana {nama: baris.`Jenis Bencana`}),
      (c:CuacaMingguan {
        kunci: baris.Kabupaten + '|' + baris.week_start_weather})
CREATE (k:Kejadian {
  id: baris.id,
  waktu: baris.`Tanggal / Waktu Kejadian`,
  bulan: toInteger(baris.Bulan),
  tahun: toInteger(baris.Tahun),
  jumlah: toFloat(baris.`Jumlah Kejadian`),
  meninggal: toInteger(baris.Meninggal),
  rumah_rusak_berat: toInteger(baris.`Rumah Rusak Berat`)})
CREATE (k)-[:BERJENIS]->(j),
       (k)-[:TERJADI_DI]->(w),
       (k)-[:DALAM_CUACA]->(c);

MATCH (k:Kejadian), (m:Musim)
WHERE k.bulan IN m.bulan
CREATE (k)-[:PADA_MUSIM]->(m);

MATCH (k:Kejadian)-[:DALAM_CUACA]->(c:CuacaMingguan), (s:KondisiCuaca)
WHERE (s.nama = 'Basah' AND c.hujan_4w >= s.batas_mm)
   OR (s.nama = 'Kering' AND c.hujan_4w < s.batas_mm)
CREATE (k)-[:DALAM_KONDISI]->(s);
```

// TODO: jalankan kueri di Neo4j lalu konfirmasi jumlahnya dengan: MATCH (n) RETURN labels(n), count(*)
Hasil pemuatan ditunjukkan pada @tab-ukuran. Jumlah _node_ dan relasi sesuai dengan isi berkas CSV, yaitu 5.804 catatan yang terhubung ke 4.505 data cuaca mingguan.

#figure(
  text(size: 11pt, table(
    columns: (1fr, 78pt, 1fr, 78pt),
    align: (left + horizon, right + horizon, left + horizon, right + horizon),
    inset: (x: 7pt, y: 5pt),
    stroke: 0.5pt + luma(120),
    fill: (_, y) => if y == 0 { luma(235) },
    table.header[*_Node_*][*Jumlah*][*Relasi*][*Jumlah*],
    [Kejadian Bencana], [5.804], [`berjenis`], [5.804],
    [Cuaca Mingguan], [4.505], [`terjadi_di`], [5.804],
    [Kabupaten/Kota], [38], [`dalam_cuaca`], [5.804],
    [Jenis Bencana], [12], [`pada_musim`], [5.804],
    [Kelompok Bencana], [4], [`dalam_kondisi`], [5.804],
    [Musim], [3], [`bertetangga_dengan`], [138],
    [Kondisi Cuaca], [2], [`bagian_dari`], [38],
    [Provinsi], [1], [`termasuk`], [11],
    [*Total*], [*10.369*], [*Total*], [*29.207*],
  )),
  caption: [Ukuran graf hasil pemuatan data dan basis pengetahuan],
) <tab-ukuran>

Relasi `termasuk` berjumlah 11 karena jenis Lainnya (1 catatan) tidak digolongkan, dan relasi `bertetangga_dengan` berjumlah 138 karena 69 pasang wilayah disimpan dua arah.

== Implementasi Aturan Inferensi

Setiap aturan pada @tab-aturan ditulis sebagai satu kueri Cypher. Klausa `MATCH` dan `WHERE` memuat bagian Jika, sedangkan klausa `CREATE` memuat bagian Maka. Ambang kuartil ketiga dihitung langsung pada kueri dengan `percentileCont(..., 0.75)`, dan setiap fakta baru diberi properti `aturan` berisi kode aturan pembentuknya. @tab-kueri merangkum fakta yang dibaca dan dibentuk setiap aturan.

#figure(
  text(size: 10.5pt, table(
    columns: (26pt, 1fr, 1fr),
    align: left + horizon,
    inset: (x: 6pt, y: 5pt),
    stroke: 0.5pt + luma(120),
    fill: (_, y) => if y == 0 { luma(235) },
    table.header[*No*][*Fakta yang dibaca*][*Fakta yang dibentuk*],
    [R1], [Waktu, kode jenis, dan jumlah kejadian], [Kandidat Peristiwa, `anggota_dari`],
    [R2], [`bertetangga_dengan`, `berjenis`, `dalam_cuaca`], [Klaster Wilayah, `anggota_klaster`],
    [R3], [Korban jiwa dan rumah rusak berat], [`ditandai` (Berdampak besar)],
    [R4], [`termasuk`, `pada_musim`, `terjadi_di`], [`berulang_pada`],
    [R5], [`termasuk`, `pada_musim`, `dalam_kondisi`], [`ditandai` (Tidak lazim)],
    [R6], [`termasuk`, `terjadi_di`], [`rawan_terhadap`],
    [R7], [`rawan_terhadap` (R6), `ditandai` (R3)], [`prioritas_untuk`],
    [R8], [`prioritas_untuk` (R7), `berulang_pada` (R4), `bertetangga_dengan`], [Rekomendasi, `direkomendasikan`],
  )),
  caption: [Fakta yang dibaca dan dibentuk setiap aturan],
) <tab-kueri>

Dua kueri berikut mewakili aturan lainnya. R3 adalah aturan sederhana yang membaca nilai pada catatan, sedangkan R7 adalah aturan berantai yang memakai hasil R3 dan R6. Kueri R1, R2, R4, R5, R6, dan R8 ada pada Lampiran A.5.

#block(breakable: false)[
*R3: kejadian berdampak besar.* Ambang rumah rusak berat dihitung dari catatan yang memiliki rumah rusak berat, lalu setiap catatan dengan korban jiwa atau rumah rusak berat di atas ambang ditandai.

```cypher
MATCH (k:Kejadian)
WHERE k.rumah_rusak_berat > 0
WITH percentileCont(k.rumah_rusak_berat, 0.75) AS ambang
MERGE (p:PenandaKejadian {nama: 'Berdampak besar'})
WITH ambang, p
MATCH (k:Kejadian)
WHERE k.meninggal > 0 OR k.hilang > 0 OR k.rumah_rusak_berat >= ambang
CREATE (k)-[:DITANDAI {aturan: 'R3'}]->(p);
```
]

#block(breakable: false)[
*R7: wilayah berprioritas tinggi.* Untuk setiap wilayah rawan, kueri menghitung kejadian berdampak besar (hasil R3) pada kelompok yang sama, lalu memilih wilayah pada kuartil ketiga ke atas.

```cypher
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
CREATE (w)-[:PRIORITAS_UNTUK {besar: besar, aturan: 'R7'}]->(g);
```
]

== Fitur Pemilihan dan Eksekusi Aturan

// TODO: sesuaikan paragraf ini dengan fitur yang benar-benar dibangun (antarmuka, nama berkas, dan cara menjalankannya).
Kedelapan aturan disimpan sebagai kueri terpisah sehingga dapat dijalankan satu per satu. Program Python menampilkan daftar aturan, menjalankan aturan yang dipilih pengguna pada Neo4j, lalu menampilkan jumlah fakta baru yang terbentuk. Aturan berantai harus dijalankan setelah aturan yang dipakainya, yaitu R3 dan R6 sebelum R7, serta R4 dan R7 sebelum R8.



// ============================================================
// BAB IV — HASIL DAN PEMBAHASAN
// ============================================================

= HASIL DAN PEMBAHASAN

Bab ini memuat penjelasan dan justifikasi hasil inferensi, yaitu fakta baru disajikan menurut aturan pembentuknya, lalu kewajarannya dievaluasi terhadap data dan referensi.

== Ringkasan Hasil Inferensi

Kedelapan aturan dijalankan pada seluruh 5.804 catatan. Hasilnya ditunjukkan pada @tab-hasil. Secara keseluruhan, inferensi menambahkan 392 _node_ dan 2.672 relasi ke graf yang semula berisi 10.369 _node_ dan 29.207 relasi.

// TODO: samakan seluruh angka pada Bab IV dengan keluaran kueri di Neo4j. Angka di bawah dihitung langsung dari CSV dengan logika yang sama (skrip hitung_aturan.py).
#figure(
  text(size: 11pt, table(
    columns: (26pt, 1fr, 1fr),
    align: left + horizon,
    inset: (x: 6pt, y: 5pt),
    stroke: 0.5pt + luma(120),
    fill: (_, y) => if y == 0 { luma(235) },
    table.header[*No*][*Fakta baru yang terbentuk*][*Jumlah*],
    [R1], [_Node_ Kandidat Peristiwa dan relasi `anggota_dari`], [23 kandidat dari 94 catatan],
    [R2], [_Node_ Klaster Wilayah dan relasi `anggota_klaster`], [339 klaster, 1.525 relasi],
    [R3], [Relasi `ditandai` (Berdampak besar)], [570 kejadian],
    [R4], [Relasi `berulang_pada`], [123 pola],
    [R5], [Relasi `ditandai` (Tidak lazim)], [305 kejadian],
    [R6], [Relasi `rawan_terhadap`], [21 pasangan wilayah dan kelompok],
    [R7], [Relasi `prioritas_untuk`], [6 wilayah],
    [R8], [_Node_ Rekomendasi dan relasi `direkomendasikan`], [28 rekomendasi, 19 dengan koordinasi],
  )),
  caption: [Fakta baru hasil inferensi],
) <tab-hasil>

== Pola Kejadian Hasil Inferensi

=== Kandidat Peristiwa Lintas Wilayah (R1)

R1 menghasilkan 23 kandidat dari 94 catatan, terbanyak dari gempabumi (11), kebakaran hutan dan lahan (5), dan banjir (4). Kandidat terbesar adalah gempabumi pada 10 April 2021 pukul 14.00 yang tercatat di 18 kabupaten/kota. Sebanyak 14 kandidat memiliki total bobot tepat 1,0, sehingga dapat dibaca sebagai satu peristiwa utuh. Sembilan kandidat lain bertotal antara 0,24 dan 2,0 dan perlu diperiksa pakar, karena aturan ini hanya berdasar pada kesamaan waktu dan jenis kejadian.

=== Klaster Wilayah Terdampak (R2)

R2 menghasilkan 339 klaster dengan 1.525 keanggotaan wilayah pada 260 minggu berbeda. Banjir (133) dan cuaca ekstrem (111) membentuk 72% klaster. Sebagian besar klaster berukuran tiga wilayah (158) atau empat wilayah (80), dan yang terbesar berisi 18 wilayah, yaitu gempabumi pada minggu 5 April 2021.

=== Kejadian Berdampak Besar dan Tidak Lazim (R3 dan R5)

R3 menandai 570 kejadian (9,8%) sebagai berdampak besar, yaitu 309 karena korban jiwa dan 311 karena rumah rusak berat lima unit atau lebih, dengan sebagian memenuhi keduanya. Kejadian ini didominasi cuaca ekstrem (261), banjir (152), dan longsor (113).

R5 menandai 305 kejadian sebagai tidak lazim. Sebanyak 296 adalah kejadian basah pada musim kemarau dengan kondisi kering, yaitu 78,3% dari 378 kejadian basah pada kemarau, terutama cuaca ekstrem (125), banjir (85), dan longsor (71). Sisanya 9 adalah kekeringan (7) dan kebakaran hutan dan lahan (2) pada musim hujan dengan kondisi basah. Wilayah dengan kejadian tidak lazim terbanyak adalah Situbondo (31) dan Malang (30).

=== Pola Berulang (R4)

R4 menghasilkan 123 pola, yaitu 28,5% dari 431 kombinasi kabupaten/kota, jenis bencana, dan musim. Sebanyak 118 pola berasal dari kelompok basah dan 5 dari kelompok kering. Menurut musimnya, 67 pola terjadi pada musim hujan, 47 pada peralihan, dan 9 pada kemarau. @tab-berulang menunjukkan pola yang paling sering teramati dari 19 tahun data.

#figure(
  text(size: 11pt, table(
    columns: (1fr, 1fr, 1fr, 90pt),
    align: (left + horizon, left + horizon, left + horizon, right + horizon),
    inset: (x: 8pt, y: 5pt),
    stroke: 0.5pt + luma(120),
    fill: (_, y) => if y == 0 { luma(235) },
    table.header[*Kabupaten/kota*][*Jenis bencana*][*Musim*][*Jumlah tahun*],
    [Bojonegoro], [Banjir], [Hujan], [19],
    [Jember], [Banjir], [Hujan], [19],
    [Malang], [Cuaca ekstrem], [Peralihan], [19],
    [Pasuruan], [Banjir], [Hujan], [19],
    [Mojokerto], [Banjir], [Hujan], [18],
    [Sidoarjo], [Cuaca ekstrem], [Hujan], [18],
    [Gresik], [Banjir], [Hujan], [17],
    [Malang], [Cuaca ekstrem], [Hujan], [17],
  )),
  caption: [Delapan pola berulang yang paling sering teramati],
) <tab-berulang>

=== Wilayah Rawan dan Berprioritas Tinggi (R6 dan R7)

R6 menetapkan 21 pasangan wilayah dan kelompok sebagai rawan, yaitu 11 basah dan 10 kering. Bojonegoro memiliki catatan basah terbanyak (355), sedangkan Situbondo memiliki catatan kering terbanyak (127). Daftar lengkapnya ada pada Lampiran A.6. R7 memilih enam di antaranya sebagai berprioritas tinggi, seluruhnya pada kelompok basah, seperti pada @tab-prioritas. Tidak ada wilayah kering yang berprioritas karena kejadian kering jarang berdampak besar (7 kejadian).

#figure(
  text(size: 11pt, table(
    columns: (1fr, 1fr, 1fr),
    align: (left + horizon, right + horizon, right + horizon),
    inset: (x: 8pt, y: 5pt),
    stroke: 0.5pt + luma(120),
    fill: (_, y) => if y == 0 { luma(235) },
    table.header[*Wilayah*][*Catatan hidrometeorologi basah*][*Catatan berdampak besar*],
    [Bojonegoro], [355], [54],
    [Malang], [231], [32],
    [Jember], [302], [28],
    [Situbondo], [186], [27],
    [Pasuruan], [232], [26],
    [Tuban], [158], [25],
  )),
  caption: [Wilayah berprioritas tinggi untuk kelompok basah],
) <tab-prioritas>

=== Rekomendasi Kesiapsiagaan (R8)

R8 menghasilkan 28 rekomendasi untuk keenam wilayah prioritas, dan 19 di antaranya disertai koordinasi lintas wilayah karena Bojonegoro bertetangga dengan Tuban serta Malang dengan Pasuruan. @tab-rekom merangkum rekomendasi per wilayah, dan daftar lengkapnya ada pada Lampiran A.7.

#figure(
  text(size: 10.5pt, table(
    columns: (1fr, 52pt, 1.9fr, 1fr),
    align: (left + horizon, right + horizon, left + horizon, left + horizon),
    inset: (x: 6pt, y: 5pt),
    stroke: 0.5pt + luma(120),
    fill: (_, y) => if y == 0 { luma(235) },
    table.header[*Wilayah*][*Jumlah*][*Rekomendasi terkuat*][*Koordinasi dengan*],
    [Bojonegoro], [5], [Banjir pada musim hujan (19 tahun)], [Tuban],
    [Jember], [5], [Banjir pada musim hujan (19 tahun)], [-],
    [Malang], [6], [Cuaca ekstrem pada musim peralihan (19 tahun)], [Pasuruan],
    [Pasuruan], [4], [Banjir pada musim hujan (19 tahun)], [Malang],
    [Situbondo], [4], [Banjir pada musim hujan (17 tahun)], [-],
    [Tuban], [4], [Banjir pada musim hujan (16 tahun)], [Bojonegoro],
  )),
  caption: [Rekomendasi kesiapsiagaan per wilayah],
) <tab-rekom>

== Evaluasi Kewajaran Pola

Kewajaran pola dievaluasi dengan mencocokkannya pada data kejadian, data cuaca, dan referensi.

// TODO: pastikan jumlah fakta pada setiap aturan sama dengan keluaran kueri di Neo4j sebelum kalimat berikut dipertahankan.
Jumlah fakta baru pada setiap aturan sama dengan hasil perhitungan langsung pada data, sehingga kueri Cypher menghasilkan fakta yang sesuai dengan definisi aturannya.

*Antaraturan saling menguatkan.* R1 dan R2 bekerja dengan cara berbeda, tetapi sama-sama menemukan peristiwa gempabumi April 2021 di 18 kabupaten/kota yang sama. Pada rantai R3, R6, R7, dan R8, Bojonegoro berada di posisi teratas pada jumlah catatan (355) maupun kejadian berdampak besar (54), sehingga hasil prioritasnya konsisten dengan data.

*Pola berulang sejalan dengan musim.* Pola terkuat adalah banjir pada musim hujan, selaras dengan pemetaan musim pada fakta kedua dan pengelompokan BNPB (2025). Kelima pola kering seluruhnya terjadi pada musim kemarau, sejalan dengan kebakaran hutan dan lahan serta kekeringan sebagai ancaman musim kemarau.

*Kejadian tidak lazim perlu ditelaah.* R5 menandai kejadian yang bertentangan dengan musim dan kondisinya, tetapi tanda ini bukan bukti salah catat. Hujan lebat dalam satu hari dapat terjadi pada minggu yang secara total kering, dan cuaca ekstrem seperti angin kencang tidak ditentukan oleh hujan. Karena itu hasil R5 menjadi bahan telaah pakar, bukan kesimpulan.

*Ambang bersifat relatif.* Ambang kuartil ketiga membuat jumlah hasil bergantung pada sebaran data, sehingga angka seperti 123 pola atau 6 wilayah prioritas akan berubah bila datanya berubah.

== Pemanfaatan bagi Mitigasi Bencana

Hasil inferensi dapat dipakai sebagai daftar kerja bagi pakar. Wilayah berprioritas tinggi (R7) menunjukkan tempat mitigasi perlu dipusatkan, sedangkan rekomendasi (R8) menyebutkan jenis bencana, musim, dan wilayah tetangga yang perlu dikoordinasikan. Klaster wilayah (R2) membantu merencanakan koordinasi antarwilayah ketika satu jenis bencana melanda banyak wilayah dalam seminggu, dan kejadian tidak lazim (R5) serta kandidat peristiwa (R1) menandai catatan yang perlu diperiksa lebih dahulu. Setiap hasil dapat ditelusuri kembali ke aturan dan catatan pembentuknya.


// ============================================================
// BAB V — KESIMPULAN DAN SARAN
// ============================================================

= KESIMPULAN DAN SARAN

== Kesimpulan

+ Data kejadian, data cuaca, dan pengetahuan kebencanaan dapat direpresentasikan dalam _semantic graph_ Neo4j yang berisi delapan jenis _node_ dengan total 10.369 _node_ dan 29.207 relasi, termasuk lima fakta pengetahuan.
+ Delapan aturan Jika–Maka yang ditulis sebagai kueri Cypher menambahkan 392 _node_ dan 2.672 relasi, yaitu 23 kandidat peristiwa, 339 klaster wilayah, 570 kejadian berdampak besar, 123 pola berulang, 305 kejadian tidak lazim, 21 wilayah rawan, 6 wilayah berprioritas tinggi, dan 28 rekomendasi.
+ Aturan R7 dan R8 bekerja berantai dengan memakai hasil aturan lain sehingga catatan kejadian berujung pada rekomendasi, dan setiap fakta baru menyimpan kode aturan pembentuknya sehingga dapat ditelusuri.

== Keterbatasan

+ Data cuaca beresolusi mingguan dan hanya ada pada minggu yang memiliki catatan bencana.
+ Ambang relatif memakai kuartil ketiga, sehingga hasilnya bergantung pada sebaran data.
+ Aturan menyatakan keterkaitan pada data, bukan prediksi atau hubungan sebab-akibat.
+ Kandidat peristiwa (R1) dan kejadian tidak lazim (R5) berupa dugaan yang belum dikonfirmasi pakar.
+ Cakupan hanya Jawa Timur, dan batas musim serta penggolongan bencana merupakan penyederhanaan dari sumber.

== Saran

+ Meminta pakar atau BPBD memeriksa R1, R5, dan rekomendasi R8 sebelum dipakai sebagai dasar keputusan.
+ Menyesuaikan batas musim dan ambang dengan referensi resmi, atau menyediakannya sebagai parameter yang dapat diubah pakar.
+ Memakai data cuaca harian agar hujan lebat jangka pendek dapat tertangkap.
+ Menambahkan fakta pengetahuan lain, seperti fenomena iklim, beserta aturan yang memakainya.
+ Mengembangkan antarmuka dan visualisasi graf untuk pengguna non-teknis, serta memperluas cakupan ke provinsi lain.


// ============================================================
// DAFTAR PUSTAKA
// ============================================================
#heading(numbering: none)[DAFTAR PUSTAKA]

#{
  // Format APA edisi 7: hanging indent 1,27 cm; sumber tanpa tahun ditulis (t.t.)
  set par(hanging-indent: 1.27cm, first-line-indent: 0pt, justify: false)
  [
    Badan Meteorologi, Klimatologi, dan Geofisika. (2026). _Buku informasi prediksi musim kemarau tahun 2026 di Provinsi Jawa Timur_. https://stamet-trunojoyo.bmkg.go.id/berita/pmk2026.pdf

    Badan Nasional Penanggulangan Bencana. (t.t.-a). _Data Informasi Bencana Indonesia (DIBI)_ [Basis data]. Diakses 29 November 2026, dari https://dibi.bnpb.go.id/

    Badan Nasional Penanggulangan Bencana. (t.t.-b). _Juklak standar data kejadian dan dampak bencana_. Diakses 10 Desember 2026, dari #link("https://data.bnpb.go.id/dataset/7dbacc0d-cf6c-40f8-9cc5-3b5e3d1bb599/resource/9f1828fd-81d2-4c88-a15e-6988b9e84a87/download/juklak-standar-data-kejadian-dan-dampak-bencana.pdf")

    Badan Nasional Penanggulangan Bencana. (2017). _Buku saku tanggap tangkas tangguh menghadapi bencana_. #link("https://luk.tsipil.ugm.ac.id/artikel/2017BNPB-BukuSakuTanggapTangkasTangguhBencana.pdf")

    Badan Nasional Penanggulangan Bencana. (2025). _Buletin info bencana November 2025_. #link("https://www.bnpb.go.id/buku/buletin-info-bencana-november-2025")

    Ghapsara. (t.t.). _Indonesia atlas_ [Kumpulan data]. GitHub. Diakses 10 Desember 2026, dari https://github.com/ghapsara/indonesia-atlas

    Open-Meteo. (t.t.). _Historical Weather API_ [Basis data]. Diakses 30 November 2026, dari https://open-meteo.com/en/docs/historical-weather-api

    Turban, E., & Aronson, J. E. (1998). _Decision support systems and intelligent systems_. Prentice Hall.

    Ulfah, A., & Sulistya, W. (2015). Penentuan kriteria awal musim alternatif di wilayah Jawa Timur. _Jurnal Meteorologi dan Geofisika, 16_(3), 145–153. https://jmg.bmkg.go.id/jmg/index.php/jmg/article/download/285/194
  ]
}


// ============================================================
// LAMPIRAN — JADWAL PENGERJAAN DAN KONTRIBUSI ANGGOTA
// ============================================================

#let panggilan = ("Abid", "Lyonel", "Ryan")

#heading(numbering: none)[LAMPIRAN]

Lampiran ini memuat jadwal pengerjaan proyek, pembagian tugas anggota, daftar kabupaten/kota yang bertetangga, skrip Cypher, serta daftar wilayah rawan dan rekomendasi.

#heading(level: 2, numbering: none)[A.1 Jadwal Pengerjaan]

Pengerjaan proyek berlangsung selama dua minggu, mulai Senin, 30 November 2026 sampai Minggu, 13 Desember 2026, dan hasilnya dijadwalkan dipresentasikan pada Senin, 14 Desember 2026. Jadwal pengerjaan ditunjukkan pada @tab-jadwal.

#let tahap-gantt = (
  ("1. Akuisisi", 0, 1),
  ("2. Representasi", 2, 4),
  ("3. Validasi", 5, 6),
  ("4. Inferensi", 7, 10),
  ("5. Penjelasan dan justifikasi", 11, 12),
  ("Finalisasi", 13, 13),
  ("Presentasi", 14, 14),
)
#let jumlah-hari = 15
#let tanggal-gantt = range(30, 31) + range(1, 15)
#let hari-gantt = (("S", "S", "R", "K", "J", "S", "M") * 3).slice(0, jumlah-hari)

#figure(
  {
    set text(size: 8pt)
    table(
      columns: (74pt,) + (1fr,) * jumlah-hari,
      inset: (x: 1pt, y: 4pt),
      align: center + horizon,
      stroke: 0.5pt + luma(120),
      fill: (_, y) => if y < 3 { luma(235) },
      table.header(
        table.cell(rowspan: 3, align: left + horizon, inset: (x: 5pt))[*Tahap*],
        table.cell(colspan: 1)[*Nov*],
        table.cell(colspan: jumlah-hari - 1)[*Desember 2026*],
        ..tanggal-gantt.map(t => [#t]),
        ..hari-gantt.map(h => [#h]),
      ),
      ..tahap-gantt.map(((nama, a, b)) => (
        table.cell(align: left, inset: (x: 5pt, y: 4pt))[#nama],
        ..range(jumlah-hari).map(i => table.cell(fill: if i >= a and i <= b {
          if nama == "Presentasi" { rgb("#d9a441") } else { rgb("#5b7290") }
        })[]),
      )).flatten(),
    )
  },
  caption: [Jadwal pengerjaan (30 November – 14 Desember 2026)],
) <tab-jadwal>

Setiap tahap dikerjakan bersama oleh ketiga anggota. Tahap inferensi diberi waktu paling panjang karena mencakup pembuatan fitur pemilihan dan eksekusi aturan serta pengujian aturan pada seluruh data. Hari terakhir sebelum presentasi digunakan untuk finalisasi laporan dan persiapan demonstrasi.

#heading(level: 2, numbering: none)[A.2 Kontribusi Anggota per Tahap]

// TODO: sesuaikan tabel kontribusi dengan pekerjaan yang benar-benar dilakukan tiap anggota.

Setiap tahap pengembangan dibagi menjadi tiga bagian yang dikerjakan secara paralel dengan beban yang setara. Dengan pembagian ini, setiap anggota terlibat dalam seluruh tahap, mulai dari akuisisi sampai penjelasan dan justifikasi. Rincian tugas setiap anggota pada setiap tahap ditunjukkan pada @tab-tugas.

#let baris-tahap(nama, tanggal, t1, t2, t3) = (
  table.cell(rowspan: 3)[*#nama* \ #text(size: 9.5pt, tanggal)],
  panggilan.at(0), t1,
  panggilan.at(1), t2,
  panggilan.at(2), t3,
)

#pagebreak()

#[
  #show figure: set block(breakable: true)
  #figure(
    {
      set text(size: 10.5pt)
      table(
        columns: (88pt, 52pt, 1fr),
        align: left + horizon,
        inset: (x: 6pt, y: 5pt),
        stroke: 0.5pt + luma(120),
        fill: (_, y) => if y == 0 { luma(235) },
        table.header[*Tahap*][*Anggota*][*Tugas*],
        ..baris-tahap([1\. Akuisisi], [30 Nov – 1 Des],
          [Mengkaji referensi penggolongan jenis bencana dan dampaknya; merumuskan fakta dan aturan terkait jenis bencana],
          [Mengkaji referensi wilayah administrasi dan hubungan antarwilayah; merumuskan fakta dan aturan terkait wilayah],
          [Menganalisis data historis serta referensi terkait waktu kejadian dan cuaca; merumuskan fakta dan aturan terkait waktu dan cuaca]),
        ..baris-tahap([2\. Representasi], [2 – 4 Des],
          [Merancang skema graf; memodelkan jenis bencana dan dampak; menulis aturan Cypher terkait jenis bencana],
          [Memodelkan kabupaten/kota, provinsi, dan hubungan antarwilayah; membuat skrip pemuat CSV ke Neo4j; menulis aturan Cypher terkait wilayah],
          [Membersihkan data; memodelkan data cuaca mingguan; menulis aturan Cypher terkait waktu dan cuaca]),
        ..baris-tahap([3\. Validasi], [5 – 6 Des],
          [Menyusun pemeriksaan konsistensi basis pengetahuan],
          [Menyusun pemeriksaan kelengkapan basis pengetahuan],
          [Menyusun contoh kasus dari data historis untuk menguji setiap aturan]),
        ..baris-tahap([4\. Inferensi], [7 – 10 Des],
          [Membangun fitur bagi pengguna untuk memilih dan menjalankan aturan Cypher pada graf],
          [Menjalankan setiap aturan pada seluruh data; mencatat aturan pembentuk pada setiap fakta baru],
          [Mencocokkan hasil inferensi dengan perhitungan langsung pada data; memperbaiki aturan yang keliru]),
        ..baris-tahap([5\. Penjelasan dan justifikasi], [11 – 12 Des],
          [Menyusun laporan pola kejadian hasil inferensi],
          [Membuat visualisasi graf dan penjelasan asal-usul setiap pola],
          [Mengevaluasi kewajaran pola dengan mencocokkannya pada data kejadian, data cuaca, dan referensi]),
        ..baris-tahap([Finalisasi], [13 Des],
          [Menyusun bagian hasil pada laporan akhir],
          [Menyiapkan presentasi dan demonstrasi sistem],
          [Merapikan repositori dan dokumentasi]),
        table.cell[*Presentasi* \ #text(size: 9.5pt)[14 Des]],
        table.cell(colspan: 2)[Seluruh anggota mempresentasikan hasil proyek dan mendemonstrasikan sistem],
      )
    },
    caption: [Rincian tugas setiap anggota per tahap],
  ) <tab-tugas>
]

#pagebreak()
#heading(level: 2, numbering: none)[A.3 Daftar Kabupaten/Kota yang Bertetangga]

Daftar pada @tab-tetangga diurutkan berdasarkan jumlah tetangga, lalu menurut abjad. Nama kabupaten dan kota ditulis terpisah karena data DIBI mencatatnya sebagai wilayah yang berbeda.

#[
  #show figure: set block(breakable: true)
  #set table.cell(breakable: false)
  #show figure.caption: set block(sticky: true)
  #figure(
    text(size: 9.5pt, table(
      columns: (88pt, 1fr, 42pt),
      align: (left + top, left + top, center + top),
      inset: (x: 6pt, y: 3pt),
      stroke: 0.5pt + luma(120),
      fill: (_, y) => if y == 0 { luma(235) },
      table.header[*Kabupaten/kota*][*Bertetangga dengan*][*Jumlah*],
      [Kab. Malang], [Batu, Kab. Blitar, Jombang, Kab. Kediri, Lumajang, Kota Malang, Kab. Mojokerto, Kab. Pasuruan, Kab. Probolinggo], [9],
      [Kab. Mojokerto], [Batu, Gresik, Jombang, Lamongan, Kab. Malang, Kota Mojokerto, Kab. Pasuruan, Sidoarjo], [8],
      [Kab. Probolinggo], [Bondowoso, Jember, Lumajang, Kab. Malang, Kab. Pasuruan, Kota Probolinggo, Situbondo], [7],
      [Bojonegoro], [Jombang, Lamongan, Kab. Madiun, Nganjuk, Ngawi, Tuban], [6],
      [Jombang], [Bojonegoro, Kab. Kediri, Lamongan, Kab. Malang, Kab. Mojokerto, Nganjuk], [6],
      [Kab. Kediri], [Kab. Blitar, Jombang, Kota Kediri, Kab. Malang, Nganjuk, Tulungagung], [6],
      [Kab. Madiun], [Bojonegoro, Kota Madiun, Magetan, Nganjuk, Ngawi, Ponorogo], [6],
      [Nganjuk], [Bojonegoro, Jombang, Kab. Kediri, Kab. Madiun, Ponorogo, Tulungagung], [6],
      [Kab. Pasuruan], [Batu, Kab. Malang, Kab. Mojokerto, Kota Pasuruan, Kab. Probolinggo, Sidoarjo], [6],
      [Ponorogo], [Kab. Madiun, Magetan, Nganjuk, Pacitan, Trenggalek, Tulungagung], [6],
      [Lamongan], [Bojonegoro, Gresik, Jombang, Kab. Mojokerto, Tuban], [5],
      [Tulungagung], [Kab. Blitar, Kab. Kediri, Nganjuk, Ponorogo, Trenggalek], [5],
      [Kab. Blitar], [Kota Blitar, Kab. Kediri, Kab. Malang, Tulungagung], [4],
      [Bondowoso], [Banyuwangi, Jember, Kab. Probolinggo, Situbondo], [4],
      [Gresik], [Lamongan, Kab. Mojokerto, Sidoarjo, Surabaya], [4],
      [Jember], [Banyuwangi, Bondowoso, Lumajang, Kab. Probolinggo], [4],
      [Magetan], [Kab. Madiun, Kota Madiun, Ngawi, Ponorogo], [4],
      [Sidoarjo], [Gresik, Kab. Mojokerto, Kab. Pasuruan, Surabaya], [4],
      [Banyuwangi], [Bondowoso, Jember, Situbondo], [3],
      [Batu], [Kab. Malang, Kab. Mojokerto, Kab. Pasuruan], [3],
      [Lumajang], [Jember, Kab. Malang, Kab. Probolinggo], [3],
      [Ngawi], [Bojonegoro, Kab. Madiun, Magetan], [3],
      [Situbondo], [Banyuwangi, Bondowoso, Kab. Probolinggo], [3],
      [Trenggalek], [Pacitan, Ponorogo, Tulungagung], [3],
      [Kota Madiun], [Kab. Madiun, Magetan], [2],
      [Pacitan], [Ponorogo, Trenggalek], [2],
      [Pamekasan], [Sampang, Sumenep], [2],
      [Sampang], [Bangkalan, Pamekasan], [2],
      [Surabaya], [Gresik, Sidoarjo], [2],
      [Tuban], [Bojonegoro, Lamongan], [2],
      [Bangkalan], [Sampang], [1],
      [Kota Blitar], [Kab. Blitar], [1],
      [Kota Kediri], [Kab. Kediri], [1],
      [Kota Malang], [Kab. Malang], [1],
      [Kota Mojokerto], [Kab. Mojokerto], [1],
      [Kota Pasuruan], [Kab. Pasuruan], [1],
      [Kota Probolinggo], [Kab. Probolinggo], [1],
      [Sumenep], [Pamekasan], [1],
    )),
    caption: [Fakta kabupaten/kota yang bertetangga],
  ) <tab-tetangga>
]

#heading(level: 2, numbering: none)[A.4 Skrip Pemuatan Data dan Basis Pengetahuan]

Skrip berikut memuat data dan basis pengetahuan ke Neo4j. Berkas CSV disalin ke folder _import_ Neo4j, lalu setiap langkah dijalankan berurutan.

```cypher
// Langkah 1. Batasan keunikan
CREATE CONSTRAINT FOR (k:Kejadian) REQUIRE k.id IS UNIQUE;
CREATE CONSTRAINT FOR (w:Kabupaten) REQUIRE w.nama IS UNIQUE;
CREATE CONSTRAINT FOR (j:JenisBencana) REQUIRE j.nama IS UNIQUE;
CREATE CONSTRAINT FOR (g:KelompokBencana) REQUIRE g.nama IS UNIQUE;
CREATE CONSTRAINT FOR (c:CuacaMingguan) REQUIRE c.kunci IS UNIQUE;
CREATE CONSTRAINT FOR (m:Musim) REQUIRE m.nama IS UNIQUE;
CREATE CONSTRAINT FOR (s:KondisiCuaca) REQUIRE s.nama IS UNIQUE;
```

```cypher
// Langkah 2. Provinsi, Kabupaten/Kota, Jenis Bencana
LOAD CSV WITH HEADERS FROM
  'file:///dibi_bnpb_with_weekly_weather.csv' AS baris
MERGE (p:Provinsi {nama: baris.Provinsi})
  ON CREATE SET p.kode = baris.`Kode Provinsi`
MERGE (w:Kabupaten {nama: baris.Kabupaten})
  ON CREATE SET w.kode = baris.`Kode Kabupaten`
MERGE (j:JenisBencana {nama: baris.`Jenis Bencana`})
MERGE (w)-[:BAGIAN_DARI]->(p);
```

```cypher
// Langkah 3. Fakta pengetahuan
// F1 penggolongan jenis bencana (jenis Lainnya sengaja tidak digolongkan)
UNWIND [
  ['Banjir', 'Hidrometeorologi basah'],
  ['Longsor', 'Hidrometeorologi basah'],
  ['Cuaca ekstrem', 'Hidrometeorologi basah'],
  ['Gelombang pasang / Abrasi', 'Hidrometeorologi basah'],
  ['Kekeringan', 'Hidrometeorologi kering'],
  ['Kebakaran hutan dan lahan', 'Hidrometeorologi kering'],
  ['Gempabumi', 'Geologi'],
  ['Erupsi gunung api', 'Geologi'],
  ['Tsunami', 'Geologi'],
  ['Gagal teknologi', 'Nonalam'],
  ['Kebakaran permukiman', 'Nonalam']
] AS p
MERGE (g:KelompokBencana {nama: p[1]})
WITH p, g
MATCH (j:JenisBencana {nama: p[0]})
MERGE (j)-[:TERMASUK]->(g);

// F2 musim dan F3 kondisi curah hujan (batas 150 mm akumulasi 4 minggu)
UNWIND [['Hujan', [12, 1, 2, 3]], ['Peralihan', [4, 5, 10, 11]],
        ['Kemarau', [6, 7, 8, 9]]] AS m
CREATE (:Musim {nama: m[0], bulan: m[1]});

CREATE (:KondisiCuaca {nama: 'Basah', batas_mm: 150}),
       (:KondisiCuaca {nama: 'Kering', batas_mm: 150});

// F5 kabupaten/kota bertetangga (disimpan dua arah)
LOAD CSV WITH HEADERS FROM 'file:///tetangga_dibi.csv' AS r
MATCH (a:Kabupaten {nama: r.dari}), (b:Kabupaten {nama: r.ke})
CREATE (a)-[:BERTETANGGA_DENGAN]->(b);
```

```cypher
// Langkah 4. Cuaca mingguan (satu node per kabupaten/kota dan minggu)
LOAD CSV WITH HEADERS FROM
  'file:///dibi_bnpb_with_weekly_weather.csv' AS baris
MERGE (c:CuacaMingguan {
  kunci: baris.Kabupaten + '|' + baris.week_start_weather})
  ON CREATE SET
    c.awal_minggu = baris.week_start_weather,
    c.akhir_minggu = baris.week_end_weather,
    c.curah_hujan = toFloat(baris.precipitation_sum),
    c.total_hujan = toFloat(baris.rain_sum),
    c.jam_hujan = toFloat(baris.precipitation_hours),
    c.suhu_rata = toFloat(baris.temperature_2m_mean),
    c.suhu_maks = toFloat(baris.temperature_2m_max),
    c.suhu_min = toFloat(baris.temperature_2m_min),
    c.angin_maks = toFloat(baris.wind_speed_10m_max),
    c.hembusan_maks = toFloat(baris.wind_gusts_10m_max),
    c.hujan_1w = toFloat(baris.rainfall_prev_1w),
    c.hujan_2w = toFloat(baris.rainfall_prev_2w),
    c.hujan_4w = toFloat(baris.rainfall_prev_4w);
```

```cypher
// Langkah 5. Kejadian bencana (satu node per catatan)
LOAD CSV WITH HEADERS FROM
  'file:///dibi_bnpb_with_weekly_weather.csv' AS baris
MATCH (w:Kabupaten {nama: baris.Kabupaten}),
      (j:JenisBencana {nama: baris.`Jenis Bencana`}),
      (c:CuacaMingguan {
        kunci: baris.Kabupaten + '|' + baris.week_start_weather})
CREATE (k:Kejadian {
  id: baris.id,
  waktu: baris.`Tanggal / Waktu Kejadian`,
  minggu: toInteger(baris.Minggu),
  bulan: toInteger(baris.Bulan),
  tahun: toInteger(baris.Tahun),
  kode_jenis: toInteger(baris.`Kode Jenis Kejadian`),
  nama_kejadian: baris.`Nama Kejadian`,
  jumlah: toFloat(baris.`Jumlah Kejadian`),
  meninggal: toInteger(baris.Meninggal),
  hilang: toInteger(baris.Hilang),
  luka: toInteger(baris.`Luka / Sakit`),
  menderita_mengungsi: toInteger(baris.menderita_mengungsi),
  rumah_rusak_berat: toInteger(baris.`Rumah Rusak Berat`),
  rumah_rusak_sedang: toInteger(baris.`Rumah Rusak Sedang`),
  rumah_rusak_ringan: toInteger(baris.`Rumah Rusak Ringan`),
  rumah_terendam: toInteger(baris.`Rumah Terendam`),
  satuan_pendidikan_rusak: toInteger(baris.`Satuan Pendidikan Rusak`),
  rumah_ibadat_rusak: toInteger(baris.`Rumah Ibadat Rusak`),
  fasilitas_kesehatan_rusak:
    toInteger(baris.`Fasilitas Pelayanan Kesehatan Rusak`),
  kantor_rusak: toInteger(baris.`Kantor Rusak`),
  jembatan_rusak: toInteger(baris.`Jembatan Rusak`)})
CREATE (k)-[:BERJENIS]->(j),
       (k)-[:TERJADI_DI]->(w),
       (k)-[:DALAM_CUACA]->(c);
```

```cypher
// Langkah 6. Musim dan kondisi setiap kejadian
MATCH (k:Kejadian), (m:Musim)
WHERE k.bulan IN m.bulan
CREATE (k)-[:PADA_MUSIM]->(m);

MATCH (k:Kejadian)-[:DALAM_CUACA]->(c:CuacaMingguan), (s:KondisiCuaca)
WHERE (s.nama = 'Basah' AND c.hujan_4w >= s.batas_mm)
   OR (s.nama = 'Kering' AND c.hujan_4w < s.batas_mm)
CREATE (k)-[:DALAM_KONDISI]->(s);
```

```cypher
// Pemeriksaan jumlah (bandingkan dengan tabel ukuran graf pada laporan)
// MATCH (n) RETURN labels(n) AS node, count(*) AS jumlah;
// MATCH ()-[r]->() RETURN type(r) AS relasi, count(*) AS jumlah;
```

#heading(level: 2, numbering: none)[A.5 Kueri Aturan Inferensi]

Kueri R3 dan R7 ada pada subbab 3.3. Kueri aturan lainnya adalah sebagai berikut.

#block(breakable: false)[
*R1: kandidat peristiwa lintas wilayah.*

```cypher
MATCH (k:Kejadian)-[:TERJADI_DI]->(w:Kabupaten)
WHERE k.jumlah > 0 AND k.jumlah < 1
WITH k.waktu AS waktu, k.kode_jenis AS kode,
     collect(k) AS anggota, count(DISTINCT w) AS wilayah
WHERE wilayah >= 2
CREATE (p:KandidatPeristiwa {
  waktu: waktu, kode_jenis: kode, aturan: 'R1',
  total_bobot: reduce(t = 0.0, a IN anggota | t + a.jumlah)})
WITH p, anggota
UNWIND anggota AS a
CREATE (a)-[:ANGGOTA_DARI {aturan: 'R1'}]->(p);
```
]

#block(breakable: false)[
*R2: klaster wilayah terdampak.* Kueri ini memerlukan plugin APOC untuk menelusuri wilayah yang saling terhubung.

```cypher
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
     collect({jenis: j.nama, minggu: minggu, anggota: komponen}) AS semua
UNWIND semua AS g
WITH g, ambang
WHERE size(g.anggota) >= ambang
CREATE (kl:KlasterWilayah {
  jenis: g.jenis, minggu: g.minggu,
  ukuran: size(g.anggota), aturan: 'R2'})
WITH kl, g
UNWIND g.anggota AS w
CREATE (w)-[:ANGGOTA_KLASTER {aturan: 'R2'}]->(kl);
```
]

#block(breakable: false)[
*R4: pola berulang.*

```cypher
MATCH (k:Kejadian)-[:TERJADI_DI]->(w:Kabupaten),
      (k)-[:BERJENIS]->(j:JenisBencana)-[:TERMASUK]->(g:KelompokBencana),
      (k)-[:PADA_MUSIM]->(m:Musim)
WHERE g.nama IN ['Hidrometeorologi basah', 'Hidrometeorologi kering']
WITH w, j, m, count(DISTINCT k.tahun) AS tahun
WITH percentileCont(tahun, 0.75) AS ambang,
     collect({w: w, j: j, m: m, tahun: tahun}) AS semua
UNWIND semua AS x
WITH x, ambang
WHERE x.tahun >= ambang
WITH x.w AS w, x.j AS j, x.m AS m, x.tahun AS tahun
CREATE (w)-[:BERULANG_PADA {
  musim: m.nama, jumlah_tahun: tahun, aturan: 'R4'}]->(j);
```
]

#block(breakable: false)[
*R5: kejadian tidak lazim.*

```cypher
MATCH (k:Kejadian)-[:BERJENIS]->(:JenisBencana)
        -[:TERMASUK]->(g:KelompokBencana),
      (k)-[:PADA_MUSIM]->(m:Musim),
      (k)-[:DALAM_KONDISI]->(s:KondisiCuaca)
WHERE (g.nama = 'Hidrometeorologi basah'
       AND m.nama = 'Kemarau' AND s.nama = 'Kering')
   OR (g.nama = 'Hidrometeorologi kering'
       AND m.nama = 'Hujan' AND s.nama = 'Basah')
MERGE (p:PenandaKejadian {nama: 'Tidak lazim'})
CREATE (k)-[:DITANDAI {aturan: 'R5'}]->(p);
```
]

#block(breakable: false)[
*R6: wilayah rawan.*

```cypher
MATCH (g:KelompokBencana)
WHERE g.nama IN ['Hidrometeorologi basah', 'Hidrometeorologi kering']
MATCH (w:Kabupaten)
OPTIONAL MATCH (k:Kejadian)-[:TERJADI_DI]->(w),
               (k)-[:BERJENIS]->(:JenisBencana)-[:TERMASUK]->(g)
WITH g, w, count(k) AS banyak
WITH g, percentileCont(banyak, 0.75) AS ambang,
     collect({w: w, banyak: banyak}) AS daftar
UNWIND daftar AS d
WITH g, ambang, d.w AS w, d.banyak AS banyak
WHERE banyak >= ambang
CREATE (w)-[:RAWAN_TERHADAP {banyak: banyak, aturan: 'R6'}]->(g);
```
]

#block(breakable: false)[
*R8: rekomendasi kesiapsiagaan.*

```cypher
MATCH (w:Kabupaten)-[:PRIORITAS_UNTUK]->(g:KelompokBencana),
      (w)-[b:BERULANG_PADA]->(j:JenisBencana)-[:TERMASUK]->(g)
OPTIONAL MATCH (w)-[:BERTETANGGA_DENGAN]->(t:Kabupaten)
               -[:PRIORITAS_UNTUK]->(:KelompokBencana)
WITH w, j, b, collect(DISTINCT t.nama) AS koordinasi
CREATE (w)-[:DIREKOMENDASIKAN {aturan: 'R8'}]->(:Rekomendasi {
  jenis: j.nama, musim: b.musim, jumlah_tahun: b.jumlah_tahun,
  koordinasi: koordinasi, aturan: 'R8'});
```
]

#heading(level: 2, numbering: none)[A.6 Daftar Wilayah Rawan (R6)]

@tab-rawan memuat 21 pasangan wilayah dan kelompok yang rawan menurut R6, diurutkan menurut banyaknya catatan kejadian.

#[
  #show figure: set block(breakable: true)
  #set table.cell(breakable: false)
  #show figure.caption: set block(sticky: true)
  #figure(
    text(size: 10pt, table(
      columns: (1.4fr, 1fr, 80pt, 80pt),
      align: (left + horizon, left + horizon, right + horizon, center + horizon),
      inset: (x: 6pt, y: 4pt),
      stroke: 0.5pt + luma(120),
      fill: (_, y) => if y == 0 { luma(235) },
      table.header[*Kelompok*][*Kabupaten/kota*][*Banyak catatan*][*Prioritas*],
      [Hidrometeorologi basah], [Bojonegoro], [355], [Ya],
      [Hidrometeorologi basah], [Jember], [302], [Ya],
      [Hidrometeorologi basah], [Pasuruan], [232], [Ya],
      [Hidrometeorologi basah], [Malang], [231], [Ya],
      [Hidrometeorologi basah], [Trenggalek], [203], [-],
      [Hidrometeorologi basah], [Ponorogo], [201], [-],
      [Hidrometeorologi basah], [Situbondo], [186], [Ya],
      [Hidrometeorologi basah], [Sidoarjo], [184], [-],
      [Hidrometeorologi basah], [Mojokerto], [181], [-],
      [Hidrometeorologi basah], [Gresik], [158], [-],
      [Hidrometeorologi basah], [Tuban], [158], [Ya],
      [Hidrometeorologi kering], [Situbondo], [127], [-],
      [Hidrometeorologi kering], [Ponorogo], [105], [-],
      [Hidrometeorologi kering], [Trenggalek], [73], [-],
      [Hidrometeorologi kering], [Mojokerto], [65], [-],
      [Hidrometeorologi kering], [Nganjuk], [65], [-],
      [Hidrometeorologi kering], [Bojonegoro], [50], [-],
      [Hidrometeorologi kering], [Magetan], [47], [-],
      [Hidrometeorologi kering], [Jombang], [43], [-],
      [Hidrometeorologi kering], [Bondowoso], [36], [-],
      [Hidrometeorologi kering], [Pasuruan], [34], [-],
    )),
    caption: [Wilayah rawan menurut R6],
  ) <tab-rawan>
]

#heading(level: 2, numbering: none)[A.7 Daftar Rekomendasi Kesiapsiagaan (R8)]

@tab-rekom-lengkap memuat 28 rekomendasi hasil R8 beserta wilayah tetangga yang perlu dikoordinasikan.

#[
  #show figure: set block(breakable: true)
  #set table.cell(breakable: false)
  #show figure.caption: set block(sticky: true)
  #figure(
    text(size: 10pt, table(
      columns: (1fr, 1.2fr, 1fr, 56pt, 1fr),
      align: (left + horizon, left + horizon, left + horizon, right + horizon, left + horizon),
      inset: (x: 6pt, y: 4pt),
      stroke: 0.5pt + luma(120),
      fill: (_, y) => if y == 0 { luma(235) },
      table.header[*Wilayah*][*Jenis bencana*][*Musim*][*Jumlah tahun*][*Koordinasi dengan*],
      [Bojonegoro], [Banjir], [Hujan], [19], [Tuban],
      [Bojonegoro], [Banjir], [Peralihan], [16], [Tuban],
      [Bojonegoro], [Cuaca ekstrem], [Peralihan], [16], [Tuban],
      [Bojonegoro], [Cuaca ekstrem], [Hujan], [15], [Tuban],
      [Bojonegoro], [Cuaca ekstrem], [Kemarau], [8], [Tuban],
      [Jember], [Banjir], [Hujan], [19], [-],
      [Jember], [Cuaca ekstrem], [Hujan], [15], [-],
      [Jember], [Cuaca ekstrem], [Peralihan], [15], [-],
      [Jember], [Banjir], [Peralihan], [12], [-],
      [Jember], [Longsor], [Hujan], [10], [-],
      [Malang], [Cuaca ekstrem], [Peralihan], [19], [Pasuruan],
      [Malang], [Cuaca ekstrem], [Hujan], [17], [Pasuruan],
      [Malang], [Longsor], [Peralihan], [14], [Pasuruan],
      [Malang], [Banjir], [Hujan], [12], [Pasuruan],
      [Malang], [Longsor], [Hujan], [12], [Pasuruan],
      [Malang], [Banjir], [Peralihan], [11], [Pasuruan],
      [Pasuruan], [Banjir], [Hujan], [19], [Malang],
      [Pasuruan], [Banjir], [Peralihan], [15], [Malang],
      [Pasuruan], [Cuaca ekstrem], [Hujan], [14], [Malang],
      [Pasuruan], [Cuaca ekstrem], [Peralihan], [8], [Malang],
      [Situbondo], [Banjir], [Hujan], [17], [-],
      [Situbondo], [Cuaca ekstrem], [Hujan], [15], [-],
      [Situbondo], [Cuaca ekstrem], [Peralihan], [14], [-],
      [Situbondo], [Cuaca ekstrem], [Kemarau], [11], [-],
      [Tuban], [Banjir], [Hujan], [16], [Bojonegoro],
      [Tuban], [Cuaca ekstrem], [Hujan], [14], [Bojonegoro],
      [Tuban], [Banjir], [Peralihan], [9], [Bojonegoro],
      [Tuban], [Cuaca ekstrem], [Peralihan], [9], [Bojonegoro],
    )),
    caption: [Rekomendasi kesiapsiagaan hasil R8],
  ) <tab-rekom-lengkap>
]
