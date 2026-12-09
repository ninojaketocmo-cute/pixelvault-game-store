let products = [];

async function loadProducts() {
  const res = await fetch('/api/products');
  products = await res.json();
  const catalog = document.getElementById('catalog');
  catalog.innerHTML = products.map(p => `
    <div class="card">
      <div>
        <div class="genre">${p.genre} • ${p.id}</div>
        <h3>${p.name}</h3>
        <div class="price">$${p.price.toFixed(2)}</div>
        <div class="stock">In Stock: ${p.stock} keys</div>
      </div>
      <div>
        <label class="qty-label">Qty: </label>
        <input type="number" id="qty-${p.id}" min="0" max="${p.stock + 5}" value="0" onchange="updatePreview()" />
      </div>
    </div>
  `).join('');
}

function getSelectedItems() {
  return products
    .map(p => ({ id: p.id, name: p.name, qty: parseInt(document.getElementById(`qty-${p.id}`).value) || 0 }))
    .filter(item => item.qty > 0);
}

function updatePreview() {
  const items = getSelectedItems();
  const list = document.getElementById('selected-list');
  list.innerHTML = items.length
    ? items.map(i => `<div class="row"><span>${i.name} (x${i.qty})</span><span>Queued</span></div>`).join('')
    : 'Select game quantities to calculate via COBOL.';
}

async function processCheckout() {
  const items = getSelectedItems();
  const output = document.getElementById('output');
  const res = await fetch('/api/checkout', {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ items })
  });
  const data = await res.json();

  if (data.status === 'ERROR') {
    output.innerHTML = `<div class="receipt error"><strong>COBOL Validation Error:</strong><br>${data.message}</div>`;
    return;
  }

  output.innerHTML = `
    <div class="receipt">
      <div class="receipt-header">✔ Verified by COBOL</div>
      <div class="row"><span>Subtotal:</span><span>$${data.subtotal}</span></div>
      <div class="row"><span>Discount (10%):</span><span>-$${data.discount}</span></div>
      <div class="row"><span>Tax (12%):</span><span>$${data.tax}</span></div>
      <div class="row total"><span>Grand Total:</span><span>$${data.grand_total}</span></div>
      <div class="raw-output">Raw stdout: ${data.raw_cobol}</div>
    </div>
  `;
}

loadProducts();