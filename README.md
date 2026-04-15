# WooCommerce REST API Demo

Local WooCommerce environment using Docker to test the WooCommerce REST API.

## Prerequisites

- [Docker Desktop](https://www.docker.com/products/docker-desktop/)
- [Node.js](https://nodejs.org/) (v18+)
- PowerShell 5.1+ (included in Windows)

## Getting Started

### 1. Clone the repository

```powershell
git clone https://github.com/softsolutions/woocommerce-rest-api-demo.git
cd woocommerce-rest-api-demo
```

### 2. Configure environment

```powershell
Copy-Item .env.example .env
```

Edit `.env` if you want to change credentials (defaults work fine for local use).

### 3. Run the setup script

```powershell
.\setup.ps1
```

This script will:
- Start Docker containers (WordPress + MySQL + phpMyAdmin)
- Install and configure WordPress
- Install and activate WooCommerce
- Create sample categories and products
- Generate WooCommerce REST API keys (saved to `.env` and `api-client/.env`)

> First run may take 3–5 minutes while Docker pulls the images.

## Access URLs

| Service     | URL                              |
|-------------|----------------------------------|
| WordPress   | http://localhost:8080            |
| WP Admin    | http://localhost:8080/wp-admin   |
| phpMyAdmin  | http://localhost:8081            |
| REST API    | http://localhost:8080/wp-json/wc/v3/ |

**Admin credentials:** `admin` / `admin123`

## Testing the REST API

### Install dependencies

```powershell
cd api-client
npm install
```

### Run example scripts

```powershell
# List all products
node 01-list-products.js

# Create a new product
node 02-create-product.js

# List all orders
node 03-list-orders.js

# Create a new order
node 04-create-order.js

# List and create customers
node 05-customers.js
```

Or use npm scripts:

```powershell
npm run list-products
npm run create-product
npm run list-orders
npm run create-order
npm run customers
```

## REST API Reference

Base URL: `http://localhost:8080/wp-json/wc/v3/`

Authentication uses **Consumer Key** and **Consumer Secret** (generated during setup).

| Endpoint             | Method | Description              |
|----------------------|--------|--------------------------|
| `/products`          | GET    | List products            |
| `/products`          | POST   | Create product           |
| `/products/{id}`     | GET    | Get product              |
| `/products/{id}`     | PUT    | Update product           |
| `/products/{id}`     | DELETE | Delete product           |
| `/orders`            | GET    | List orders              |
| `/orders`            | POST   | Create order             |
| `/orders/{id}`       | GET    | Get order                |
| `/customers`         | GET    | List customers           |
| `/customers`         | POST   | Create customer          |
| `/products/categories` | GET  | List categories          |

Full API docs: https://woocommerce.github.io/woocommerce-rest-api-docs/

## Tear Down

To stop and remove all containers and data:

```powershell
.\teardown.ps1
```

## Project Structure

```
woocommerce-rest-api-demo/
├── docker-compose.yml        # Docker services
├── .env                      # Local environment variables (not committed)
├── .env.example              # Environment template
├── setup.ps1                 # Full setup automation script
├── teardown.ps1              # Destroy environment
└── api-client/               # Node.js REST API client
    ├── package.json
    ├── .env                  # API credentials (not committed)
    ├── .env.example          # API credentials template
    ├── 01-list-products.js
    ├── 02-create-product.js
    ├── 03-list-orders.js
    ├── 04-create-order.js
    └── 05-customers.js
```
