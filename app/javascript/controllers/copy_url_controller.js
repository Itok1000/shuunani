import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["status"]

  async copy() {
    try {
      await navigator.clipboard.writeText(window.location.href)
      this.statusTarget.textContent = "結果のURLをコピーしました。"
    } catch (error) {
      this.statusTarget.textContent = "コピーできませんでした。ブラウザの設定をご確認ください。"
      console.error("Failed to copy result URL.", error)
    }
  }
}
