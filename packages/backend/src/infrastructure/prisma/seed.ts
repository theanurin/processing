import { PrismaPg } from '@prisma/adapter-pg';

import { PrismaClient } from '#prisma-client';

async function main(): Promise<void> {
  const { PROCESSING_BACKEND_DATABASE_URL: PROCESSING_BACKEND_DATABASE_URL_STR } = process.env;
  if (!PROCESSING_BACKEND_DATABASE_URL_STR) {
    console.error('PROCESSING_BACKEND_DATABASE_URL is missing');
    process.exit(127);
  }
  let PROCESSING_BACKEND_DATABASE_URL: URL;
  try {
    PROCESSING_BACKEND_DATABASE_URL = new URL(PROCESSING_BACKEND_DATABASE_URL_STR);
  } catch (e) {
    console.error('PROCESSING_BACKEND_DATABASE_URL has bad value.');
    console.debug(e);
    process.exit(126);
  }

  const adapter = new PrismaPg({ connectionString: PROCESSING_BACKEND_DATABASE_URL.toString() });
  const prisma = new PrismaClient({ adapter });

  try {
    await prisma.$connect();

    await seed(prisma);
  } finally {
    prisma.$disconnect();
  }
}

main()
  .catch((e) => {
    console.error(e);
    process.exit(1);
  });

async function seed(prisma: PrismaClient): Promise<void> {
  await createMerchant(prisma, {
    description: 'Apteka24 example.org',
  });
}

async function createMerchant(
  prisma: PrismaClient,
  opts: {
    readonly description: string;
  },
): Promise<void> {
  const existingMerchant = await prisma.merchant.findFirst({ where: { description: opts.description } });
  if (existingMerchant) {
    return;
  }

  const now: Date = new Date();

  await prisma.merchant.create({
    data: {
      createdAt: now,
      enabled: true,
      description: opts.description,
      instruments:
      {
        create: {
          createdAt: now,
          description: "Default instrument",
          instrumentLimits: {
            create: {
              activatedAt: now,
              limit: {
                create: {
                  createdAt: now,
                  body: {
                    // TBD
                  }
                }
              }
            },
          },
          instrumentCommissions: {
            create: {
              activatedAt: now,
              commission: {
                create: {
                  createdAt: now,
                  body: {
                    // TBD
                  }
                }
              }
            }
          },
        }
      }
    }
  });
}
