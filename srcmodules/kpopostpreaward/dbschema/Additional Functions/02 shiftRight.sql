CREATE FUNCTION [dbo].[shiftRight] (
@xINT int,
@sINT int
)
RETURNS TABLE
WITH SCHEMABINDING
AS
RETURN
SELECT y = 
CASE WHEN @xINT >= 0 THEN
-- Equivalent to x / 2^s
CAST(@xINT / p.pow AS INT)
ELSE
-- Go positive, shift, then go back to negative
CAST(~(~@xINT / p.pow) AS INT)
END
FROM (
-- 2^31 will overflow, cast to BIGINT
SELECT pow = POWER(CAST(2 AS BIGINT), @sINT & 0x1F) -- Wrap around 31
) p