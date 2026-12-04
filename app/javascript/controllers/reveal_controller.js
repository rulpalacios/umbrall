import { Controller } from "@hotwired/stimulus"

// Fades items in as they enter the viewport. Items that appear together are staggered.
export default class extends Controller {
  static targets = [ "item" ]
  static values = { stagger: { type: Number, default: 110 } }

  connect() {
    if (!("IntersectionObserver" in window)) {
      this.itemTargets.forEach((item) => this.reveal(item))
      return
    }

    this.observer = new IntersectionObserver((entries) => this.show(entries), {
      rootMargin: "0px 0px -10% 0px",
      threshold: 0.1
    })
    this.itemTargets.forEach((item) => this.observer.observe(item))
  }

  disconnect() {
    this.observer?.disconnect()
  }

  // private

  show(entries) {
    entries
      .filter((entry) => entry.isIntersecting)
      .forEach((entry, index) => {
        this.reveal(entry.target, index * this.staggerValue)
        this.observer.unobserve(entry.target)
      })
  }

  reveal(item, delay = 0) {
    item.style.setProperty("--reveal-delay", `${delay}ms`)
    item.classList.add("is-revealed")
  }
}
