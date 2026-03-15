// Pickup Availability - Base Template
class PickupAvailability extends HTMLElement {
  constructor() {
    super();
    this.onClickRefreshList = this.onClickRefreshList.bind(this);
    this.fetchAvailability(this.dataset.variantId);
  }
  
  fetchAvailability(variantId) {
    if (!variantId) return;
    // Stub implementation - extend as needed
    this.renderAvailability();
  }
  
  renderAvailability() {
    const button = this.querySelector('button');
    if (button) {
      button.addEventListener('click', this.onClickRefreshList);
    }
  }
  
  onClickRefreshList(evt) {
    evt.preventDefault();
    this.fetchAvailability(this.dataset.variantId);
  }
}
customElements.define('pickup-availability', PickupAvailability);
