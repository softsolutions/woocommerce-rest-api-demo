// 05-customers.js - List and create WooCommerce customers
require('dotenv').config();
const WooCommerceRestApi = require('@woocommerce/woocommerce-rest-api').default;

const api = new WooCommerceRestApi({
  url: process.env.WC_URL,
  consumerKey: process.env.WC_CONSUMER_KEY,
  consumerSecret: process.env.WC_CONSUMER_SECRET,
  version: 'wc/v3',
});

async function listCustomers() {
  console.log('--- Existing Customers ---\n');
  const response = await api.get('customers', { per_page: 20 });
  const customers = response.data;

  if (customers.length === 0) {
    console.log('No customers found.\n');
  } else {
    customers.forEach((c) => {
      console.log(`  [${c.id}] ${c.first_name} ${c.last_name}`);
      console.log(`       Email:  ${c.email}`);
      console.log(`       Orders: ${c.orders_count} | Total spent: €${c.total_spent}\n`);
    });
  }
}

async function createCustomer() {
  console.log('--- Creating New Customer ---\n');
  const newCustomer = {
    email: 'maria.costa@example.com',
    first_name: 'Maria',
    last_name: 'Costa',
    username: 'maria.costa',
    billing: {
      first_name: 'Maria',
      last_name: 'Costa',
      address_1: 'Av. da Liberdade, 100',
      city: 'Porto',
      postcode: '4000-001',
      country: 'PT',
      email: 'maria.costa@example.com',
      phone: '+351 923 456 789',
    },
  };

  const response = await api.post('customers', newCustomer);
  const customer = response.data;

  console.log('Customer created successfully!');
  console.log(`  ID:    ${customer.id}`);
  console.log(`  Name:  ${customer.first_name} ${customer.last_name}`);
  console.log(`  Email: ${customer.email}`);
}

async function main() {
  try {
    await listCustomers();
    await createCustomer();
    console.log('\n--- Updated Customer List ---\n');
    await listCustomers();
  } catch (error) {
    console.error('Error:', error.response?.data || error.message);
  }
}

main();
