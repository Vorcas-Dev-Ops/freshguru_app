const asyncHandler = require('express-async-handler');
const prisma = require('../config/prisma');

// @desc    Get all products
// @route   GET /api/products
// @access  Protected
const getProducts = asyncHandler(async (req, res) => {
    const products = await prisma.products.findMany({
        where: { isActive: true }
    });

    const mappings = await prisma.catalogHomeProducts.findMany({
        include: {
            catalogHome: true
        }
    });

    const formattedProducts = products.map(product => {
        const productMappings = mappings.filter(m => m.productId === product.id && m.catalogHome.isActive);
        
        return {
            id: product.id,
            name: product.productName,
            product_name: product.productName,
            description: product.description,
            price: parseFloat(product.price),
            stock_available: product.stockAvailable,
            min_order_qty: product.minOrderQty,
            product_image: product.productImage,
            is_active: product.isActive,
            created_at: product.createdAt,
            categories: productMappings.map(m => ({
                id: m.catalogHome.id,
                category_name: m.catalogHome.categoryName,
                category_slug: m.catalogHome.categorySlug,
                category_image: m.catalogHome.categoryImage
            }))
        };
    });

    res.json(formattedProducts);
});

// @desc    Get product by ID
// @route   GET /api/products/:id
// @access  Protected
const getProductById = asyncHandler(async (req, res) => {
    const product = await prisma.products.findUnique({
        where: { id: req.params.id }
    });

    if (product) {
        const mappings = await prisma.catalogHomeProducts.findMany({
            where: { productId: product.id },
            include: { catalogHome: true }
        });
        
        const activeCategories = mappings
            .filter(m => m.catalogHome.isActive)
            .map(m => ({
                id: m.catalogHome.id,
                category_name: m.catalogHome.categoryName,
                category_slug: m.catalogHome.categorySlug,
                category_image: m.catalogHome.categoryImage
            }));

        res.json({
            id: product.id,
            name: product.productName,
            product_name: product.productName,
            description: product.description,
            price: parseFloat(product.price),
            stock_available: product.stockAvailable,
            min_order_qty: product.minOrderQty,
            product_image: product.productImage,
            is_active: product.isActive,
            created_at: product.createdAt,
            categories: activeCategories
        });
    } else {
        res.status(404);
        throw new Error('Product not found');
    }
});

// @desc    Get all categories with products
// @route   GET /api/products/categories
// @access  Protected
const getCategories = asyncHandler(async (req, res) => {
    const categories = await prisma.catalogHome.findMany({
        where: { isActive: true },
        orderBy: { sortOrder: 'asc' },
        include: {
            products: true // Gets CatalogHomeProducts array
        }
    });

    // Fetch active products for efficient lookup
    const activeProducts = await prisma.products.findMany({
        where: { isActive: true }
    });

    const formatted = categories.map(cat => {
        const categoryProducts = cat.products
            .map(mapping => activeProducts.find(p => p.id === mapping.productId))
            .filter(p => p != null)
            .map(p => ({
                id: p.id,
                product_name: p.productName,
                description: p.description,
                price: parseFloat(p.price),
                stock_available: p.stockAvailable,
                min_order_qty: p.minOrderQty,
                product_image: p.productImage
            }));

        return {
            id: cat.id,
            category_name: cat.categoryName,
            category_slug: cat.categorySlug,
            category_image: cat.categoryImage,
            sort_order: cat.sortOrder,
            products: categoryProducts
        };
    });

    res.json(formatted);
});

// @desc    Get products by category slug
// @route   GET /api/products/category/:slug
// @access  Protected
const getProductsByCategory = asyncHandler(async (req, res) => {
    const category = await prisma.catalogHome.findFirst({
        where: { categorySlug: req.params.slug, isActive: true },
        include: {
            products: true
        }
    });

    if (!category) {
        res.status(404);
        throw new Error('Category not found');
    }

    const activeProducts = await prisma.products.findMany({
        where: { isActive: true }
    });

    const products = category.products
        .map(mapping => activeProducts.find(p => p.id === mapping.productId))
        .filter(p => p != null)
        .map(p => ({
            id: p.id,
            product_name: p.productName,
            description: p.description,
            price: parseFloat(p.price),
            stock_available: p.stockAvailable,
            min_order_qty: p.minOrderQty,
            product_image: p.productImage
        }));

    res.json({
        category: {
            id: category.id,
            category_name: category.categoryName,
            category_slug: category.categorySlug,
            category_image: category.categoryImage
        },
        products
    });
});

module.exports = {
    getProducts,
    getProductById,
    getCategories,
    getProductsByCategory,
};
