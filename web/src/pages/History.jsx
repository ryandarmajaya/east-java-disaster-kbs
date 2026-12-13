import { Fragment, useEffect, useRef, useState } from 'react'
import { angka, api, kodeBps, kueri, nm } from '../api.js'
import { Paging, PesanGalat, RangkaTabel, barisMasuk } from '../components.jsx'

const PER = 25
const tgl = (s) => (s ? s.slice(0, 16).replace('T', ' ') : '-')
const mm = (v) => (v === null || v === undefined ? '-' : `${angka(Math.round(v * 10) / 10)} mm`)
const DAMPAK = [
  ['meninggal', 'Meninggal'], ['hilang', 'Hilang'], ['luka', 'Luka/sakit'], ['menderita_mengungsi', 'Menderita dan mengungsi'],
  ['rumah_rusak_berat', 'Rumah rusak berat'], ['rumah_rusak_sedang', 'Rumah rusak sedang'], ['rumah_rusak_ringan', 'Rumah rusak ringan'],
  ['rumah_terendam', 'Rumah terendam'], ['satuan_pendidikan_rusak', 'Satuan pendidikan rusak'], ['rumah_ibadat_rusak', 'Rumah ibadat rusak'],
  ['fasilitas_kesehatan_rusak', 'Fasilitas kesehatan rusak'], ['kantor_rusak', 'Kantor rusak'], ['jembatan_rusak', 'Jembatan rusak'],
]
const KOSONG = { cari: '', wilayah: '', jenis: '', tahun: '', urut: 'terbaru' }

function Rincian({ b }) {
  const c = b.cuaca || {}
  return (
    <div className="rincian">
      <dl className="rincian-identitas">
        <div><dt>ID catatan</dt><dd><code>{b.id}</code></dd></div>
        <div><dt>Nama kejadian</dt><dd>{b.nama_kejadian || '-'}</dd></div>
        <div><dt>Kode jenis</dt><dd>{b.kode_jenis ?? '-'}</dd></div>
        <div><dt>Jumlah kejadian</dt><dd>{angka(b.jumlah)}</dd></div>
        <div><dt>Kode BPS</dt><dd>{kodeBps(b.kode_wilayah)}</dd></div>
        <div><dt>Minggu ke</dt><dd>{b.minggu ?? '-'}</dd></div>
      </dl>
      <h4>Dampak</h4>
      <dl className="rincian-dampak">
        {DAMPAK.map(([k, label]) => <div key={k} className={b.dampak[k] ? '' : 'nol'}><dt>{label}</dt><dd>{angka(b.dampak[k] || 0)}</dd></div>)}
      </dl>
      <h4>Cuaca minggu {c.awal_minggu || '-'} sampai {c.akhir_minggu || '-'} (Open-Meteo)</h4>
      <dl className="rincian-cuaca">
        <div><dt>Curah hujan</dt><dd>{mm(c.curah_hujan)}</dd></div>
        <div><dt>Jam hujan</dt><dd>{c.jam_hujan == null ? '-' : `${angka(c.jam_hujan)} jam`}</dd></div>
        <div><dt>Hujan 1 minggu sebelum</dt><dd>{mm(c.hujan_1w)}</dd></div>
        <div><dt>Hujan 2 minggu sebelum</dt><dd>{mm(c.hujan_2w)}</dd></div>
        <div><dt>Hujan 4 minggu sebelum</dt><dd>{mm(c.hujan_4w)}</dd></div>
        <div><dt>Suhu rata-rata</dt><dd>{c.suhu_rata == null ? '-' : `${angka(Math.round(c.suhu_rata * 10) / 10)} °C`}</dd></div>
        <div><dt>Suhu min–maks</dt><dd>{c.suhu_min == null ? '-' : `${angka(Math.round(c.suhu_min * 10) / 10)}–${angka(Math.round(c.suhu_maks * 10) / 10)} °C`}</dd></div>
        <div><dt>Angin maks</dt><dd>{c.angin_maks == null ? '-' : `${angka(Math.round(c.angin_maks * 10) / 10)} km/jam`}</dd></div>
        <div><dt>Hembusan maks</dt><dd>{c.hembusan_maks == null ? '-' : `${angka(Math.round(c.hembusan_maks * 10) / 10)} km/jam`}</dd></div>
      </dl>
    </div>
  )
}

export default function HalamanHistoris({ saringAwal, onBukaWilayah }) {
  const [saring, setSaring] = useState(() => (saringAwal ? { ...KOSONG, wilayah: saringAwal.wilayah || '', urut: saringAwal.urut || KOSONG.urut } : KOSONG))
  const [cariKetik, setCariKetik] = useState('')
  const [halaman, setHalaman] = useState(1)
  const [data, setData] = useState(null)
  const [galat, setGalat] = useState(null)
  const [opsi, setOpsi] = useState(null)
  const [wilayah, setWilayah] = useState([])
  const [buka, setBuka] = useState(null)

  useEffect(() => {
    api('/opsi').then(setOpsi).catch(() => {})
    api('/wilayah').then((d) => setWilayah(d.map((x) => x.nama).sort((a, b) => nm(a).localeCompare(nm(b))))).catch(() => {})
  }, [])

  useEffect(() => {
    const t = setTimeout(() => { setSaring((s) => (s.cari === cariKetik ? s : { ...s, cari: cariKetik })); }, 300)
    return () => clearTimeout(t)
  }, [cariKetik])
  useEffect(() => { setHalaman(1); setBuka(null) }, [saring])

  const simpanan = useRef(new Map())
  const [memuat, setMemuat] = useState(false)
  useEffect(() => {
    let batal = false
    const ambil = (h) => {
      const k = kueri({ ...saring, halaman: h, per: PER })
      if (!simpanan.current.has(k)) {
        const janji = api(`/kejadian${k}`)
        simpanan.current.set(k, janji)
        janji.catch(() => simpanan.current.delete(k))
      }
      return simpanan.current.get(k)
    }
    setGalat(null)
    setMemuat(true)
    ambil(halaman)
      .then((d) => {
        if (batal) return
        setData({ ...d, kunci: `${JSON.stringify(saring)}-${halaman}` })
        setMemuat(false)
        const n = Math.ceil(d.total / PER)
        if (halaman < n) ambil(halaman + 1).catch(() => {})
        if (halaman > 1) ambil(halaman - 1).catch(() => {})
      })
      .catch((e) => { if (!batal) { setGalat(e); setMemuat(false) } })
    return () => { batal = true }
  }, [saring, halaman])

  const ubah = (k) => (e) => setSaring((s) => ({ ...s, [k]: e.target.value }))
  const adaSaring = Object.entries(saring).some(([k, v]) => k !== 'urut' && v)
  const reset = () => { setCariKetik(''); setSaring(KOSONG) }
  const jumlahHalaman = data ? Math.max(1, Math.ceil(data.total / PER)) : 1
  const tahun = opsi ? Array.from({ length: opsi.akhir - opsi.awal + 1 }, (_, i) => opsi.akhir - i) : []
  const keHalaman = (h) => { setHalaman(h); setBuka(null) }

  return (
    <div className="historis masuk">
      <header className="halaman-kepala">
        <h2>Data historis</h2>
        <p>
          Seluruh catatan kejadian bencana Jawa Timur dari Data Informasi Bencana Indonesia (DIBI) BNPB, 2008–2026,
          yang diperkaya cuaca mingguan Open-Meteo per kabupaten/kota. Data ditampilkan apa adanya, tanpa penggolongan atau hasil penalaran.
          Klik baris untuk melihat seluruh kolom catatan itu.
        </p>
      </header>

      <section className="lembar">
        <div className="bilah-saring">
          <label className="lebar">
            <span>Cari</span>
            <input type="search" placeholder="Wilayah, jenis, atau tanggal 2021-04" value={cariKetik} onChange={(e) => setCariKetik(e.target.value)} />
          </label>
          <label>
            <span>Kab/kota</span>
            <select value={saring.wilayah} onChange={ubah('wilayah')} className={saring.wilayah ? 'aktif' : ''}>
              <option value="">Semua wilayah</option>
              {wilayah.map((w) => <option key={w} value={w}>{nm(w)}</option>)}
            </select>
          </label>
          <label>
            <span>Jenis</span>
            <select value={saring.jenis} onChange={ubah('jenis')} className={saring.jenis ? 'aktif' : ''}>
              <option value="">Semua jenis</option>
              {(opsi?.jenis || []).map((j) => j.nama).sort().map((j) => <option key={j} value={j}>{j}</option>)}
            </select>
          </label>
          <label>
            <span>Tahun</span>
            <select value={saring.tahun} onChange={ubah('tahun')} className={saring.tahun ? 'aktif' : ''}>
              <option value="">Semua tahun</option>
              {tahun.map((t) => <option key={t} value={t}>{t}</option>)}
            </select>
          </label>
          <label>
            <span>Urutkan</span>
            <select value={saring.urut} onChange={ubah('urut')}>
              <option value="terbaru">Terbaru dulu</option>
              <option value="terlama">Terlama dulu</option>
              <option value="korban">Meninggal dan hilang terbanyak</option>
            </select>
          </label>
          <span className="sr" aria-live="polite">{data ? `${angka(data.total)} catatan${adaSaring ? ' cocok' : ''}` : 'Memuat'}</span>
          {adaSaring && (
            <div className="bilah-saring-kaki">
              <button className="tautan-tombol" onClick={reset}>Hapus filter</button>
            </div>
          )}
        </div>

        <PesanGalat galat={galat} apa="Data historis" />
        {!data && !galat && <RangkaTabel kolom={8} baris={10} />}
        {data && (
          <div className={`tabel-bungkus ${memuat ? 'memuat' : ''}`} aria-busy={memuat}>
            <table className="tabel tetap">
              <thead>
                <tr>
                  <th className="l-waktu">Waktu</th><th>Kab/kota</th><th className="opsi">Jenis bencana</th>
                  <th className="kanan l-104">Meninggal</th><th className="kanan opsi l-80">Hilang</th><th className="kanan opsi l-104">Luka/sakit</th><th className="kanan opsi l-112">Mengungsi</th>
                  <th className="kanan opsi l-160">Rumah rusak berat</th><th className="kanan opsi l-140">Hujan 4 minggu</th><th className="l-64"><span className="sr">Rincian</span></th>
                </tr>
              </thead>
              <tbody key={data.kunci}>
                {data.baris.length === 0 && (
                  <tr className="kosong"><td colSpan={10}>Tidak ada catatan yang cocok. <button className="tautan-tombol" onClick={reset}>Hapus filter</button></td></tr>
                )}
                {data.baris.map((b, i) => {
                  const terbuka = buka === b.id
                  const alih = () => setBuka(terbuka ? null : b.id)
                  return (
                    <Fragment key={b.id}>
                      <tr {...barisMasuk(i, `bisa-buka ${terbuka ? 'terbuka' : ''}`)}
                        onClick={(e) => { if (!e.target.closest('button')) alih() }}>
                        <td className="angka-teks waktu">{tgl(b.waktu).split(' ').map((x, i) => <span key={i}>{x}</span>)}</td>
                        <td>
                          <button className="tautan-tombol" onClick={() => onBukaWilayah(b.wilayah)}>{nm(b.wilayah)}</button>
                          <span className="hanya-hp">{b.jenis}</span>
                        </td>
                        <td className="opsi">{b.jenis}</td>
                        <td className={`kanan ${b.dampak.meninggal > 0 ? 'teks-kritis' : ''}`}>{angka(b.dampak.meninggal || 0)}</td>
                        <td className="opsi kanan">{angka(b.dampak.hilang || 0)}</td>
                        <td className="opsi kanan">{angka(b.dampak.luka)}</td>
                        <td className="opsi kanan">{angka(b.dampak.menderita_mengungsi)}</td>
                        <td className="opsi kanan">{angka(b.dampak.rumah_rusak_berat)}</td>
                        <td className="opsi kanan nowrap">{mm(b.cuaca?.hujan_4w)}</td>
                        <td className="kanan">
                          <button className="tombol-rincian" aria-expanded={terbuka} onClick={alih}
                            aria-label={`${terbuka ? 'Tutup' : 'Buka'} rincian ${b.jenis.toLowerCase()} ${nm(b.wilayah)} ${tgl(b.waktu)}`}>
                            <svg viewBox="0 0 12 12" width="12" height="12" aria-hidden="true"><path d="M2.5 4.5 6 8l3.5-3.5" fill="none" stroke="currentColor" strokeWidth="1.6" strokeLinecap="round" /></svg>
                          </button>
                        </td>
                      </tr>
                      {terbuka && (
                        <tr className="rinci"><td colSpan={10}><Rincian b={b} /></td></tr>
                      )}
                    </Fragment>
                  )
                })}
              </tbody>
            </table>
          </div>
        )}
        {data && data.total > PER && (
          <Paging halaman={halaman} jumlah={jumlahHalaman} onKe={keHalaman} label="Halaman data" />
        )}
      </section>
    </div>
  )
}
