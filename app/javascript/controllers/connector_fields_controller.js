import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["lever", "greenhouse", "linkedin"]

  connect() {
    this.toggle()
  }

  toggle() {
    const select = this.element.querySelector("select[name*='connector_type']")
    if (!select) return

    const type = select.value

    this.leverTargets.forEach(el => el.classList.toggle("hidden", type !== "lever"))
    this.greenhouseTargets.forEach(el => el.classList.toggle("hidden", type !== "greenhouse"))
    this.linkedinTargets.forEach(el => el.classList.toggle("hidden", type !== "linkedin"))
  }
}
