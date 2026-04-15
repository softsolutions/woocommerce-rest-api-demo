// 04-create-order.js - Create a new WooCommerce order
require('dotenv').config();
const WooCommerceRestApi = require('@woocommerce/woocommerce-rest-api').default;

const api = new WooCommerceRestApi({
  url: process.env.WC_URL,
  consumerKey: process.env.WC_CONSUMER_KEY,
  consumerSecret: process.env.WC_CONSUMER_SECRET,
  version: 'wc/v3',
});

async function createOrder() {
  try {
    // First, get the first available product
    console.log('Fetching a product to add to order...');
    const productsRes = await api.get('products', { per_page: 1, status: 'publish' });
    const products = productsRes.data;

    if (products.length === 0) {
      console.error('No products found. Run setup.ps1 first.');
      return;
    }

    const product = products[0];
    console.log(`Using product: [${product.id}] ${product.name} - €${product.price}\n`);

    const newOrder = {
      payment_method: 'bacs',
      payment_method_title: 'Direct Bank Transfer',
      set_paid: false,
      billing: {
        first_name: 'João',
        last_name: 'Silva',
        address_1: 'Rua das Flores, 42',
        city: 'Lisboa',
        postcode: '1000-001',
        country: 'PT',
        email: 'joao.silva@example.com',
        phone: '+351 912 345 678',
      },
      shipping: {
        first_name: 'João',
        last_name: 'Silva',
        address_1: 'Rua das Flores, 42',
        city: 'Lisboa',
        postcode: '1000-001',
        country: 'PT',
      },
      line_items: [
        { product_id: product.id, quantity: 2 },
      ],
    };

    const response = await api.post('orders', newOrder);
    const order = response.data;

    console.log('Order created successfully!');
    console.log(`  ID:       ${order.id}`);
    console.log(`  Number:   #${order.number}`);
    console.log(`  Status:   ${order.status}`);
    console.log(`  Customer: ${order.billing.first_name} ${order.billing.last_name}`);
    console.log(`  Total:    €${order.total}`);
  } catch (error) {
    console.error('Error:', error.response?.data || error.message);
  }
}

createOrder();
