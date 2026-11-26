import type { JellyfinItem, JellyfinMediaStream } from '~/types/jellyfin'
import type { RememberedTrack } from '~/utils/media'
import { rememberTrack, rememberedStream } from '~/utils/media'

/** Audio and subtitle picks per show (or movie) and Jellyfin user. */
type TrackMemoryEntry = {
  audio?: RememberedTrack
  subtitle?: RememberedTrack
  at: number
}

const STORAGE_KEY = 'soup.trackMemory'
/** Shows remembered per browser; the least recently changed are dropped first. */
const LIMIT = 500

function load(): Record<string, TrackMemoryEntry> {
  try {
    const raw = localStorage.getItem(STORAGE_KEY)
    const saved = raw ? JSON.parse(raw) as unknown : null
    return saved && typeof saved === 'object' ? saved as Record<string, TrackMemoryEntry> : {}
  }
  catch {
    return {}
  }
}

/**
 * Remembers the audio and subtitle tracks picked by hand, so the rest of the
 * show keeps them instead of falling back to the Settings languages.
 */
export function useTrackMemory() {
  const memory = useState<Record<string, TrackMemoryEntry>>('trackMemory', load)
  const session = useState<{ userId?: string } | null>('soup-jellyfin')

  function keyFor(item: JellyfinItem) {
    return `${session.value?.userId ?? ''}:${(item.type === 'Episode' && item.seriesId) || item.id}`
  }

  /** The remembered stream for `item`, 'off' for subtitles turned off, or null to use the preferences. */
  function remembered(item: JellyfinItem, type: 'Audio' | 'Subtitle'): JellyfinMediaStream | 'off' | null {
    const entry = memory.value[keyFor(item)]
    return rememberedStream(item, type, type === 'Audio' ? entry?.audio : entry?.subtitle)
  }

  /** Records a pick; `stream` null turns subtitles off. */
  function remember(item: JellyfinItem, type: 'Audio' | 'Subtitle', stream: JellyfinMediaStream | null) {
    if (type === 'Audio' && !stream) return
    const key = keyFor(item)
    const entry: TrackMemoryEntry = {
      ...memory.value[key],
      [type === 'Audio' ? 'audio' : 'subtitle']: rememberTrack(item, stream),
      at: Date.now(),
    }
    const next = { ...memory.value, [key]: entry }
    const keys = Object.keys(next)
    if (keys.length > LIMIT) {
      keys.sort((a, b) => next[a]!.at - next[b]!.at)
      for (const old of keys.slice(0, keys.length - LIMIT)) delete next[old]
    }
    memory.value = next
    try {
      localStorage.setItem(STORAGE_KEY, JSON.stringify(next))
    }
    catch {
      // Private mode or full storage: remembered for this visit only.
    }
  }

  return { remembered, remember }
}
