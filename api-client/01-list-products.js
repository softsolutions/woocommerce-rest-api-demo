// 01-list-products.js - List all WooCommerce products
require('dotenv').config();
const WooCommerceRestApi = require('@woocommerce/woocommerce-rest-api').default;

const api = new WooCommerceRestApi({
  url: process.env.WC_URL,
  consumerKey: process.env.WC_CONSUMER_KEY,
  consumerSecret: process.env.WC_CONSUMER_SECRET,
  version: 'wc/v3',
});

async function listProducts() {
  try {
    console.log('Fetching products...\n');
    const response = await api.get('products', { per_page: 20 });
    const products = response.data;

    console.log(`Found ${products.length} product(s):\n`);
    products.forEach((p) => {
      console.log(`  [${p.id}] ${p.name}`);
      console.log(`       Price: €${p.price} | SKU: ${p.sku} | Status: ${p.status}`);
      const cats = p.categories.map((c) => c.name).join(', ');
      console.log(`       Categories: ${cats || 'None'}\n`);
    });
  } catch (error) {
    console.error('Error:', error.response?.data || error.message);
  }
}

listProducts();
