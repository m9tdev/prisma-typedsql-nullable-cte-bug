# Prisma TypedSQL Nullable CTE Bug (PostgreSQL)

Minimal reproduction for a Prisma TypedSQL bug where recursive CTE results are incorrectly typed as nullable **on PostgreSQL only**.

## Bug Description

When using `@prisma/sql` (TypedSQL) with a recursive CTE on PostgreSQL, the generated TypeScript types incorrectly mark the result column as nullable (`string | null`) even though:

1. The source column (`id`) is a non-nullable primary key
2. The query explicitly filters with `WHERE id IS NOT NULL`

**Note:** This bug does NOT occur with SQLite - only PostgreSQL.

## Reproduction Steps

1. Clone this repo
2. Start a PostgreSQL database
3. Set `DATABASE_URL` environment variable
4. Run `npm install`
5. Run `npm run db:push` to create the schema
6. Run `npm run db:generate` to generate TypedSQL
7. Check `node_modules/.prisma/client/sql/getClientIdsWithDescendants.d.ts`

The pre-generated buggy output is included in `prisma/generated/sql/` for reference.

## SQL Query

```sql
-- @param $1:clientId The root client ID to start from
WITH RECURSIVE client_tree AS (
  SELECT id FROM "Client" WHERE id = $1
  UNION ALL
  SELECT c.id FROM "Client" c
  INNER JOIN client_tree ct ON c."parentId" = ct.id
)
SELECT id FROM client_tree WHERE id IS NOT NULL;
```

## Actual Generated Type (PostgreSQL)

```typescript
export type Result = {
  id: string | null  // ❌ Incorrect - should not be nullable
}
```

## Expected Generated Type

```typescript
export type Result = {
  id: string  // ✅ Should be non-nullable
}
```

## SQLite Comparison

When using the same schema and query with SQLite, the type is correctly generated:

```typescript
export type Result = {
  id: string  // ✅ Correct on SQLite
}
```

## Why This Is Incorrect

1. `Client.id` is a non-nullable primary key (`String @id`)
2. The final `SELECT` includes `WHERE id IS NOT NULL`
3. A recursive CTE over a non-nullable column cannot produce null IDs

## Environment

- Prisma: 7.2.0
- PostgreSQL: 17
- Node.js: 24
