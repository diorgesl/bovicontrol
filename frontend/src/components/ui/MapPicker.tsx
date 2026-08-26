import { useEffect, useRef, useCallback, useState } from 'react'
import L from 'leaflet'
import 'leaflet/dist/leaflet.css'

// Fix Leaflet default icon paths in bundled apps
import markerIcon2x from 'leaflet/dist/images/marker-icon-2x.png'
import markerIcon from 'leaflet/dist/images/marker-icon.png'
import markerShadow from 'leaflet/dist/images/marker-shadow.png'

// @ts-ignore
delete (L.Icon.Default.prototype as any)._getIconUrl
L.Icon.Default.mergeOptions({
  iconRetinaUrl: markerIcon2x,
  iconUrl: markerIcon,
  shadowUrl: markerShadow,
})

const streetLayer = {
  url: 'https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png',
  attribution: '&copy; <a href="https://www.openstreetmap.org/copyright">OpenStreetMap</a>',
  maxZoom: 19,
}

const satelliteBase = {
  url: 'https://server.arcgisonline.com/ArcGIS/rest/services/World_Imagery/MapServer/tile/{z}/{y}/{x}',
  attribution: 'Satélite: <a href="https://www.esri.com/">Esri</a>',
  maxZoom: 19,
}

// Transparent overlays added on top of satellite for roads + place names
const labelsOverlays = [
  {
    url: 'https://server.arcgisonline.com/ArcGIS/rest/services/Reference/World_Boundaries_and_Places/MapServer/tile/{z}/{y}/{x}',
    maxZoom: 19,
  },
  {
    url: 'https://server.arcgisonline.com/ArcGIS/rest/services/Reference/World_Transportation/MapServer/tile/{z}/{y}/{x}',
    maxZoom: 19,
  },
]

interface MapPickerProps {
  lat?: number
  lng?: number
  onChange: (coords: { lat: number; lng: number }) => void
}

export default function MapPicker({ lat, lng, onChange }: MapPickerProps) {
  const containerRef = useRef<HTMLDivElement>(null)
  const mapRef = useRef<L.Map | null>(null)
  const markerRef = useRef<L.Marker | null>(null)
  const tileRef = useRef<L.TileLayer | null>(null)
  const overlayRefs = useRef<L.TileLayer[]>([])
  const onChangeRef = useRef(onChange)
  onChangeRef.current = onChange
  const [satellite, setSatellite] = useState(false)

  // Initialize map
  useEffect(() => {
    if (!containerRef.current || mapRef.current) return

    const defaultLat = lat ?? -20.0
    const defaultLng = lng ?? -54.0

    const map = L.map(containerRef.current, {
      center: [defaultLat, defaultLng],
      zoom: lat && lng ? 16 : 5,
      attributionControl: true,
    })

    const tiles = L.tileLayer(streetLayer.url, {
      attribution: streetLayer.attribution,
      maxZoom: streetLayer.maxZoom,
    }).addTo(map)

    tileRef.current = tiles
    mapRef.current = map

    return () => {
      map.remove()
      mapRef.current = null
      markerRef.current = null
      tileRef.current = null
      overlayRefs.current = []
    }
  }, []) // eslint-disable-line react-hooks/exhaustive-deps

  // Toggle satellite + labels overlay
  useEffect(() => {
    const map = mapRef.current
    const currentTile = tileRef.current
    if (!map || !currentTile) return

    // Remove existing overlays
    overlayRefs.current.forEach(l => map.removeLayer(l))
    overlayRefs.current = []

    if (satellite) {
      currentTile.setUrl(satelliteBase.url)
      // Add transparent labels/roads overlays
      labelsOverlays.forEach(def => {
        const overlay = L.tileLayer(def.url, {
          maxZoom: def.maxZoom,
          opacity: 1,
        }).addTo(map)
        overlayRefs.current.push(overlay)
      })
    } else {
      currentTile.setUrl(streetLayer.url)
    }

    // Update attribution
    const layer = satellite ? satelliteBase : streetLayer
    // @ts-ignore
    if (map.attributionControl) {
      map.attributionControl.setPrefix(layer.attribution)
    }
  }, [satellite])

  // Set initial marker
  useEffect(() => {
    const map = mapRef.current
    if (!map || lat === undefined || lng === undefined) return

    if (markerRef.current) {
      markerRef.current.setLatLng([lat, lng])
    } else {
      const marker = L.marker([lat, lng], { draggable: true }).addTo(map)
      marker.on('dragend', () => {
        const pos = marker.getLatLng()
        onChangeRef.current({ lat: parseFloat(pos.lat.toFixed(6)), lng: parseFloat(pos.lng.toFixed(6)) })
      })
      markerRef.current = marker
    }
    map.setView([lat, lng], map.getZoom())
  }, [lat, lng])

  // Handle map click to place/move marker
  const handleMapClick = useCallback(() => {
    const map = mapRef.current
    if (!map) return

    map.on('click', (e: L.LeafletMouseEvent) => {
      const { lat: newLat, lng: newLng } = e.latlng
      onChangeRef.current({ lat: parseFloat(newLat.toFixed(6)), lng: parseFloat(newLng.toFixed(6)) })
    })

    return () => {
      map.off('click')
    }
  }, [])

  useEffect(() => {
    const cleanup = handleMapClick()
    return () => cleanup?.()
  }, [handleMapClick])

  return (
    <div className="flex flex-col gap-1">
      <div className="relative">
        <div
          ref={containerRef}
          className="w-full border border-sand rounded-md overflow-hidden"
          style={{ height: 280, cursor: 'crosshair' }}
        />
        <button
          type="button"
          onClick={() => setSatellite(!satellite)}
          className={`absolute top-2 right-2 z-[1000] text-xs font-medium px-2.5 py-1.5 rounded shadow transition-colors ${
            satellite
              ? 'bg-leather text-paper hover:bg-[#3D2218]'
              : 'bg-white/90 text-ink hover:bg-white border border-sand/50'
          }`}
        >
          {satellite ? '🛰 Satélite' : '🗺 Mapa'}
        </button>
      </div>
      <p className="text-[0.5625rem] text-steel/50 text-center">
        Clique no mapa para posicionar o pino ou arraste-o
      </p>
    </div>
  )
}
