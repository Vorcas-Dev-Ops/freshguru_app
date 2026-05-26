const { PrismaClient } = require('@prisma/client');
const { Pool } = require('pg');
const { PrismaPg } = require('@prisma/adapter-pg');
require('dotenv').config();

const pool = new Pool({ connectionString: process.env.DATABASE_URL });
const adapter = new PrismaPg(pool);
const prisma = new PrismaClient({ adapter });

async function main() {
  console.log('Seeding fully normalized B2B database...');

  // ---- 1. Create Homepage Sections & Categories ----
  const homepageSection = await prisma.catalog_home.create({
    data: {
      section_name: 'Homepage Categories'
    }
  });

  const categoryData = [
    { category_name: 'All Vegetables', category_slug: 'all-vegetables', category_image: 'all_vegetables.png', sort_order: 1 },
    { category_name: 'Price Drop', category_slug: 'price-drop', category_image: 'price_drop.png', sort_order: 2 },
    { category_name: 'Fresh Arrivals', category_slug: 'fresh-arrivals', category_image: 'fresh_arrivals.png', sort_order: 3 },
    { category_name: 'Leafy Vegetables', category_slug: 'leafy-vegetables', category_image: 'leafy_vegetables.png', sort_order: 4 },
    { category_name: 'Gourmet', category_slug: 'gourmet', category_image: 'gourmet.png', sort_order: 5 },
    { category_name: 'Seasonal Specials', category_slug: 'seasonal-specials', category_image: 'seasonal_specials.png', sort_order: 6 },
    { category_name: 'Organic Options', category_slug: 'organic-options', category_image: 'organic_options.png', sort_order: 7 },
  ];

  const categories = {};
  for (const cat of categoryData) {
    const created = await prisma.categories.create({
      data: {
        catalog_home_id: homepageSection.id,
        ...cat
      }
    });
    categories[cat.category_name] = created;
  }
  console.log(`✔ ${Object.keys(categories).length} categories created`);

  // ---- 2. Create Products ----
  const productData = [
    { product_name: 'Spinach Bundle', description: 'Fresh organic spinach bundle', price: 1.99, stock_available: 100, min_order_qty: 1, product_image: 'spinach.png' },
    { product_name: 'Organic Carrots', description: 'Farm fresh organic carrots', price: 2.50, stock_available: 80, min_order_qty: 1, product_image: 'organic_carrots.png' },
    { product_name: 'Imported Mushrooms', description: 'Premium gourmet mushrooms', price: 4.99, stock_available: 50, min_order_qty: 1, product_image: 'mushrooms.png' },
    { product_name: 'Fresh Mangoes', description: 'Seasonal fresh mangoes', price: 3.75, stock_available: 120, min_order_qty: 1, product_image: 'mangoes.png' },
    { product_name: 'Brown Eggs 12pk', description: 'Farm fresh brown eggs', price: 3.50, stock_available: 150, min_order_qty: 1, product_image: 'brown_eggs.png' },
  ];

  const products = {};
  for (const prod of productData) {
    const created = await prisma.products.create({ data: prod });
    products[prod.product_name] = created;
  }
  console.log(`✔ ${Object.keys(products).length} products created`);

  // ---- 3. Create Product Category Mappings ----
  const mappings = [
    { product: 'Spinach Bundle', category: 'All Vegetables' },
    { product: 'Spinach Bundle', category: 'Leafy Vegetables' },
    { product: 'Organic Carrots', category: 'Organic Options' },
    { product: 'Imported Mushrooms', category: 'Gourmet' },
    { product: 'Fresh Mangoes', category: 'Seasonal Specials' },
    { product: 'Fresh Mangoes', category: 'Fresh Arrivals' },
  ];

  for (const map of mappings) {
    await prisma.product_category_map.create({
      data: {
        product_id: products[map.product].id,
        category_id: categories[map.category].id
      }
    });
  }
  console.log(`✔ ${mappings.length} product-category mappings created`);

  console.log('\nSeeding completed successfully!');
  await prisma.$disconnect();
  await pool.end();
}

main().catch(err => {
  console.error('Error seeding database:', err);
  process.exit(1);
});
