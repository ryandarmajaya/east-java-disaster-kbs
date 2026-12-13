import { Fragment, useCallback, useEffect, useMemo, useRef, useState } from 'react'
import { api, angka, kunci, kunciNama, nm, unduhCsv } from '../api.js'
import { Angka, Cap, IkonUrut, Konfirmasi, Paging, PesanGalat, RangkaTabel, barisMasuk } from '../components.jsx'
import { NAMA_BULAN, bulanSiaga, siagaTerdekat, teksJarak } from '../seasons.jsx'
import { URUTAN, daftarKata } from './Rules.jsx'

const tgl = (s) => (s ? s.slice(0, 16).replace('T', ' ') : '-')
const daftar = (v) => (Array.isArray(v) && v.length ? v.join(', ') : '-')
const tagMusim = (v) => (v ? <span className={`tag m-${v.toLowerCase()}`}>{v}</span> : '-')
const tagKelompok = (v) => (v ? <span className={`tag k-${v.split(' ').pop().toLowerCase()}`}>{v}</span> : '-')
const tagKondisi = (v) => (v ? <span className={`tag k-${v.toLowerCase()}`}>{v}</span> : '-')

const KOLOM = {
  R1: [
    { kunci: 'waktu', lebar: 176, label: 'Waktu', f: tgl, nowrap: true },
    { kunci: 'jenis', lebar: 180, label: 'Jenis bencana' },
    { kunci: 'jumlah_wilayah', lebar: 100, label: 'Wilayah', angka: true },
    { kunci: 'catatan', lebar: 100, label: 'Catatan', angka: true },
    { kunci: 'total_bobot', lebar: 130, label: 'Total bobot', angka: true },
    { kunci: 'wilayah', label: 'Kabupaten/kota', wilayah: true },
  ],
  R2: [
    { kunci: 'jenis', lebar: 200, label: 'Jenis bencana' },
    { kunci: 'minggu', lebar: 140, label: 'Awal minggu', nowrap: true },
    { kunci: 'ukuran', lebar: 100, label: 'Ukuran', angka: true },
    { kunci: 'wilayah', label: 'Anggota klaster', wilayah: true },
  ],
  R3: [
    { kunci: 'waktu', lebar: 176, label: 'Waktu', f: tgl, nowrap: true },
    { kunci: 'wilayah', lebar: 180, label: 'Wilayah', wilayah: true },
    { kunci: 'jenis', label: 'Jenis bencana' },
    { kunci: 'meninggal', lebar: 110, label: 'Meninggal', angka: true },
    { kunci: 'hilang', lebar: 90, label: 'Hilang', angka: true },
    { kunci: 'rumah_rusak_berat', lebar: 170, label: 'Rumah rusak berat', angka: true },
    { kunci: 'alasan', label: 'Alasan' },
  ],
  R4: [
    { kunci: 'wilayah', label: 'Wilayah', wilayah: true },
    { kunci: 'jenis', label: 'Jenis bencana' },
    { kunci: 'musim', label: 'Musim', f: tagMusim },
    { kunci: 'jumlah_tahun', lebar: 140, label: 'Jumlah tahun', angka: true },
    { kunci: 'kelompok', label: 'Kelompok', f: tagKelompok },
  ],
  R5: [
    { kunci: 'waktu', lebar: 176, label: 'Waktu', f: tgl, nowrap: true },
    { kunci: 'wilayah', label: 'Wilayah', wilayah: true },
    { kunci: 'jenis', label: 'Jenis bencana' },
    { kunci: 'musim', lebar: 150, label: 'Musim', f: tagMusim },
    { kunci: 'kondisi', label: 'Kondisi', f: tagKondisi },
    { kunci: 'hujan_4_minggu_mm', lebar: 190, label: 'Hujan 4 minggu (mm)', angka: true },
  ],
  R6: [
    { kunci: 'kelompok', label: 'Kelompok', f: tagKelompok },
    { kunci: 'wilayah', label: 'Wilayah', wilayah: true },
    { kunci: 'banyak_catatan', lebar: 150, label: 'Banyak catatan', angka: true },
    { kunci: 'prioritas', lebar: 150, label: 'Prioritas (R7)', f: (v) => (v ? <span className="tag prior">Prioritas</span> : '-'), teks: (v) => (v ? 'prioritas' : '') },
  ],
  R7: [
    { kunci: 'wilayah', label: 'Wilayah', wilayah: true },
    { kunci: 'kelompok', label: 'Kelompok', f: tagKelompok },
    { kunci: 'catatan_kelompok', lebar: 200, label: 'Catatan kelompok (R6)', angka: true },
    { kunci: 'catatan_berdampak_besar', lebar: 200, label: 'Berdampak besar (R3)', angka: true },
  ],
  R8: [
    { kunci: 'wilayah', lebar: 180, label: 'Wilayah', wilayah: true },
    { kunci: 'jenis', label: 'Jenis bencana' },
    { kunci: 'musim', label: 'Menjelang musim', f: tagMusim },
    { kunci: 'siaga_dalam', lebar: 260, label: 'Siaga berikutnya', nowrap: true,
      f: (v, b) => <span title={`Bulan siaga: ${b.bulan_siaga.join(' dan ')}`}>{b.bulan_siaga_terdekat} <span className="jarak">{teksJarak(v)}</span></span>,
      teks: (v, b) => b.bulan_siaga.join(' ') },
    { kunci: 'jumlah_tahun', lebar: 170, label: 'Jumlah tahun (R4)', angka: true },
    { kunci: 'koordinasi', label: 'Koordinasi dengan', wilayah: true },
  ],
}

const PENJELASAN = {
  R1: 'Catatan pecahan (jumlah kejadian antara 0 dan 1) dengan waktu dan kode jenis yang sama di dua wilayah atau lebih. Total bobot adalah jumlah nilai pecahan catatan-catatan itu.',
  R2: 'Kabupaten/kota bertetangga yang mencatat jenis bencana yang sama pada minggu yang sama.',
  R3: 'Kejadian dengan korban jiwa atau rumah rusak berat di atas ambang.',
  R4: 'Jenis bencana hidrometeorologi yang tercatat pada musim yang sama di banyak tahun berbeda.',
  R5: 'Kejadian basah pada kemarau yang kering, atau kejadian kering pada musim hujan yang basah (batas 150 mm akumulasi 4 minggu). Perlu ditelaah pakar.',
  R6: 'Wilayah dengan banyak catatan suatu kelompok hidrometeorologi di atas ambang seluruh kabupaten/kota.',
  R7: 'Wilayah rawan (R6) yang catatan berdampak besarnya (R3) di atas ambang wilayah rawan lainnya.',
  R8: 'Wilayah prioritas (R7) dengan pola berulang (R4): kesiapsiagaan disarankan pada bulan siaga, sebulan sebelum musim tersebut dimulai.',
}

const SINGKAT = {
  R1: 'Lintas wilayah', R2: 'Klaster', R3: 'Dampak besar', R4: 'Pola berulang',
  R5: 'Tidak lazim', R6: 'Rawan', R7: 'Prioritas', R8: 'Rekomendasi',
}
const KODE = Object.keys(KOLOM)
const LABEL_SARING = { wilayah: 'wilayah', jenis: 'jenis bencana', musim: 'musim', kelompok: 'kelompok', bulan_siaga: 'bulan siaga' }

const PER_HALAMAN = 25
const BATAS_SATU_HALAMAN = 40

const INGATAN = new Map()
let saringTerpakai = null

function JadwalSiaga({ baris, kini, pilih, onPilih }) {
  const grup = new Map()
  baris.forEach((b) => bulanSiaga(b.musim).forEach((bulan) => {
    if (!grup.has(bulan)) grup.set(bulan, { bulan, dalam: (bulan - kini + 12) % 12, musim: b.musim, baris: [] })
    grup.get(bulan).baris.push(b)
  }))
  const urut = [...grup.values()].sort((a, b) => a.dalam - b.dalam)
  if (!urut.length) return null
  return (
    <section className="jadwal-siaga" aria-label="Jadwal bulan siaga">
      <h3>Jadwal siaga dari bulan ini</h3>
      <ol>
        {urut.map((g) => {
          const wilayah = [...new Set(g.baris.map((b) => b.wilayah))]
          const jenis = [...new Set(g.baris.map((b) => b.jenis))]
          const nama = NAMA_BULAN[g.bulan]
          return (
            <li key={g.bulan}>
              <button aria-pressed={pilih === nama} onClick={() => onPilih(pilih === nama ? '' : nama)}
                className={`m-${g.musim.toLowerCase()}`}>
                <span className="js-bulan"><b>{nama}</b> <span className="jarak">{teksJarak(g.dalam)}</span></span>
                <span className="js-musim">menjelang musim {g.musim.toLowerCase()}</span>
                <span className="js-isi">{g.baris.length} rekomendasi di {wilayah.length} wilayah: {jenis.join(', ').toLowerCase()}</span>
              </button>
            </li>
          )
        })}
      </ol>
    </section>
  )
}

function KendaliAturan({ kode, aturan, sibuk, setSibuk, status, onSelesai, beriTahu, onBukaAturan, onTanda }) {
  const [tanya, setTanya] = useState(null)
  const [log, setLog] = useState([])
  const [isiKunci, setIsiKunci] = useState(kunci.ambil())
  const per = Object.fromEntries(aturan.map((a) => [a.kode, a]))
  const a = per[kode]
  useEffect(() => { setTanya(null) }, [kode])
  useEffect(() => {
    onTanda(tanya?.jenis === 'hapus' ? [tanya.kode, ...tanya.turunan]
      : tanya?.jenis === 'hapusSemua' ? aturan.filter((x) => x.jumlah_hasil > 0).map((x) => x.kode) : [])
  }, [tanya, aturan, onTanda])

  const kurang = (k0) => {
    const hasil = []
    const telusur = (k) => per[k]?.prasyarat.forEach((p) => { telusur(p); if (per[p].jumlah_hasil === 0 && !hasil.includes(p)) hasil.push(p) })
    telusur(k0)
    return hasil
  }
  const turunan = (k0) => {
    const hasil = []
    const telusur = (k) => aturan.filter((x) => x.prasyarat.includes(k)).forEach((x) => { if (!hasil.includes(x.kode)) hasil.push(x.kode); telusur(x.kode) })
    telusur(k0)
    return hasil
  }
  const catat = (judul, hasil = []) =>
    setLog((l) => [{ waktu: new Date().toLocaleTimeString('id-ID', { hour: '2-digit', minute: '2-digit', second: '2-digit' }), judul, hasil }, ...l].slice(0, 30))

  async function aksi(kodeSibuk, fn) {
    setTanya(null)
    setSibuk(kodeSibuk)
    try { await fn() } catch (e) { beriTahu(e.message, 'galat') } finally { setSibuk([]); await onSelesai() }
  }
  const jalankan = (k, denganPrasyarat = false) => {
    const kr = kurang(k)
    if (kr.length && !denganPrasyarat) { setTanya({ jenis: 'prasyarat', kode: k, kurang: kr }); return }
    aksi([...kr, k], async () => {
      const r = await api(`/aturan/${k}/jalankan${kr.length ? '?prasyarat=true' : ''}`, { method: 'POST' })
      const dijalankan = r.dijalankan.map((h) => h.kode)
      catat(`${daftarKata(dijalankan)} dijalankan`, r.dijalankan)
      beriTahu(`${daftarKata(dijalankan)} dijalankan. ${k} menghasilkan ${angka(r.jumlah_hasil[k])} ${per[k].satuan}.`)
    })
  }
  const jalankanUlang = (dihapus) => aksi(dihapus, async () => {
    const r = await api(`/aturan/${dihapus.at(-1)}/jalankan?prasyarat=true`, { method: 'POST' })
    const dijalankan = r.dijalankan.map((h) => h.kode)
    catat(`${daftarKata(dijalankan)} dijalankan ulang`, r.dijalankan)
    beriTahu(`${daftarKata(dijalankan)} dijalankan ulang.`)
  })
  const jalankanSemua = () => aksi(URUTAN, async () => {
    const hasil = []
    for (const k of URUTAN) {
      setSibuk([k])
      const r = await api(`/aturan/${k}/jalankan`, { method: 'POST' })
      hasil.push(...r.dijalankan)
      await onSelesai()
    }
    catat('R1 sampai R8 dijalankan', hasil)
    const baru = hasil.reduce((s, h) => s + h.relasi_baru, 0)
    beriTahu(baru ? `R1 sampai R8 dijalankan, ${angka(baru)} relasi baru tersimpan.` : 'R1 sampai R8 dijalankan. Hasilnya sudah lengkap, tidak ada yang digandakan.')
  })
  const hapus = (k) => aksi([k], async () => {
    const r = await api(`/aturan/${k}/hasil`, { method: 'DELETE' })
    catat(`Hasil ${daftarKata(r.dihapus)} dihapus`)
    beriTahu(`Hasil ${daftarKata(r.dihapus)} dihapus.`, null, { label: 'Jalankan ulang', fn: () => jalankanUlang(r.dihapus) })
  })
  const hapusSemua = () => aksi(URUTAN, async () => {
    await api('/hasil', { method: 'DELETE' })
    catat('Seluruh hasil inferensi dihapus')
    beriTahu('Seluruh hasil R1 sampai R8 dihapus. Data kejadian dan fakta F1–F5 tetap ada.', null, { label: 'Jalankan ulang', fn: jalankanSemua })
  })

  if (!a) return null
  const tr = turunan(kode).filter((k) => per[k].jumlah_hasil > 0)
  return (
    <div className="kendali">
      <div className="kendali-baris">
        <div className="kendali-aturan">
          <button className="utama" disabled={sibuk.length > 0} onClick={() => jalankan(kode)}>
            {sibuk.includes(kode) ? `Menjalankan ${kode}…` : `Jalankan ${kode}`}
          </button>
          <button className="bahaya" disabled={sibuk.length > 0 || a.jumlah_hasil === 0}
            onClick={() => setTanya({ jenis: 'hapus', kode, turunan: tr })}>Hapus hasil {kode}</button>
          <button className="tautan-tombol" onClick={() => onBukaAturan(kode)}>Baca aturan {kode}</button>
        </div>
        <div className="kendali-semua">
          {status?.dikunci && (
            <label className="kunci">
              <span>Kunci akses</span>
              <input type="password" value={isiKunci} placeholder="wajib untuk menjalankan"
                onChange={(e) => { setIsiKunci(e.target.value); kunci.simpan(e.target.value) }} />
            </label>
          )}
          <button disabled={sibuk.length > 0} onClick={jalankanSemua}>Jalankan semua aturan</button>
          <button className="bahaya" disabled={sibuk.length > 0 || aturan.every((x) => x.jumlah_hasil === 0)}
            onClick={() => setTanya({ jenis: 'hapusSemua' })}>Hapus semua hasil</button>
        </div>
      </div>
      {tanya?.jenis === 'prasyarat' && (
        <Konfirmasi teks={`${tanya.kode} memakai hasil ${daftarKata(tanya.kurang)}, yang belum ada di graf.`}
          setuju={`Jalankan ${[...tanya.kurang, tanya.kode].join(', lalu ').replace(/, lalu (?=.*, lalu)/g, ', ')}`}
          onSetuju={() => jalankan(tanya.kode, true)} onBatal={() => setTanya(null)} />
      )}
      {tanya?.jenis === 'hapus' && (
        <Konfirmasi bahaya
          teks={tanya.turunan.length ? `Hapus hasil ${tanya.kode}? ${daftarKata(tanya.turunan)} memakai hasil ini, jadi ikut terhapus. Tab yang terdampak ditandai merah.` : `Hapus hasil ${tanya.kode}?`}
          setuju={`Hapus hasil ${daftarKata([tanya.kode, ...tanya.turunan])}`}
          onSetuju={() => hapus(tanya.kode)} onBatal={() => setTanya(null)} />
      )}
      {tanya?.jenis === 'hapusSemua' && (
        <Konfirmasi bahaya teks="Hapus seluruh hasil R1 sampai R8? Data kejadian dan fakta F1–F5 tidak ikut terhapus."
          setuju="Hapus semua hasil" onSetuju={hapusSemua} onBatal={() => setTanya(null)} />
      )}
      {log.length > 0 && (
        <details className="lipat riwayat">
          <summary>Riwayat eksekusi sesi ini ({log.length})</summary>
          <ol>
            {log.map((l, i) => (
              <li key={i}>
                <div className="riwayat-judul"><span>{l.judul}</span><time>{l.waktu}</time></div>
                {l.hasil.map((h, j) => (
                  <div key={h.kode + j} className="kecil">
                    {h.kode}: {h.node_baru === 0 && h.relasi_baru === 0 ? 'tidak ada fakta baru, hasil sebelumnya sudah lengkap'
                      : `${angka(h.node_baru)} node dan ${angka(h.relasi_baru)} relasi baru`} ({angka(h.detik)} detik)
                  </div>
                ))}
              </li>
            ))}
          </ol>
        </details>
      )}
    </div>
  )
}

export default function HalamanHasil({ kode: kodeMasuk, setKode, saringAwal, status, onBukaAturan, onBerubah, beriTahu }) {
  const kode = KOLOM[kodeMasuk] ? kodeMasuk : 'R8'
  const [dataMentah, setData] = useState(null)
  const data = dataMentah?.kode === kode ? dataMentah : null
  const [galat, setGalat] = useState(null)
  const [cari, setCari] = useState('')
  const [saring, setSaring] = useState({})
  const [halaman, setHalaman] = useState(0)
  const [urut, setUrut] = useState(null)
  const [terbuka, setTerbuka] = useState(null)
  const tabRef = useRef({})
  const kini = new Date().getMonth()
  const [aturan, setAturan] = useState([])
  const [sibuk, setSibuk] = useState([])
  const [terdampak, setTerdampak] = useState([])
  const [versi, setVersi] = useState(0)
  const muatAturan = useCallback(() => api('/aturan').then(setAturan).catch(() => {}), [])
  useEffect(() => { muatAturan() }, [muatAturan])
  const selesai = useCallback(async () => { await muatAturan(); setVersi((v) => v + 1); onBerubah?.() }, [muatAturan, onBerubah])
  const per = Object.fromEntries(aturan.map((a) => [a.kode, a]))
  const maksHasil = Math.max(1, ...aturan.map((a) => a.jumlah_hasil))

  useEffect(() => {
    const ingat = INGATAN.get(kode) || {}
    const dariLuar = saringAwal && saringAwal !== saringTerpakai
    if (dariLuar) saringTerpakai = saringAwal
    setData(null); setGalat(null); setHalaman(0); setTerbuka(null)
    setSaring(dariLuar ? saringAwal : ingat.saring || {})
    setCari(dariLuar ? '' : ingat.cari || '')
    setUrut(ingat.urut ?? (kode === 'R8' ? { kunci: 'siaga_dalam', naik: true } : null))
  }, [kode, saringAwal])
  useEffect(() => {
    let batal = false
    api(`/hasil/${kode}`).then((d) => { if (!batal) setData({ ...d, kode }) }).catch((e) => { if (!batal) setGalat(e) })
    return () => { batal = true }
  }, [kode, saringAwal, versi])

  useEffect(() => { INGATAN.set(kode, { saring, cari, urut }) }, [kode, saring, cari, urut])

  const kolom = KOLOM[kode]
  const baris = useMemo(() => {
    if (!data) return []
    return data.baris.map((b) => {
      if (kode === 'R3') {
        return { ...b, alasan: [b.meninggal + b.hilang > 0 && 'korban jiwa', b.rumah_rusak_berat >= (data.ambang[0]?.nilai ?? Infinity) && 'rumah rusak berat'].filter(Boolean).join(' + ') }
      }
      if (kode === 'R8') {
        const s = siagaTerdekat(b.musim, kini)
        return { ...b, siaga_dalam: s[0].dalam, bulan_siaga_terdekat: NAMA_BULAN[s[0].bulan],
          bulan_siaga: bulanSiaga(b.musim).map((i) => NAMA_BULAN[i]) }
      }
      return b
    })
  }, [data, kode, kini])

  const penyaring = [...['wilayah', 'jenis', 'musim', 'kelompok'].filter((k) => kolom.some((c) => c.kunci === k)), ...(kode === 'R8' ? ['bulan_siaga'] : [])]
  const pilihan = useMemo(() => Object.fromEntries(penyaring.map((k) => [k,
    [...new Set(baris.flatMap((b) => (Array.isArray(b[k]) ? b[k] : [b[k]])))].filter(Boolean)
      .sort((x, y) => (k === 'bulan_siaga' ? NAMA_BULAN.indexOf(x) - NAMA_BULAN.indexOf(y) : nm(x).localeCompare(nm(y))))])),
  [baris, kode])

  const teksBaris = useMemo(() => baris.map((b) => kolom.map((c) => {
    const v = b[c.kunci]
    if (c.wilayah) return (Array.isArray(v) ? v : [v]).map((n) => `${nm(n)} ${n}`).join(' ')
    if (c.teks) return c.teks(v, b)
    if (c.f === tgl) return tgl(v)
    return String(v ?? '')
  }).join(' | ').toLowerCase()), [baris, kolom])

  const adaSaring = !!cari || Object.values(saring).some(Boolean)
  const reset = () => { setCari(''); setSaring({}); setHalaman(0) }

  const tersaring = useMemo(() => {
    const q = cari.trim().toLowerCase()
    const qRapat = kunciNama(q)
    let h = baris.filter((b, i) => penyaring.every((k) => !saring[k] ||
      (Array.isArray(b[k]) ? b[k].includes(saring[k]) : b[k] === saring[k]))
      && (!q || teksBaris[i].includes(q) || teksBaris[i].replace(/\s+/g, '').includes(qRapat)))
    if (urut) {
      h = [...h].sort((a, b) => {
        const x = a[urut.kunci], y = b[urut.kunci]
        const r = typeof x === 'number' ? x - y : String(x ?? '').localeCompare(String(y ?? ''))
        return urut.naik ? r : -r
      })
    }
    return h
  }, [baris, saring, cari, urut, teksBaris])

  const satuHalaman = tersaring.length <= BATAS_SATU_HALAMAN
  const tampil = satuHalaman ? tersaring : tersaring.slice(halaman * PER_HALAMAN, (halaman + 1) * PER_HALAMAN)
  const jumlahHalaman = Math.max(1, Math.ceil(tersaring.length / PER_HALAMAN))

  const isiSel = (b, c) => {
    const v = b[c.kunci]
    if (c.wilayah) {
      const nama = Array.isArray(v) ? v : v ? [v] : []
      if (!nama.length) return '-'
      return nama.map((n, i) => (
        <Fragment key={n}>{i > 0 && ', '}<a className="tautan" href={`#beranda/${encodeURIComponent(n)}`}>{nm(n)}</a></Fragment>
      ))
    }
    return c.f ? c.f(v, b) : c.angka ? angka(v) : v ?? '-'
  }

  const geserTab = (e) => {
    const i = KODE.indexOf(kode)
    const ke = { ArrowRight: i + 1, ArrowLeft: i - 1, Home: 0, End: KODE.length - 1 }[e.key]
    if (ke === undefined) return
    e.preventDefault()
    const k = KODE[(ke + KODE.length) % KODE.length]
    setKode(k)
    tabRef.current[k]?.focus()
  }

  const ubahUrut = (c) => setUrut((u) => ({ kunci: c.kunci, naik: u?.kunci === c.kunci ? !u.naik : !c.angka }))
  const nKoordinasi = kode === 'R8' ? baris.filter((b) => b.koordinasi?.length).length : 0
  const kolomTampil = kolom.length + (kode === 'R1' ? 1 : 0)

  return (
    <div className="masuk">
      <header className="halaman-kepala">
        <h2>Hasil inferensi</h2>
        <p>Hasil setiap aturan yang tersimpan di graf. Jalankan atau hapus hasil aturan di sini; hasil yang dihapus dapat dijalankan ulang kapan saja tanpa menyentuh data kejadian.</p>
      </header>
      <div className="tab-aturan" role="tablist" aria-label="Aturan" onKeyDown={geserTab}>
        <span className="tab-aturan-label" aria-hidden="true">Aturan</span>
        {KODE.map((k) => {
          const n = per[k]?.jumlah_hasil
          return (
            <button key={k} ref={(el) => { tabRef.current[k] = el }} role="tab" aria-selected={k === kode}
              tabIndex={k === kode ? 0 : -1} onClick={() => setKode(k)}
              className={[sibuk.includes(k) ? 'berjalan' : n === 0 ? 'kosong' : '', terdampak.includes(k) ? 'terdampak' : ''].join(' ')}
              aria-label={`${k} ${SINGKAT[k]}${n === undefined ? '' : n > 0 ? `, ${n} hasil` : ', belum dijalankan'}`}>
              <b>{k}</b>
              <span className="ta-nama">{SINGKAT[k]}</span>
              <span className="ta-angka">{sibuk.includes(k) ? 'berjalan' : n === undefined ? '' : n > 0 ? <Angka nilai={n} /> : 'belum ada'}</span>
              <span className="ta-trek" aria-hidden="true"><span style={{ transform: `scaleX(${(n || 0) / maksHasil})` }} /></span>
            </button>
          )
        })}
      </div>
      <KendaliAturan kode={kode} aturan={aturan} sibuk={sibuk} setSibuk={setSibuk} status={status}
        onSelesai={selesai} beriTahu={beriTahu} onBukaAturan={onBukaAturan} onTanda={setTerdampak} />

      <PesanGalat galat={galat} apa={`Hasil ${kode}`} />
      {!data && !galat && <RangkaTabel kolom={kolomTampil} />}

      {data && (
        <div role="tabpanel" aria-label={`Hasil ${kode}`} className="panel-masuk" key={kode}>
          <div className="penjelasan">
            <div>
              <h2><span className="detail-kode">{kode}</span>{data.nama}</h2>
              <p>{PENJELASAN[kode]}</p>
            </div>
            <dl className="angka-kunci">
              <div><dt>Hasil</dt><dd>{angka(data.baris.length)}</dd><dd className="ak-ket">baris tersimpan di graf</dd></div>
              {kode === 'R8' && data.baris.length > 0 && (
                <div><dt>Koordinasi</dt><dd>{angka(nKoordinasi)}</dd><dd className="ak-ket">rekomendasi dengan mitra lintas wilayah</dd></div>
              )}
              {data.ambang.map((a) => (
                <div key={a.nama}><dt>Ambang kuartil ketiga</dt><dd>{angka(a.nilai)}</dd><dd className="ak-ket">{a.nama.charAt(0).toLowerCase() + a.nama.slice(1)}</dd></div>
              ))}
            </dl>
          </div>

          {data.baris.length === 0 ? (
            <div className="kosong-lembar"><Cap jenis="kosong">Belum dijalankan</Cap> <span>{kode} belum punya hasil di graf. Tekan Jalankan {kode} di atas; prasyarat yang belum ada akan ditanyakan lebih dulu.</span></div>
          ) : (
            <>
              {kode === 'R8' && (
                <JadwalSiaga baris={baris} kini={kini} pilih={saring.bulan_siaga}
                  onPilih={(v) => { setSaring((s) => ({ ...s, bulan_siaga: v })); setHalaman(0) }} />
              )}

              <div className="bilah-saring">
                <input type="search" aria-label="Cari pada hasil" placeholder="Cari wilayah, jenis, waktu" value={cari}
                  onChange={(e) => { setCari(e.target.value); setHalaman(0) }} />
                {penyaring.map((k) => (
                  <select key={k} aria-label={`Filter menurut ${LABEL_SARING[k]}`} value={saring[k] || ''}
                    className={saring[k] ? 'aktif' : ''}
                    onChange={(e) => { setSaring((s) => ({ ...s, [k]: e.target.value })); setHalaman(0) }}>
                    <option value="">Semua {LABEL_SARING[k]}</option>
                    {pilihan[k].map((v) => <option key={v} value={v}>{k === 'wilayah' ? nm(v) : v}</option>)}
                  </select>
                ))}
                {adaSaring && <button className="tautan-tombol" onClick={reset}>Reset filter</button>}
                <span className="kecil hitung" aria-live="polite">
                  {adaSaring ? `${angka(tersaring.length)} dari ${angka(baris.length)} baris` : `${angka(baris.length)} baris`}
                </span>
                <button disabled={tersaring.length === 0} onClick={() => unduhCsv(`hasil_${kode}.csv`, kolom, kode === 'R8' ? tersaring.map((b) => ({ ...b, siaga_dalam: b.bulan_siaga.join(' dan ') })) : tersaring)}>Unduh CSV</button>
              </div>

              <div className="tabel-bungkus">
                <table className="tetap">
                  <thead>
                    <tr>
                      {kolom.map((c) => {
                        const aktif = urut?.kunci === c.kunci
                        return (
                          <th key={c.kunci} className={c.angka ? 'kanan' : ''} style={c.lebar ? { width: c.lebar } : undefined}
                            aria-sort={aktif ? (urut.naik ? 'ascending' : 'descending') : 'none'}>
                            <button className="urut" onClick={() => ubahUrut(c)}>
                              {c.label}<IkonUrut arah={aktif ? (urut.naik ? 'naik' : 'turun') : ''} />
                            </button>
                          </th>
                        )
                      })}
                      {kode === 'R1' && <th style={{ width: 64 }}><span className="sr">Catatan asal</span></th>}
                    </tr>
                  </thead>
                  <tbody key={`${kode}-${halaman}-${urut ? urut.kunci + urut.naik : ''}`}>
                    {tampil.length === 0 && (
                      <tr className="kosong">
                        <td colSpan={kolomTampil}>
                          Tidak ada baris yang cocok{cari ? <> dengan “{cari}”</> : ''}.{' '}
                          <button className="tautan-tombol" onClick={reset}>Reset filter</button>
                        </td>
                      </tr>
                    )}
                    {tampil.map((b, i) => {
                      const id = (satuHalaman ? 0 : halaman * PER_HALAMAN) + i
                      const alih = () => setTerbuka(terbuka === id ? null : id)
                      return (
                        <Fragment key={id}>
                          <tr {...barisMasuk(i, kode === 'R1' ? `bisa-buka ${terbuka === id ? 'terbuka' : ''}` : '')}
                            onClick={kode === 'R1' ? (e) => { if (!e.target.closest('button')) alih() } : undefined}>
                            {kolom.map((c) => <td key={c.kunci} className={c.angka ? 'kanan' : c.nowrap ? 'nowrap' : ''}>{isiSel(b, c)}</td>)}
                            {kode === 'R1' && (
                              <td className="kanan">
                                <button className="tombol-rincian" aria-expanded={terbuka === id} onClick={alih}
                                  aria-label={`${terbuka === id ? 'Tutup' : 'Buka'} catatan asal ${b.jenis.toLowerCase()} ${tgl(b.waktu)}`}>
                                  <svg viewBox="0 0 12 12" width="12" height="12" aria-hidden="true"><path d="M2.5 4.5 6 8l3.5-3.5" fill="none" stroke="currentColor" strokeWidth="1.6" strokeLinecap="round" /></svg>
                                </button>
                              </td>
                            )}
                          </tr>
                          {kode === 'R1' && terbuka === id && (
                            <tr className="rinci">
                              <td colSpan={kolomTampil}>
                                <b>Catatan asal:</b>
                                <ul>
                                  {b.anggota.map((a) => <li key={a.id}>{nm(a.wilayah)}, bobot {angka(a.bobot)}, ID <code>{a.id}</code></li>)}
                                </ul>
                              </td>
                            </tr>
                          )}
                        </Fragment>
                      )
                    })}
                  </tbody>
                </table>
              </div>

              {!satuHalaman && (
                <Paging halaman={halaman + 1} jumlah={jumlahHalaman} label={`Halaman hasil ${kode}`}
                  onKe={(h) => { setHalaman(h - 1); setTerbuka(null) }} />
              )}
            </>
          )}
        </div>
      )}
    </div>
  )
}
