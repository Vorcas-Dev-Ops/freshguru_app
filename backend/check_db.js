const { PrismaClient } = require('@prisma/client'); 
const prisma = new PrismaClient(); 

async function main() { 
  const prods = await prisma.products.findMany({
    where: {
      productName: {
        in: ['Fresh Seeded Watermelon', 'Fresh Red Lychees']
      }
    }
  }); 
  for(let p of prods) { 
    console.log(p.productName, p.productImage ? p.productImage.length : 'null'); 
    console.log("Starts with:", p.productImage ? p.productImage.substring(0, 50) : '');
  } 
} 
main().catch(console.error).finally(()=>prisma.$disconnect());
