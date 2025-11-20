import { defineConfig, env } from 'prisma/config';

export default defineConfig({
    schema: 'src/infrastructure/prisma/schema.prisma',
    migrations: {
        path: 'src/infrastructure/prisma/migrations',
    },
    datasource: {
        url: env('PROCESSING_BACKEND_DATABASE_URL'),
        shadowDatabaseUrl: env('PROCESSING_BACKEND_LOCAL_SUPERUSER_POSTGRES_URL'),
    },
});
