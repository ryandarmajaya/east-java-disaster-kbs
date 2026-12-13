import { useEffect, useLayoutEffect, useMemo, useRef, useState } from 'react'
import { geoMercator, geoPath } from 'd3-geo'
import jatim from './data/east-java.json'
import { angka, nm } from './api.js'

const W = 880, H = 400
export const RAMP = ['#a3b5d3', '#7d94bd', '#5874a4', '#345283', '#14284b']
const proyeksi = geoMercator().fitExtent([[12, 12], [W - 12, H - 12]], jatim)
const jalur = geoPath(proyeksi)
const BENTUK = jatim.features.map((f) => ({ nama: f.properties.nama, d: jalur(f), pusat: jalur.centroid(f) }))
export const PUSAT = Object.fromEntries(BENTUK.map((b) => [b.nama, b.pusat]))

function kelas(nilai) {
  const v = [...nilai].filter((x) => x > 0).sort((a, b) => a - b)
  if (!v.length) return []
  const batas = [0.2, 0.4, 0.6, 0.8].map((q) => v[Math.min(v.length - 1, Math.floor(q * v.length))])
  return [...new Set(batas)].filter((b) => b > v[0])
}

const K_MAKS = 4
const batasi = ({ k, x, y }) => ({ k, x: Math.min(0, Math.max(W - W * k, x)), y: Math.min(0, Math.max(H - H * k, y)) })

export function Peta({ nilai, pilih, onPilih, isiTip, garis, sorot, label = 'Peta kabupaten/kota Jawa Timur', satuan = 'catatan' }) {
  const bungkus = useRef(null)
  const svg = useRef(null)
  const [arah, setArah] = useState(null)
  const [zoom, setZoom] = useState({ k: 1, x: 0, y: 0 })
  const seret = useRef(null)

  const keTitik = (cx, cy) => {
    const r = svg.current.getBoundingClientRect()
    return [((cx - r.left) / r.width) * W, ((cy - r.top) / r.height) * H]
  }
  const perbesar = (faktor, px = W / 2, py = H / 2) => setZoom((z) => {
    const k = Math.min(K_MAKS, Math.max(1, z.k * faktor))
    if (k === 1) return { k: 1, x: 0, y: 0 }
    return batasi({ k, x: px - ((px - z.x) / z.k) * k, y: py - ((py - z.y) / z.k) * k })
  })
  useEffect(() => {
    const el = svg.current
    const roda = (e) => {
      if (!e.ctrlKey && !e.metaKey) return
      e.preventDefault()
      const [px, py] = keTitik(e.clientX, e.clientY)
      perbesar(Math.exp(-e.deltaY * 0.004), px, py)
    }
    el.addEventListener('wheel', roda, { passive: false })
    return () => el.removeEventListener('wheel', roda)
  }, [])
  const mulaiSeret = (e) => {
    if (zoom.k === 1 || e.button !== 0) return
    seret.current = { cx: e.clientX, cy: e.clientY, x: zoom.x, y: zoom.y, pindah: false }
  }
  const terusSeret = (e) => {
    const s = seret.current
    if (!s) return
    const r = svg.current.getBoundingClientRect()
    const dx = ((e.clientX - s.cx) / r.width) * W, dy = ((e.clientY - s.cy) / r.height) * H
    if (!s.pindah && Math.hypot(e.clientX - s.cx, e.clientY - s.cy) < 4) return
    if (!s.pindah) { s.pindah = true; svg.current.setPointerCapture?.(e.pointerId) }
    setArah(null)
    setZoom((z) => batasi({ k: z.k, x: s.x + dx, y: s.y + dy }))
  }
  const akhiriSeret = () => { setTimeout(() => { seret.current = null }, 0) }
  const klik = (nama) => { if (!seret.current?.pindah) onPilih?.(nama) }
  const batas = useMemo(() => (nilai ? kelas(nilai.values()) : []), [nilai])
  const warna = (n) => {
    if (!nilai) return sorot?.has(n) ? RAMP[3] : RAMP[0]
    const x = nilai.get(n) ?? 0
    if (x <= 0) return 'var(--peta-nol)'
    let i = 0
    while (i < batas.length && x >= batas[i]) i++
    return RAMP[Math.min(RAMP.length - 1, i + (RAMP.length - 1 - batas.length))]
  }
  const tip = useRef(null)
  const kursor = useRef({ x: 0, y: 0 })
  const posisikan = () => {
    const t = tip.current, b = bungkus.current
    if (!t || !b) return
    const JARAK = 36, TEPI = 8
    const { x, y } = kursor.current
    const tinggi = t.offsetHeight
    const kiri = x + JARAK
    let atas = y - 4
    if (atas + tinggi > b.clientHeight - TEPI) atas = Math.max(TEPI, y - tinggi + 4)
    t.style.transform = `translate(${Math.round(kiri)}px, ${Math.round(atas)}px)`
  }
  const gerak = (e, nama) => {
    if (seret.current?.pindah) return
    const b = bungkus.current, r = b.getBoundingClientRect()
    const skala = r.width / (b.offsetWidth || r.width) || 1
    kursor.current = { x: (e.clientX - r.left) / skala, y: (e.clientY - r.top) / skala }
    if (arah?.nama !== nama) setArah({ nama })
    else posisikan()
  }
  useLayoutEffect(posisikan, [arah])
  const dipilih = BENTUK.find((b) => b.nama === pilih)
  const legenda = nilai && batas.length > 0 && (() => {
    const v = [...nilai.values()]
    const maks = Math.max(...v)
    const awal = [Math.min(...v.filter((x) => x > 0)), ...batas]
    const offset = RAMP.length - 1 - batas.length
    return awal.map((a, i) => ({ warna: RAMP[i + offset], teks: i === awal.length - 1 ? `${angka(a)}–${angka(maks)}` : `${angka(a)}–${angka(awal[i + 1] - 1)}` }))
  })()

  return (
    <div className="peta" ref={bungkus} onPointerLeave={() => setArah(null)}>
      <div className="peta-zoom" role="group" aria-label="Perbesaran peta">
        <button type="button" onClick={() => perbesar(1.5)} disabled={zoom.k >= K_MAKS} aria-label="Perbesar peta">
          <svg viewBox="0 0 16 16" aria-hidden="true"><path d="M3 8h10M8 3v10" /></svg>
        </button>
        <button type="button" onClick={() => perbesar(1 / 1.5)} disabled={zoom.k <= 1} aria-label="Perkecil peta">
          <svg viewBox="0 0 16 16" aria-hidden="true"><path d="M3 8h10" /></svg>
        </button>
        <button type="button" onClick={() => setZoom({ k: 1, x: 0, y: 0 })} disabled={zoom.k <= 1} aria-label="Kembalikan ukuran peta">
          <svg viewBox="0 0 16 16" aria-hidden="true"><path d="M3 6V3h3M13 6V3h-3M3 10v3h3M13 10v3h-3" /></svg>
        </button>
      </div>
      <svg ref={svg} viewBox={`0 0 ${W} ${H}`} role="img" aria-label={label} className={zoom.k > 1 ? 'bisa-geser' : ''}
        onPointerDown={mulaiSeret} onPointerMove={terusSeret} onPointerUp={akhiriSeret} onPointerCancel={akhiriSeret}
        onDoubleClick={(e) => { const [px, py] = keTitik(e.clientX, e.clientY); perbesar(e.shiftKey ? 1 / 1.6 : 1.6, px, py) }}>
        <g transform={`translate(${zoom.x} ${zoom.y}) scale(${zoom.k})`}>
        <g className="peta-wilayah">
          {BENTUK.map((b) => (
            <path key={b.nama} d={b.d} fill={warna(b.nama)}
              className={[arah?.nama === b.nama ? 'arah' : '', onPilih ? 'bisa' : ''].join(' ')}
              onPointerMove={(e) => gerak(e, b.nama)} onPointerLeave={() => setArah(null)} onClick={() => klik(b.nama)} />
          ))}
        </g>
        {garis && (
          <g className="peta-garis">
            {garis.map(([a, b]) => PUSAT[a] && PUSAT[b] && (
              <line key={a + b} x1={PUSAT[a][0]} y1={PUSAT[a][1]} x2={PUSAT[b][0]} y2={PUSAT[b][1]}
                className={sorot && (sorot.has(a) && sorot.has(b)) ? 'aktif' : ''} />
            ))}
            {BENTUK.map((b) => <circle key={b.nama} cx={b.pusat[0]} cy={b.pusat[1]} r={(sorot?.has(b.nama) ? 4 : 2.5) / Math.sqrt(zoom.k)} />)}
          </g>
        )}
        {dipilih && <path className="peta-pilih" d={dipilih.d} />}
        {arah && <path className="peta-arah" d={BENTUK.find((b) => b.nama === arah.nama).d} />}
        </g>
      </svg>
      {arah && (
        <div className="peta-tip" ref={tip} aria-hidden="true">
          <b>{nm(arah.nama)}</b>
          {isiTip ? isiTip(arah.nama) : nilai && <span>{angka(nilai.get(arah.nama) ?? 0)} {satuan}</span>}
        </div>
      )}
      {legenda && (
        <div className="peta-legenda" aria-label="Legenda warna peta">
          <span className="legenda-judul">Banyak {satuan}</span>
          <ul>
            {[...nilai.values()].some((x) => x <= 0) && <li><i style={{ background: 'var(--peta-nol)' }} />0</li>}
            {legenda.map((l) => <li key={l.teks}><i style={{ background: l.warna }} />{l.teks}</li>)}
          </ul>
        </div>
      )}
      <p className="peta-sumber">Batas wilayah: geoBoundaries (BPS), CC BY 3.0 IGO</p>
    </div>
  )
}
