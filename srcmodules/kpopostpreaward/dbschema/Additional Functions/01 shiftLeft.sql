CREATE FUNCTION [dbo].[shiftLeft] (
@xINT int,
@sINT int
)
RETURNS TABLE
WITH SCHEMABINDING
AS
RETURN
SELECT
-- Equivalent to x * 2^s
-- Truncate bits 32-63 and cast back to INT
y = CAST(CAST(@xINT * p.pow AS BINARY(4)) AS INT)
FROM (
-- 2^31 will overflow, cast to BIGINT
SELECT pow = POWER(CAST(2 AS BIGINT), @sINT & 0x1F) -- Wrap around 31
) p
