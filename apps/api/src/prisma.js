import { PrismaClient } from "@prisma/client";

const globalForPrisma = globalThis;

export const prisma =
  globalForPrisma.__kampusBitePrisma ?? new PrismaClient();

globalForPrisma.__kampusBitePrisma = prisma;
