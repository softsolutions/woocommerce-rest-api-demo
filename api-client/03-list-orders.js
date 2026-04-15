// 03-list-orders.js - List all WooCommerce orders
require('dotenv').config();
const WooCommerceRestApi = require('@woocommerce/woocommerce-rest-api').default;

const api = new WooCommerceRestApi({
  url: process.env.WC_URL,
  consumerKey: process.env.WC_CONSUMER_KEY,
  consumerSecret: process.env.WC_CONSUMER_SECRET,
  version: 'wc/v3',
});

async function listOrders() {
  try {
    console.log('Fetching orders...\n');
    const response = await api.get('orders', { per_page: 20 });
    const orders = response.data;

    if (orders.length === 0) {
      console.log('No orders found. Use 04-create-order.js to create one.');
      return;
    }

    console.log(`Found ${orders.length} order(s):\n`);
    orders.forEach((o) => {
      console.log(`  [${o.id}] Order #${o.number}`);
      console.log(`       Status:   ${o.status}`);
      console.log(`       Customer: ${o.billing.first_name} ${o.billing.last_name} <${o.billing.email}>`);
      console.log(`       Total:    €${o.total}`);
      console.log(`       Items:    ${o.line_items.map((i) => `${i.name} x${i.quantity}`).join(', ')}\n`);
    });
  } catch (error) {
    console.error('Error:', error.response?.data || error.message);
  }
}

listOrders();
