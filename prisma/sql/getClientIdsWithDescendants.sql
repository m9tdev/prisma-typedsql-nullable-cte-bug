-- @param $1:clientId The root client ID to start from
WITH RECURSIVE client_tree AS (
  SELECT id FROM "Client" WHERE id = $1
  UNION ALL
  SELECT c.id FROM "Client" c
  INNER JOIN client_tree ct ON c."parentId" = ct.id
)
SELECT id FROM client_tree WHERE id IS NOT NULL;
