# setup.ps1 - Full WooCommerce local environment setup
# Requires: Docker, Docker Compose

$ErrorActionPreference = "Stop"

# Load .env
Get-Content .env | Where-Object { $_ -match '^\s*[^#]' } | ForEach-Object {
    $parts = $_ -split '=', 2
    if ($parts.Count -eq 2 -and $parts[1].Trim() -ne '') {
        [System.Environment]::SetEnvironmentVariable($parts[0].Trim(), $parts[1].Trim())
    }
}

$WP_URL       = [System.Environment]::GetEnvironmentVariable("WP_URL")
$WP_ADMIN     = [System.Environment]::GetEnvironmentVariable("WP_ADMIN_USER")
$WP_PASS      = [System.Environment]::GetEnvironmentVariable("WP_ADMIN_PASSWORD")
$WP_EMAIL     = [System.Environment]::GetEnvironmentVariable("WP_ADMIN_EMAIL")
$WP_TITLE     = [System.Environment]::GetEnvironmentVariable("WP_TITLE")

function Invoke-WpCli {
    param([string]$args)
    docker run --rm `
        --network woocommerce_woo_network `
        --volumes-from woo_wordpress `
        -e WORDPRESS_DB_HOST=db:3306 `
        wordpress:cli `
        wp --allow-root $args
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  WooCommerce Local Setup" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan

# Step 1: Start containers
Write-Host "`n[1/7] Starting Docker containers..." -ForegroundColor Yellow
docker compose up -d

# Step 2: Wait for WordPress to be ready
Write-Host "`n[2/7] Waiting for WordPress to be ready..." -ForegroundColor Yellow
$maxAttempts = 30
$attempt = 0
do {
    Start-Sleep -Seconds 5
    $attempt++
    $result = docker run --rm --network woocommerce_woo_network wordpress:cli wp --allow-root --url=$WP_URL core is-installed 2>&1
    Write-Host "  Attempt $attempt/$maxAttempts..." -ForegroundColor Gray
} while ($LASTEXITCODE -ne 0 -and $attempt -lt $maxAttempts)

if ($LASTEXITCODE -ne 0) {
    # WordPress not yet installed, install it
    Write-Host "`n[3/7] Installing WordPress..." -ForegroundColor Yellow
    docker run --rm `
        --network woocommerce_woo_network `
        --volumes-from woo_wordpress `
        wordpress:cli `
        wp --allow-root core install `
            --url="$WP_URL" `
            --title="$WP_TITLE" `
            --admin_user="$WP_ADMIN" `
            --admin_password="$WP_PASS" `
            --admin_email="$WP_EMAIL" `
            --skip-email
} else {
    Write-Host "`n[3/7] WordPress already installed, skipping." -ForegroundColor Gray
}

# Step 4: Install & activate WooCommerce
Write-Host "`n[4/7] Installing and activating WooCommerce plugin..." -ForegroundColor Yellow
docker run --rm `
    --network woocommerce_woo_network `
    --volumes-from woo_wordpress `
    wordpress:cli `
    wp --allow-root plugin install woocommerce --activate

# Configure WooCommerce basic settings
Write-Host "  Configuring WooCommerce settings..." -ForegroundColor Gray
docker run --rm `
    --network woocommerce_woo_network `
    --volumes-from woo_wordpress `
    wordpress:cli `
    wp --allow-root option update woocommerce_store_address "Rua Exemplo, 123"

docker run --rm `
    --network woocommerce_woo_network `
    --volumes-from woo_wordpress `
    wordpress:cli `
    wp --allow-root option update woocommerce_default_country "PT"

docker run --rm `
    --network woocommerce_woo_network `
    --volumes-from woo_wordpress `
    wordpress:cli `
    wp --allow-root option update woocommerce_currency "EUR"

docker run --rm `
    --network woocommerce_woo_network `
    --volumes-from woo_wordpress `
    wordpress:cli `
    wp --allow-root option update woocommerce_currency_pos "right_space"

docker run --rm `
    --network woocommerce_woo_network `
    --volumes-from woo_wordpress `
    wordpress:cli `
    wp --allow-root option update woocommerce_calc_taxes "yes"

# Enable REST API
docker run --rm `
    --network woocommerce_woo_network `
    --volumes-from woo_wordpress `
    wordpress:cli `
    wp --allow-root rewrite structure '/%postname%/'

# Step 5: Create sample categories and products
Write-Host "`n[5/7] Creating sample categories and products..." -ForegroundColor Yellow

# Categories
$catElectronics = docker run --rm `
    --network woocommerce_woo_network `
    --volumes-from woo_wordpress `
    wordpress:cli `
    wp --allow-root wc product_cat create --name="Electronics" --description="Electronic devices and accessories" --user=1 --porcelain

$catClothing = docker run --rm `
    --network woocommerce_woo_network `
    --volumes-from woo_wordpress `
    wordpress:cli `
    wp --allow-root wc product_cat create --name="Clothing" --description="Apparel and fashion" --user=1 --porcelain

$catBooks = docker run --rm `
    --network woocommerce_woo_network `
    --volumes-from woo_wordpress `
    wordpress:cli `
    wp --allow-root wc product_cat create --name="Books" --description="Books and digital media" --user=1 --porcelain

Write-Host "  Created categories: Electronics ($catElectronics), Clothing ($catClothing), Books ($catBooks)" -ForegroundColor Gray

# Products
$products = @(
    @{ name="Wireless Headphones"; price="79.99"; category=$catElectronics; description="High-quality wireless headphones with noise cancellation and 30h battery life."; sku="ELEC-001" },
    @{ name="Mechanical Keyboard"; price="129.99"; category=$catElectronics; description="RGB mechanical keyboard with Cherry MX switches."; sku="ELEC-002" },
    @{ name="USB-C Hub 7-in-1"; price="39.99"; category=$catElectronics; description="7-in-1 USB-C hub with HDMI, USB 3.0, SD card reader and PD charging."; sku="ELEC-003" },
    @{ name="Classic T-Shirt"; price="19.99"; category=$catClothing; description="100% cotton classic fit t-shirt, available in multiple colors."; sku="CLTH-001" },
    @{ name="Slim Fit Jeans"; price="49.99"; category=$catClothing; description="Modern slim fit jeans with stretch fabric for comfort."; sku="CLTH-002" },
    @{ name="Running Sneakers"; price="89.99"; category=$catClothing; description="Lightweight running sneakers with cushioned sole."; sku="CLTH-003" },
    @{ name="Clean Code"; price="34.99"; category=$catBooks; description="A handbook of agile software craftsmanship by Robert C. Martin."; sku="BOOK-001" },
    @{ name="The Pragmatic Programmer"; price="29.99"; category=$catBooks; description="Your journey to mastery, 20th Anniversary Edition."; sku="BOOK-002" },
    @{ name="JavaScript: The Good Parts"; price="24.99"; category=$catBooks; description="Unearthing the excellence in JavaScript by Douglas Crockford."; sku="BOOK-003" }
)

foreach ($p in $products) {
    docker run --rm `
        --network woocommerce_woo_network `
        --volumes-from woo_wordpress `
        wordpress:cli `
        wp --allow-root wc product create `
            --name="$($p.name)" `
            --regular_price="$($p.price)" `
            --description="$($p.description)" `
            --sku="$($p.sku)" `
            "--categories=[{`"id`": $($p.category)}]" `
            --status=publish `
            --user=1 | Out-Null
    Write-Host "  Created product: $($p.name)" -ForegroundColor Gray
}

# Step 6: Generate WooCommerce REST API keys
Write-Host "`n[6/7] Generating WooCommerce REST API keys..." -ForegroundColor Yellow

$keysJson = docker run --rm `
    --network woocommerce_woo_network `
    --volumes-from woo_wordpress `
    wordpress:cli `
    wp --allow-root wc tool run create_api_key `
        --description="Demo API Key" `
        --user=1 `
        --permissions=read_write `
        --format=json 2>&1

# Alternative: use eval to generate keys via PHP
$phpScript = @'
<?php
require('/var/www/html/wp-load.php');
$user_id = 1;
$consumer_key    = 'ck_' . wc_rand_hash();
$consumer_secret = 'cs_' . wc_rand_hash();
global $wpdb;
$wpdb->insert(
    $wpdb->prefix . 'woocommerce_api_keys',
    array(
        'user_id'         => $user_id,
        'description'     => 'Demo API Key',
        'permissions'     => 'read_write',
        'consumer_key'    => wc_api_hash($consumer_key),
        'consumer_secret' => $consumer_secret,
        'truncated_key'   => substr($consumer_key, -7),
    )
);
echo $consumer_key . '|' . $consumer_secret;
'@

$keysResult = docker run --rm `
    --network woocommerce_woo_network `
    --volumes-from woo_wordpress `
    wordpress:cli `
    wp --allow-root eval $phpScript

if ($keysResult -match 'ck_') {
    $parts = $keysResult.Trim() -split '\|'
    $consumerKey    = $parts[0]
    $consumerSecret = $parts[1]

    # Update .env with generated keys
    $envContent = Get-Content .env -Raw
    $envContent = $envContent -replace 'WC_CONSUMER_KEY=.*', "WC_CONSUMER_KEY=$consumerKey"
    $envContent = $envContent -replace 'WC_CONSUMER_SECRET=.*', "WC_CONSUMER_SECRET=$consumerSecret"
    Set-Content .env $envContent

    # Update api-client/.env
    if (Test-Path "api-client/.env") {
        $apiEnv = Get-Content "api-client/.env" -Raw
        $apiEnv = $apiEnv -replace 'WC_CONSUMER_KEY=.*', "WC_CONSUMER_KEY=$consumerKey"
        $apiEnv = $apiEnv -replace 'WC_CONSUMER_SECRET=.*', "WC_CONSUMER_SECRET=$consumerSecret"
        Set-Content "api-client/.env" $apiEnv
    }

    Write-Host "  Consumer Key:    $consumerKey" -ForegroundColor Green
    Write-Host "  Consumer Secret: $consumerSecret" -ForegroundColor Green
    Write-Host "  Saved to .env and api-client/.env" -ForegroundColor Gray
} else {
    Write-Host "  Could not auto-generate API keys. Generate them manually:" -ForegroundColor Yellow
    Write-Host "  WordPress Admin > WooCommerce > Settings > Advanced > REST API" -ForegroundColor Gray
}

# Step 7: Summary
Write-Host ""
Write-Host "========================================" -ForegroundColor Green
Write-Host "  Setup Complete!" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Green
Write-Host ""
Write-Host "  WordPress Site:    $WP_URL" -ForegroundColor Cyan
Write-Host "  WP Admin:          $WP_URL/wp-admin" -ForegroundColor Cyan
Write-Host "  phpMyAdmin:        http://localhost:8081" -ForegroundColor Cyan
Write-Host "  REST API Base:     $WP_URL/wp-json/wc/v3/" -ForegroundColor Cyan
Write-Host ""
Write-Host "  Admin user:        $WP_ADMIN" -ForegroundColor White
Write-Host "  Admin password:    $WP_PASS" -ForegroundColor White
Write-Host ""
Write-Host "  To test the API, run:" -ForegroundColor White
Write-Host "    cd api-client && npm install && node 01-list-products.js" -ForegroundColor Gray
Write-Host ""
