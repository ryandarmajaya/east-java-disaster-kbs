import { useCallback, useEffect, useRef, useState } from 'react'
import { api, angka } from './api.js'
import { PenangkapGalat, Toast } from './components.jsx'
import Sambutan, { sudahDisambut } from './Welcome.jsx'
import HalamanBeranda from './pages/Home.jsx'
import HalamanHistoris from './pages/History.jsx'
import HalamanPengetahuan from './pages/Knowledge.jsx'
import HalamanHasil from './pages/Results.jsx'

const HALAMAN = [
  { id: 'beranda', label: 'Beranda', pendek: 'Beranda' },
  { id: 'data', label: 'Data historis', pendek: 'Data' },
  { id: 'pengetahuan', label: 'Dasar pengetahuan', pendek: 'Pengetahuan' },
  { id: 'hasil', label: 'Hasil inferensi', pendek: 'Hasil' },
]
const KODE = ['R1', 'R2', 'R3', 'R4', 'R5', 'R6', 'R7', 'R8']
const FAKTA = ['F1', 'F2', 'F3', 'F4', 'F5']
const WILAYAH_AWAL = 'Bojonegoro'

function bacaHash() {
  let teks = location.hash.slice(1)
  try { teks = decodeURIComponent(teks) } catch { }
  const [hal, ...sisa] = teks.split('/')
  const arg = sisa.join('/').trim()
  const kode = (s) => (KODE.includes((s || '').toUpperCase()) ? s.toUpperCase() : null)
  if (hal === 'hasil') return { hal, kode: kode(arg) || 'R8' }
  if (hal === 'data') return { hal }
  if (hal === 'aturan') return { hal: 'pengetahuan', bagian: 'aturan', kode: kode(arg) || 'R8' }
  if (hal === 'pengetahuan') {
    const [bagian, x] = [sisa[0], sisa[1]]
    if (bagian === 'aturan') return { hal, bagian, kode: kode(x) || 'R8' }
    return { hal, bagian: 'fakta', fakta: FAKTA.includes((x || '').toUpperCase()) ? x.toUpperCase() : 'F1' }
  }
  if (hal === 'wilayah' || hal === 'beranda') return { hal: 'beranda', wilayah: arg || null }
  return { hal: 'beranda', wilayah: null }
}

function StripMeta({ status, galat }) {
  return (
    <div className="meta" aria-label="Identitas data">
      <div className="meta-sel"><span>Sumber data</span><b>DIBI BNPB, Open-Meteo</b></div>
      <div className="meta-sel"><span>Periode data</span><b>2008–2026</b></div>
      <div className="meta-sel"><span>Catatan kejadian</span><b>{status ? angka(status.kejadian) : '5.804'}</b></div>
      <div className="meta-sel"><span>Wilayah</span><b>38 kab/kota</b></div>
      <div className="meta-sel"><span>Jenis bencana</span><b>{status?.jenis != null ? angka(status.jenis) : '12'}</b></div>
      <div className="meta-sel"><span>Cuaca mingguan</span><b>{status?.cuaca_mingguan != null ? angka(status.cuaca_mingguan) : '4.505'}</b></div>
      <div className={`meta-sel meta-graf ${galat ? 'putus' : status ? 'sambung' : ''}`} role="status">
        <span>Graf pengetahuan Neo4j</span>
        <b>
          <i className="lampu" aria-hidden="true" />
          {galat ? 'Tidak terhubung' : status ? `${angka(status.node)} node, ${angka(status.relasi)} relasi` : 'Menghubungkan'}
        </b>
      </div>
    </div>
  )
}

export default function App() {
  const [awal] = useState(bacaHash)
  const [hal, setHal] = useState(awal.hal)
  const [wilayah, setWilayah] = useState(awal.wilayah || WILAYAH_AWAL)
  const [bagian, setBagian] = useState(awal.bagian || 'fakta')
  const [fakta, setFakta] = useState(awal.fakta || 'F1')
  const [aturan, setAturan] = useState(awal.hal === 'pengetahuan' && awal.kode ? awal.kode : 'R8')
  const [kodeHasil, setKodeHasil] = useState(awal.hal === 'hasil' ? awal.kode : 'R8')
  const [saringHasil, setSaringHasil] = useState(null)
  const [saringData, setSaringData] = useState(null)
  const [status, setStatus] = useState(null)
  const [galat, setGalat] = useState('')
  const [versi, setVersi] = useState(0)
  const [toast, setToast] = useState(null)
  const [sambut, setSambut] = useState(() => !sudahDisambut())
  const judulKop = useRef(null)
  const dariAlamat = useRef(true)
  const beriTahu = useCallback((teks, jenis, aksi) => setToast({ id: Date.now(), teks, jenis, aksi }), [])
  const tutupToast = useCallback(() => setToast(null), [])

  useEffect(() => {
    const ikuti = () => {
      dariAlamat.current = true
      const h = bacaHash()
      setHal(h.hal)
      if (h.hal === 'beranda' && h.wilayah) setWilayah(h.wilayah)
      if (h.hal === 'pengetahuan') { setBagian(h.bagian); if (h.kode) setAturan(h.kode); if (h.fakta) setFakta(h.fakta) }
      if (h.hal === 'hasil') setKodeHasil(h.kode)
      setTimeout(() => { dariAlamat.current = false })
    }
    window.addEventListener('hashchange', ikuti)
    return () => window.removeEventListener('hashchange', ikuti)
  }, [])

  useEffect(() => {
    const tujuan = hal === 'beranda' ? `#beranda/${encodeURIComponent(wilayah)}`
      : hal === 'pengetahuan' ? `#pengetahuan/${bagian}/${bagian === 'aturan' ? aturan : fakta}`
        : hal === 'hasil' ? `#hasil/${kodeHasil}` : '#data'
    if (location.hash !== tujuan) {
      if (dariAlamat.current || !location.hash) history.replaceState(null, '', tujuan)
      else history.pushState(null, '', tujuan)
    }
    dariAlamat.current = false
  }, [hal, wilayah, bagian, aturan, fakta, kodeHasil])

  const muatStatus = useCallback(() => api('/status')
    .then((s) => { setStatus(s); setGalat(''); return true })
    .catch((e) => { setGalat(e.message); return false }), [])
  useEffect(() => { muatStatus() }, [muatStatus])

  useEffect(() => {
    const padam = (e) => setGalat(e.detail)
    const periksa = () => { if (document.visibilityState === 'visible') muatStatus() }
    window.addEventListener('koneksi-putus', padam)
    document.addEventListener('visibilitychange', periksa)
    return () => {
      window.removeEventListener('koneksi-putus', padam)
      document.removeEventListener('visibilitychange', periksa)
    }
  }, [muatStatus])

  const pindah = (h) => { setHal(h); window.scrollTo({ top: 0 }) }
  const hubungkanUlang = () => muatStatus().then((ok) => { if (ok) setVersi((v) => v + 1) })
  const lihatHasil = (kode, saring = null) => { setSaringHasil(saring); setKodeHasil(kode); pindah('hasil') }
  const bukaAturan = (kode) => { setAturan(kode); setBagian('aturan'); pindah('pengetahuan') }
  const bukaWilayah = (nama) => { setWilayah(nama); pindah('beranda') }
  const lihatData = (saring) => { setSaringData({ ...saring, id: Date.now() }); pindah('data') }

  return (
    <div className="kerangka">
      <a className="lompat" href="#isi" onClick={(e) => { e.preventDefault(); document.getElementById('isi')?.focus() }}>Langsung ke isi</a>
      <header className="kop">
        <div className="kop-dalam">
          <h1 ref={judulKop} className={sambut ? 'disembunyikan' : ''}>
            <button className="kop-judul" onClick={() => pindah('beranda')}>Mitigasi Bencana Jawa Timur</button>
          </h1>
          <nav className="kop-nav" aria-label="Halaman">
            {HALAMAN.map((h) => (
              <button key={h.id} aria-current={hal === h.id ? 'page' : undefined} onClick={() => pindah(h.id)}>
                <span className="panjang">{h.label}</span><span className="pendek" aria-hidden="true">{h.pendek}</span>
              </button>
            ))}
          </nav>
        </div>
      </header>
      <StripMeta status={status} galat={galat} />

      {galat && (
        <div className="lembar-galat" role="alert">
          <p><b>Graf pengetahuan tidak dapat dibuka.</b> {galat}</p>
          <p>Bila memakai AuraDB Free, buka console.neo4j.io dan lanjutkan instance yang dijeda (Resume). Bila menjalankan secara lokal, pastikan server API (uvicorn) masih berjalan.</p>
          <button onClick={hubungkanUlang}>Hubungkan ulang</button>
        </div>
      )}

      <main id="isi" tabIndex={-1} key={versi}>
        <PenangkapGalat key={hal} onPulih={() => pindah('beranda')}>
          {hal === 'beranda' && <HalamanBeranda wilayah={wilayah} setWilayah={setWilayah} onLihatHasil={lihatHasil} onLihatData={lihatData} />}
          {hal === 'data' && <HalamanHistoris saringAwal={saringData} onBukaWilayah={bukaWilayah} />}
          {hal === 'pengetahuan' && (
            <HalamanPengetahuan bagian={bagian} setBagian={setBagian} fakta={fakta} setFakta={setFakta}
              aturan={aturan} setAturan={setAturan} onLihatHasil={lihatHasil} onBukaWilayah={bukaWilayah} />
          )}
          {hal === 'hasil' && (
            <HalamanHasil kode={kodeHasil} setKode={setKodeHasil} saringAwal={saringHasil} status={status}
              onBukaAturan={bukaAturan} onBerubah={muatStatus} beriTahu={beriTahu} onBukaWilayah={bukaWilayah} />
          )}
        </PenangkapGalat>
      </main>

      <Toast pesan={toast} onTutup={tutupToast} />

      <footer className="kaki">
        <p>Disusun dari pola kejadian 2008–2026, bukan prediksi. Tindakan mitigasi tetap ditetapkan pakar dan BPBD.</p>
      </footer>

      {sambut && <Sambutan sasaran={judulKop} onSelesai={() => setSambut(false)} />}
    </div>
  )
}
