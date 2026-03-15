// Product Modal - Base Template
class ProductModal extends ModalDialog {
  constructor() {
    super();
  }
  
  hide() {
    super.hide();
  }
  
  show(opener) {
    super.show(opener);
    this.showActiveMedia();
  }
  
  showActiveMedia() {
    this.querySelectorAll('[data-media-id]').forEach((element) => {
      element.classList.toggle('active', element.dataset.mediaId === this.openedBy.dataset.mediaId);
    });
  }
}
customElements.define('product-modal', ProductModal);
