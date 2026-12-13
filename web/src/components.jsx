import { Component, useEffect, useId, useRef, useState } from 'react'
import { angka, putus } from './api.js'

const kurangiGerak = () => window.matchMedia?.('(prefers-reduced-motion: reduce)').matches

export function useGulir(nilai, durasi = 750) {
  const [tampil, setTampil] = useState(nilai)
  const sekarang = useRef(nilai)
  useEffect(() => {
    const awal = sekarang.current
    if (awal === nilai || nilai == null) { setTampil(nilai); sekarang.current = nilai; return }
    if (kurangiGerak()) { setTampil(nilai); sekarang.current = nilai; return }
    let raf
    const t0 = performance.now()
    const langkah = (t) => {
      const p = Math.min(1, (t - t0) / durasi)
      const v = Math.round(awal + (nilai - awal) * (1 - Math.pow(1 - p, 3)))
      sekarang.current = v
      setTampil(v)
      if (p < 1) raf = requestAnimationFrame(langkah)
    }
    raf = requestAnimationFrame(langkah)
    return () => cancelAnimationFrame(raf)
  }, [nilai, durasi])
  return tampil
}

export function Angka({ nilai }) {
  return angka(useGulir(nilai))
}

const LEBAR = [62, 44, 71, 53, 66, 48, 58, 40]

export function RangkaTabel({ kolom = 5, baris = 8 }) {
  return (
    <div className="tabel-bungkus rangka" aria-busy="true" aria-label="Memuat hasil">
      <table>
        <thead><tr>{Array.from({ length: kolom }, (_, i) => <th key={i}><span className="batang" style={{ width: 40 + (i * 13) % 30 }} /></th>)}</tr></thead>
        <tbody>
          {Array.from({ length: baris }, (_, r) => (
            <tr key={r}>
              {Array.from({ length: kolom }, (_, c) => (
                <td key={c}><span className="batang" style={{ width: `${LEBAR[(r + c * 3) % LEBAR.length]}%` }} /></td>
              ))}
            </tr>
          ))}
        </tbody>
      </table>
    </div>
  )
}

export function RangkaWilayah() {
  return (
    <div className="rangka" aria-busy="true" aria-label="Memuat wilayah">
      <span className="batang judul" />
      <span className="batang" style={{ width: '48%', marginTop: 14 }} />
      <div className="angka-wilayah">
        {[0, 1, 2, 3, 4].map((i) => (
          <div key={i}><span className="batang" style={{ width: 90 }} /><span className="batang besar" /></div>
        ))}
      </div>
      {[0, 1, 2].map((i) => <span key={i} className="batang baris-rek" />)}
    </div>
  )
}

export function Toast({ pesan, onTutup }) {
  useEffect(() => {
    if (!pesan || pesan.jenis === 'galat') return
    const t = setTimeout(onTutup, pesan.aksi ? 9000 : 5000)
    return () => clearTimeout(t)
  }, [pesan, onTutup])
  return (
    <div className="toast-wadah" aria-live="polite">
      {pesan && (
        <div key={pesan.id} className={`toast ${pesan.jenis || ''}`} role={pesan.jenis === 'galat' ? 'alert' : 'status'}>
          <span>{pesan.teks}</span>
          {pesan.aksi && (
            <button className="toast-aksi" onClick={() => { onTutup(); pesan.aksi.fn() }}>{pesan.aksi.label}</button>
          )}
          <button className="toast-tutup" aria-label="Tutup pemberitahuan" onClick={onTutup}>
            <svg viewBox="0 0 16 16" width="14" height="14" aria-hidden="true"><path d="M4 4l8 8M12 4l-8 8" stroke="currentColor" strokeWidth="1.8" strokeLinecap="round" /></svg>
          </button>
        </div>
      )}
    </div>
  )
}

export function Konfirmasi({ teks, setuju, batal = 'Batal', onSetuju, onBatal, bahaya }) {
  const tombolSetuju = useRef(null)
  const tombolBatal = useRef(null)
  const asal = useRef(null)
  const batalRef = useRef(onBatal)
  batalRef.current = onBatal
  useEffect(() => {
    if (!asal.current) asal.current = document.activeElement
    ;(bahaya ? tombolBatal : tombolSetuju).current?.focus()
    const esc = (e) => { if (e.key === 'Escape') batalRef.current() }
    document.addEventListener('keydown', esc)
    return () => {
      document.removeEventListener('keydown', esc)
      const el = asal.current
      if (el?.isConnected && !el.disabled && (document.activeElement === document.body || !document.activeElement)) el.focus()
    }
  }, [bahaya])
  return (
    <div className="konfirmasi" role="alertdialog" aria-label={teks}>
      <p>{teks}</p>
      <div className="tombol-baris">
        <button ref={tombolSetuju} className={bahaya ? 'utama bahaya-isi' : 'utama'} onClick={onSetuju}>{setuju}</button>
        <button ref={tombolBatal} onClick={onBatal}>{batal}</button>
      </div>
    </div>
  )
}

export function PesanGalat({ galat, apa = 'Data' }) {
  if (!galat) return null
  return (
    <div className="pesan galat" role="alert">
      {putus(galat) ? `${apa} belum dapat dimuat karena koneksi terputus. Lihat petunjuk di atas.` : galat.message || String(galat)}
    </div>
  )
}

export function IkonUrut({ arah }) {
  return (
    <svg className={`ikon-urut ${arah || ''}`} viewBox="0 0 10 14" width="9" height="13" aria-hidden="true">
      <path d="M5 1.5L8.5 5.5h-7z" className="atas" />
      <path d="M5 12.5L1.5 8.5h7z" className="bawah" />
    </svg>
  )
}

export class PenangkapGalat extends Component {
  state = { galat: null }
  static getDerivedStateFromError(galat) { return { galat } }
  componentDidCatch(galat, info) { console.error(galat, info) }
  render() {
    if (!this.state.galat) return this.props.children
    return (
      <div className="pesan galat" role="alert">
        <p><b>Halaman ini gagal ditampilkan.</b> {this.state.galat.message}</p>
        <p>Data di graf tidak berubah. Kembali ke halaman awal atau muat ulang browser.</p>
        <div className="tombol-baris">
          <button onClick={() => { this.setState({ galat: null }); this.props.onPulih?.() }}>Ke Beranda</button>
          <button onClick={() => location.reload()}>Muat ulang</button>
        </div>
      </div>
    )
  }
}

export function Cap({ jenis = 'netral', children, title }) {
  return <span className={`cap ${jenis}`} title={title}>{children}</span>
}

export function KotakDampak({ dampak, F4, ringkas = false }) {
  return (
    <div className={`kotak-dampak ${ringkas ? 'ringkas' : ''}`}>
      {F4.map((g) => (
        <div key={g.kelompok} className="kd-kelompok" style={{ '--n': g.indikator.length }}>
          <div className="kd-judul">{g.kelompok}</div>
          <dl>
            {g.indikator.map(([k, label]) => {
              const v = dampak?.[k] ?? 0
              return (
                <div key={k} className={g.kritis && v > 0 ? 'kritis' : v === 0 ? 'nol' : ''}>
                  <dt>{label}</dt>
                  <dd>{angka(v)}</dd>
                </div>
              )
            })}
          </dl>
        </div>
      ))}
    </div>
  )
}

export function GrafikBatang({ data, judul, satuan = 'catatan', tinggi = 150, labelSetiap = 1, bawah }) {
  const [arah, setArah] = useState(null)
  const W = 600, KIRI = 34, ATAS = 10, BAWAH = 22
  const maks = Math.max(1, ...data.map((d) => d.nilai))
  const langkah = Math.pow(10, Math.floor(Math.log10(maks)))
  const puncak = Math.ceil(maks / langkah) * langkah
  const garis = [0, puncak / 2, puncak]
  const lebar = (W - KIRI) / data.length
  const y = (v) => ATAS + (tinggi - ATAS - BAWAH) * (1 - v / puncak)
  const dasar = y(0)
  return (
    <figure className="grafik" onPointerLeave={() => setArah(null)}>
      <figcaption>{judul}</figcaption>
      <div className="grafik-bidang">
        <svg viewBox={`0 0 ${W} ${tinggi}`} role="img" aria-label={`${judul}: ${data.map((d) => `${d.label} ${d.nilai}`).join(', ')}`}>
          {garis.map((g) => (
            <g key={g}>
              <line x1={KIRI} x2={W} y1={y(g)} y2={y(g)} className={g === 0 ? 'sumbu' : 'kisi'} />
              <text x={KIRI - 6} y={y(g) + 4} textAnchor="end" className="tik">{angka(g)}</text>
            </g>
          ))}
          {data.map((d, i) => {
            const x = KIRI + i * lebar + 1
            const w = Math.max(2, lebar - 2)
            const h = dasar - y(d.nilai)
            const r = Math.min(3, w / 2, h)
            return (
              <g key={d.kunci} onPointerEnter={() => setArah(i)}>
                <rect x={x - 1} y={ATAS} width={lebar} height={tinggi - ATAS} className="sasaran" />
                {d.nilai > 0 && (
                  <path className={`batang ${arah === i ? 'arah' : ''}`}
                    d={`M${x},${dasar} V${dasar - h + r} Q${x},${dasar - h} ${x + r},${dasar - h} H${x + w - r} Q${x + w},${dasar - h} ${x + w},${dasar - h + r} V${dasar} Z`} />
                )}
                {i % labelSetiap === 0 && <text x={x + w / 2} y={tinggi - 6} textAnchor="middle" className="tik">{d.label}</text>}
              </g>
            )
          })}
        </svg>
        {arah !== null && (
          <div className="grafik-tip" style={{ left: `${((KIRI + (arah + 0.5) * lebar) / W) * 100}%` }}>
            <b>{data[arah].judulTip || data[arah].label}</b>
            <span>{angka(data[arah].nilai)} {satuan}</span>
            {data[arah].tip}
          </div>
        )}
      </div>
      {bawah}
    </figure>
  )
}

export const barisMasuk = (i, kelas = '') => ({ className: `${kelas} baris-masuk`.trim(), style: { '--i': Math.min(i, 30) } })

export function PilihBanyak({ kelompok, nilai, onUbah, semua = 'Semua', satuan = 'butir' }) {
  const [buka, setBuka] = useState(false)
  const akar = useRef(null)
  const id = useId()
  useEffect(() => {
    if (!buka) return
    const luar = (e) => { if (!akar.current?.contains(e.target)) setBuka(false) }
    const esc = (e) => { if (e.key === 'Escape') { setBuka(false); akar.current?.querySelector('button')?.focus() } }
    document.addEventListener('pointerdown', luar)
    document.addEventListener('keydown', esc)
    return () => { document.removeEventListener('pointerdown', luar); document.removeEventListener('keydown', esc) }
  }, [buka])
  const pilih = new Set(nilai)
  const ubah = (xs, aktif) => {
    const n = new Set(pilih)
    for (const x of xs) (aktif ? n.add(x) : n.delete(x))
    onUbah([...n])
  }
  const teks = nilai.length === 0 ? semua : nilai.length <= 2 ? nilai.join(', ') : `${nilai.length} ${satuan}`
  return (
    <div className="pilih-banyak" ref={akar}>
      <button type="button" className="pb-tombol" aria-expanded={buka} aria-controls={id} onClick={() => setBuka((b) => !b)}>
        <span>{teks}</span>
        <svg viewBox="0 0 12 12" width="12" height="12" aria-hidden="true"><path d="M2.5 4.5 6 8l3.5-3.5" fill="none" stroke="currentColor" strokeWidth="1.6" /></svg>
      </button>
      {buka && (
        <div className="pb-panel" id={id} role="group">
          <div className="pb-kepala">
            <span>{nilai.length ? `${nilai.length} dipilih` : 'Belum ada yang dipilih, semua dihitung'}</span>
            {nilai.length > 0 && <button type="button" className="tautan-tombol" onClick={() => onUbah([])}>Kosongkan</button>}
          </div>
          {kelompok.map(([k, xs]) => {
            const n = xs.filter((x) => pilih.has(x)).length
            return (
              <fieldset key={k}>
                <legend>
                  <label>
                    <input type="checkbox" checked={n === xs.length} ref={(el) => { if (el) el.indeterminate = n > 0 && n < xs.length }}
                      onChange={(e) => ubah(xs, e.target.checked)} />
                    {k}
                  </label>
                </legend>
                {xs.map((x) => (
                  <label key={x}><input type="checkbox" checked={pilih.has(x)} onChange={(e) => ubah([x], e.target.checked)} />{x}</label>
                ))}
              </fieldset>
            )
          })}
        </div>
      )}
    </div>
  )
}

export function Paging({ halaman, jumlah, onKe, label = 'Halaman tabel' }) {
  const [lompat, setLompat] = useState('')
  const ke = (h) => onKe(Math.min(jumlah, Math.max(1, h)))
  return (
    <nav className="halaman" aria-label={label}>
      <button disabled={halaman === 1} onClick={() => ke(1)}>Pertama</button>
      <button disabled={halaman === 1} onClick={() => ke(halaman - 1)}>Sebelumnya</button>
      <form onSubmit={(e) => { e.preventDefault(); if (lompat) ke(Number(lompat)); setLompat('') }}>
        <label>Halaman <input inputMode="numeric" value={lompat} placeholder={String(halaman)} onChange={(e) => setLompat(e.target.value.replace(/\D/g, ''))} aria-label={`Halaman, saat ini ${halaman}`} /></label>
        <span>dari {angka(jumlah)}</span>
      </form>
      <button disabled={halaman >= jumlah} onClick={() => ke(halaman + 1)}>Berikutnya</button>
      <button disabled={halaman >= jumlah} onClick={() => ke(jumlah)}>Terakhir</button>
    </nav>
  )
}
