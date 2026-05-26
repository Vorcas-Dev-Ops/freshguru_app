/*
  Warnings:

  - You are about to drop the column `vendor_profile_id` on the `products` table. All the data in the column will be lost.
  - You are about to drop the `Catalog_Home` table. If the table is not empty, all the data it contains will be lost.

*/
-- DropForeignKey
ALTER TABLE "products" DROP CONSTRAINT "products_vendor_profile_id_fkey";

-- AlterTable
ALTER TABLE "products" DROP COLUMN "vendor_profile_id";

-- DropTable
DROP TABLE "Catalog_Home";

-- CreateTable
CREATE TABLE "catalog_home" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "category_name" VARCHAR(100) NOT NULL,
    "category_slug" VARCHAR(100) NOT NULL,
    "category_image" TEXT,
    "sort_order" INTEGER NOT NULL DEFAULT 0,
    "is_active" BOOLEAN NOT NULL DEFAULT true,
    "created_at" TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "catalog_home_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "catalog_home_products" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "catalog_home_id" UUID NOT NULL,
    "product_id" UUID NOT NULL,
    "created_at" TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "catalog_home_products_pkey" PRIMARY KEY ("id")
);

-- AddForeignKey
ALTER TABLE "catalog_home_products" ADD CONSTRAINT "catalog_home_products_catalog_home_id_fkey" FOREIGN KEY ("catalog_home_id") REFERENCES "catalog_home"("id") ON DELETE CASCADE ON UPDATE CASCADE;
