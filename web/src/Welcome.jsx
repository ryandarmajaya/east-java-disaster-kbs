import { useEffect, useLayoutEffect, useMemo, useRef } from 'react'
import { geoMercator, geoPath } from 'd3-geo'
import jatim from './data/east-java.json'

const KUNCI = 'sambutan-dilihat'
const kurangiGerak = () => window.matchMedia?.('(prefers-reduced-motion: reduce)').matches

export function sudahDisambut() {
  try { return sessionStorage.getItem(KUNCI) === '1' } catch { return false }
}
function tandai() {
  try { sessionStorage.setItem(KUNCI, '1') } catch { }
}

export default function Sambutan({ sasaran, onSelesai }) {
  const lapis = useRef(null)
  const judul = useRef(null)
  const peta = useRef(null)
  const selesai = useRef(false)
  const pergi = useRef(null)

  const jalur = useMemo(() => {
    const p = geoPath(geoMercator().fitSize([880, 300], jatim))
    return jatim.features.map((f) => p(f))
  }, [])

  useLayoutEffect(() => {
    tandai()
    const h = judul.current
    if (!h) return
    const pas = () => {
      h.style.fontSize = '76px'
      const ruang = Math.min(880, document.documentElement.clientWidth - 32)
      const lebar = h.scrollWidth
      if (lebar > ruang) h.style.fontSize = `${Math.floor(76 * ruang / lebar * 10) / 10}px`
    }
    pas()
    document.fonts?.ready.then(pas)
    window.addEventListener('resize', pas)
    return () => window.removeEventListener('resize', pas)
  }, [])

  useEffect(() => {
    const akhiri = () => { if (!selesai.current) { selesai.current = true; onSelesai() } }
    const lembut = kurangiGerak()

    pergi.current = () => {
      if (pergi.current === null) return
      pergi.current = null
      const s = judul.current?.getBoundingClientRect()
      const t = (sasaran.current?.firstElementChild || sasaran.current)?.getBoundingClientRect()
      if (lembut || !s || !t || !s.width) {
        lapis.current?.animate([{ opacity: 1 }, { opacity: 0 }], { duration: 240, fill: 'forwards' }).finished.then(akhiri, akhiri)
        return
      }
      const ease = 'cubic-bezier(0.16, 1, 0.3, 1)'
      const skala = t.width / s.width
      const zoom = s.width / (judul.current.offsetWidth || s.width) || 1
      const dx = (t.left - s.left) / zoom, dy = (t.top - s.top) / zoom
      judul.current.animate([
        { transform: 'translate(0,0) scale(1)', color: 'var(--navy)' },
        { transform: `translate(${dx}px, ${dy}px) scale(${skala})`, color: '#ffffff' },
      ], { duration: 820, easing: ease, fill: 'forwards' })
      for (const el of [peta.current, lapis.current.querySelector('.sambutan-sub')]) {
        el?.animate([{ opacity: 1 }, { opacity: 0 }], { duration: 360, fill: 'forwards' })
      }
      lapis.current.animate([{ backgroundColor: 'rgb(242 244 247 / 1)' }, { backgroundColor: 'rgb(242 244 247 / 0)' }],
        { duration: 700, delay: 140, easing: ease, fill: 'forwards' }).finished.then(akhiri, akhiri)
    }

    const tunda = setTimeout(() => pergi.current?.(), lembut ? 1400 : 2300)
    const cepat = () => pergi.current?.()
    window.addEventListener('keydown', cepat)
    return () => { clearTimeout(tunda); window.removeEventListener('keydown', cepat) }
  }, [sasaran, onSelesai])

  return (
    <div className="sambutan" ref={lapis} onClick={() => pergi.current?.()} role="dialog" aria-label="Mitigasi Bencana Jawa Timur">
      <div className="sambutan-isi">
        <svg ref={peta} className="sambutan-peta" viewBox="0 0 880 300" aria-hidden="true">
          {jalur.map((d, i) => <path key={i} d={d} pathLength="1" style={{ animationDelay: `${(i % 12) * 40}ms` }} />)}
        </svg>
        <h1 ref={judul} className="sambutan-judul">Mitigasi Bencana Jawa Timur</h1>
        <p className="sambutan-sub">Pola kejadian bencana dari 5.804 catatan DIBI BNPB, 2008–2026</p>
      </div>
    </div>
  )
}
