import { Controller } from "@hotwired/stimulus"

// Plays a guided session: tap to start, pause or resume; shows progress and time left.
export default class extends Controller {
  static targets = [ "audio", "background", "button", "waiting", "playing", "paused", "finished", "failed",
                     "line", "progressbar", "bar", "remaining", "end" ]
  static values = { seconds: Number, cues: Array, scriptSeconds: Number }

  connect() {
    // The recording may fail to load before this controller connects.
    if (this.audioTarget.error) this.fail()
  }

  disconnect() {
    this.audioTarget.pause()
  }

  toggle() {
    if (this.audioTarget.ended) return

    this.audioTarget.paused ? this.play() : this.pause()
  }

  async play() {
    if (this.audioTarget.error) this.audioTarget.load()

    try {
      await this.audioTarget.play()
    } catch {
      return this.fail()
    }

    this.show("playing", "Pausar")
    this.backgroundTarget.classList.remove("still")
    this.endTarget.hidden = true
    this.progress()
  }

  pause() {
    this.audioTarget.pause()
    this.show("paused", "Seguir")
    this.backgroundTarget.classList.add("still")
    this.endTarget.hidden = false
  }

  progress() {
    if (!this.failedTarget.hidden) return

    const total = this.total
    const elapsed = Math.min(this.audioTarget.currentTime, total)
    const minutesLeft = Math.max(1, Math.ceil((total - elapsed) / 60))

    this.barTarget.style.width = `${(elapsed / total) * 100}%`
    this.progressbarTarget.setAttribute("aria-valuemax", Math.round(total))
    this.progressbarTarget.setAttribute("aria-valuenow", Math.round(elapsed))
    this.remainingTarget.textContent = `quedan ${minutesLeft} min`
    this.showLine()
  }

  finish() {
    this.show("finished", "Sesión terminada")
    this.backgroundTarget.classList.add("still")
    this.barTarget.style.width = "100%"
    this.remainingTarget.textContent = "Listo"
    this.endTarget.hidden = true
  }

  fail() {
    this.show("failed", "Intentar de nuevo")
    this.backgroundTarget.classList.add("still")
    this.remainingTarget.textContent = ""
  }

  // private

  // Shows the script line being spoken. Cue times are estimated from the script,
  // so they are stretched to the recording's real length.
  showLine() {
    if (this.cuesValue.length === 0 || !this.scriptSecondsValue) return

    const spoken = this.audioTarget.currentTime * (this.scriptSecondsValue / this.total)
    let index = 0
    this.cuesValue.forEach((cue, i) => { if (cue.at <= spoken) index = i })
    if (index === this.lineIndex) return

    this.lineIndex = index
    this.lineTarget.textContent = this.cuesValue[index].text
    this.lineTarget.classList.remove("animate-line")
    void this.lineTarget.offsetWidth
    this.lineTarget.classList.add("animate-line")
  }

  show(state, label) {
    for (const name of [ "waiting", "playing", "paused", "finished", "failed" ]) {
      this[`${name}Target`].hidden = name !== state
    }
    this.buttonTarget.setAttribute("aria-label", label)
  }

  get total() {
    const duration = this.audioTarget.duration
    return Number.isFinite(duration) && duration > 0 ? duration : this.secondsValue
  }
}
