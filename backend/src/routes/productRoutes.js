const express = require('express');
const router = express.Router();
const {
    getProducts,
    getProductById,
    getCategories,
    getProductsByCategory,
} = require('../controllers/productController');
const { protect } = require('../middleware/authMiddleware');

router.get('/', getProducts);
router.get('/categories', getCategories);
router.get('/category/:slug', getProductsByCategory);
router.get('/:id', getProductById);

module.exports = router;

