-- CreateEnum
CREATE TYPE "Platform" AS ENUM ('IOS', 'ANDROID', 'WEB');

-- CreateEnum
CREATE TYPE "OrderStatus" AS ENUM ('PENDING', 'CONFIRMED', 'PROCESSING', 'SHIPPED', 'DELIVERED', 'CANCELLED');

-- CreateEnum
CREATE TYPE "PaymentMethod" AS ENUM ('CASH', 'CARD', 'WALLET', 'UPI');

-- CreateEnum
CREATE TYPE "PaymentStatus" AS ENUM ('PENDING', 'SUCCESS', 'FAILED', 'REFUNDED');

-- CreateEnum
CREATE TYPE "ReferralStatus" AS ENUM ('PENDING', 'COMPLETED', 'EXPIRED');

-- CreateEnum
CREATE TYPE "TransactionType" AS ENUM ('CREDIT', 'DEBIT');

-- CreateEnum
CREATE TYPE "SupportStatus" AS ENUM ('OPEN', 'IN_PROGRESS', 'RESOLVED', 'CLOSED');

-- CreateEnum
CREATE TYPE "SupportPriority" AS ENUM ('LOW', 'MEDIUM', 'HIGH', 'URGENT');

-- CreateTable
CREATE TABLE "AUTH" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "users_id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "auth_id" UUID NOT NULL,
    "mobile_number" VARCHAR(20) NOT NULL,
    "name" VARCHAR(100),
    "email" VARCHAR(100),
    "is_active" BOOLEAN NOT NULL DEFAULT true,
    "created_at" TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "user_roles_id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "user_roles_auth_id" UUID NOT NULL,
    "role_name" VARCHAR(50) NOT NULL,
    "assigned_at" TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "device_tokens_id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "device_tokens_auth_id" UUID NOT NULL,
    "token" VARCHAR(255) NOT NULL,
    "platform" VARCHAR(50) NOT NULL,
    "refresh_tokens_id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "refresh_tokens_auth_id" UUID NOT NULL,
    "refresh_tokens_token" VARCHAR(255) NOT NULL,
    "expires_at" TIMESTAMP(6) NOT NULL,

    CONSTRAINT "AUTH_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "Carts" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "cart_id" UUID NOT NULL,
    "auth_id" UUID NOT NULL,
    "created_at" TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "Cart_id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "cart_items_id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "cart_items_cart_id" UUID NOT NULL,
    "product_id" UUID NOT NULL,
    "quantity" INTEGER NOT NULL DEFAULT 1,

    CONSTRAINT "Carts_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "Catalog_Home" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "section_name" VARCHAR(100) NOT NULL,
    "created_at" TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "product_category_map_id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "product_id" UUID NOT NULL,
    "category_id" UUID NOT NULL,
    "product_category_map_created_at" TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "categories_id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "catalog_home_id" UUID NOT NULL,
    "category_name" VARCHAR(100) NOT NULL,
    "category_slug" VARCHAR(100) NOT NULL,
    "category_image" TEXT,
    "sort_order" INTEGER NOT NULL DEFAULT 0,
    "is_active" BOOLEAN NOT NULL DEFAULT true,
    "categories_created_at" TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "Catalog_Home_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "Orders" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "invoices_id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "order_id" UUID NOT NULL,
    "customer_auth_id" UUID NOT NULL,
    "vendor_profile_id" UUID NOT NULL,
    "invoice_number" VARCHAR(50) NOT NULL,
    "subtotal" DECIMAL(10,2) NOT NULL,
    "discount" DECIMAL(10,2) NOT NULL DEFAULT 0,
    "tax" DECIMAL(10,2) NOT NULL DEFAULT 0,
    "total" DECIMAL(10,2) NOT NULL,
    "status" VARCHAR(50) NOT NULL,
    "previous_balance_carried" DECIMAL(10,2) NOT NULL DEFAULT 0,
    "grand_total_due" DECIMAL(10,2) NOT NULL,
    "created_at" TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "invoice_items_id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "invoice_items_order_id" UUID NOT NULL,
    "product_id" UUID NOT NULL,
    "product_name" VARCHAR(255) NOT NULL,
    "quantity" INTEGER NOT NULL,
    "qty_delivered" INTEGER NOT NULL,
    "price" DECIMAL(10,2) NOT NULL,
    "invoice_items_total" DECIMAL(10,2) NOT NULL,
    "driver_adjustment_reason" TEXT,
    "payment_transactions_id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "payment_transactions_order_id" UUID NOT NULL,
    "amount" DECIMAL(10,2) NOT NULL,
    "payment_method" VARCHAR(50) NOT NULL,
    "payment_transactions_status" VARCHAR(50) NOT NULL,
    "transaction_reference" VARCHAR(100) NOT NULL,
    "payment_transactions_created_at" TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "Orders_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "Reorder" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "reorder_template_items_id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "reorder_id" UUID NOT NULL,
    "product_id" UUID NOT NULL,
    "quantity" INTEGER NOT NULL,
    "reorder_templates_id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "reorder_templates_reorder_id" UUID NOT NULL,
    "auth_id" UUID NOT NULL,
    "name" VARCHAR(100) NOT NULL,
    "created_at" TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "Reorder_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "Rewards" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "reward_coins_id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "rewards_id" UUID NOT NULL,
    "auth_id" UUID NOT NULL,
    "coin_balance" INTEGER NOT NULL DEFAULT 0,
    "reward_vouchers_id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "reward_vouchers_rewards_id" UUID NOT NULL,
    "reward_vouchers_auth_id" UUID NOT NULL,
    "code" VARCHAR(50) NOT NULL,
    "description" TEXT,
    "value" DECIMAL(10,2) NOT NULL,
    "min_spend" DECIMAL(10,2) NOT NULL DEFAULT 0,
    "expires_at" TIMESTAMP(6) NOT NULL,
    "is_active" BOOLEAN NOT NULL DEFAULT true,
    "created_at" TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "referrals_id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "referrals_rewards_id" UUID NOT NULL,
    "referrer_id" UUID NOT NULL,
    "referee_id" UUID NOT NULL,
    "status" VARCHAR(50) NOT NULL,
    "reward_given" BOOLEAN NOT NULL DEFAULT false,
    "referrals_created_at" TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "coin_transactions_id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "coin_transactions_rewards_id" UUID NOT NULL,
    "coin_transactions_auth_id" UUID NOT NULL,
    "amount" INTEGER NOT NULL,
    "type" VARCHAR(50) NOT NULL,
    "reference_id" VARCHAR(100),
    "coin_transactions_description" TEXT,
    "coin_transactions_created_at" TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "Rewards_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "Wallet" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "wallet_transactions_id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "wallet_id" UUID NOT NULL,
    "auth_id" UUID NOT NULL,
    "amount" DECIMAL(10,2) NOT NULL,
    "type" VARCHAR(50) NOT NULL,
    "description" TEXT,
    "created_at" TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "vendor_wallet_id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "vendor_profile_id" UUID NOT NULL,
    "wallet_balance" DECIMAL(10,2) NOT NULL DEFAULT 0,

    CONSTRAINT "Wallet_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "Notifications" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "notifications_id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "notifications_notifications_id" UUID NOT NULL,
    "auth_id" UUID NOT NULL,
    "title" VARCHAR(255) NOT NULL,
    "message" TEXT NOT NULL,
    "read" BOOLEAN NOT NULL DEFAULT false,
    "created_at" TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "Notifications_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "Support" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "support_messages_id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "support_id" UUID NOT NULL,
    "ticket_id" UUID NOT NULL,
    "sender_id" UUID NOT NULL,
    "message" TEXT NOT NULL,
    "created_at" TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "support_tickets_id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "support_tickets_support_id" UUID NOT NULL,
    "auth_id" UUID NOT NULL,
    "subject" VARCHAR(255) NOT NULL,
    "description" TEXT NOT NULL,
    "status" VARCHAR(50) NOT NULL,
    "priority" VARCHAR(50) NOT NULL,
    "support_tickets_created_at" TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "Support_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "products" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "product_name" VARCHAR(255) NOT NULL,
    "description" TEXT,
    "price" DECIMAL(10,2) NOT NULL,
    "stock_available" INTEGER NOT NULL DEFAULT 0,
    "min_order_qty" INTEGER NOT NULL DEFAULT 1,
    "product_image" TEXT,
    "is_active" BOOLEAN NOT NULL DEFAULT true,
    "created_at" TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "vendor_profile_id" UUID NOT NULL,

    CONSTRAINT "products_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "vendors" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "vendors_id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "vendor_profile_id" UUID NOT NULL,
    "auth_id" UUID NOT NULL,
    "business_name" VARCHAR(255) NOT NULL,
    "email" VARCHAR(100),
    "phone" VARCHAR(20),
    "shop_image" TEXT,
    "is_approved" BOOLEAN NOT NULL DEFAULT false,
    "vendors_created_at" TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "vendor_addresses_id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "vendor_addresses_vendor_profile_id" UUID NOT NULL,
    "address_line1" VARCHAR(255),
    "address_line2" VARCHAR(255),
    "city" VARCHAR(100),
    "state" VARCHAR(100),
    "postal_code" VARCHAR(20),
    "latitude" DECIMAL(10,6),
    "longitude" DECIMAL(10,6),
    "Vendor_profile_id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "phone_number" VARCHAR(15),

    CONSTRAINT "vendors_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE UNIQUE INDEX "vendors_vendor_profile_id_key" ON "vendors"("vendor_profile_id");

-- AddForeignKey
ALTER TABLE "products" ADD CONSTRAINT "products_vendor_profile_id_fkey" FOREIGN KEY ("vendor_profile_id") REFERENCES "vendors"("vendor_profile_id") ON DELETE RESTRICT ON UPDATE CASCADE;
