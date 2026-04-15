// 02-create-product.js - Create a new WooCommerce product
require('dotenv').config();
const WooCommerceRestApi = require('@woocommerce/woocommerce-rest-api').default;

const api = new WooCommerceRestApi({
  url: process.env.WC_URL,
  consumerKey: process.env.WC_CONSUMER_KEY,
  consumerSecret: process.env.WC_CONSUMER_SECRET,
  version: 'wc/v3',
});

const newProduct = {
  name: 'API Test Product',
  type: 'simple',
  regular_price: '9.99',
  description: 'This product was created via the WooCommerce REST API.',
  short_description: 'Created via REST API.',
  sku: 'API-TEST-001',
  manage_stock: true,
  stock_quantity: 100,
  status: 'publish',
};

async function createProduct() {
  try {
    console.log('Creating product:', newProduct.name, '\n');
    const response = await api.post('products', newProduct);
    const product = response.data;

    console.log('Product created successfully!');
    console.log(`  ID:    ${product.id}`);
    console.log(`  Name:  ${product.name}`);
    console.log(`  Price: €${product.price}`);
    console.log(`  SKU:   ${product.sku}`);
    console.log(`  URL:   ${product.permalink}`);
  } catch (error) {
    console.error('Error:', error.response?.data || error.message);
  }
}

createProduct();
