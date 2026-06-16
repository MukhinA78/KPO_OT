CREATE FUNCTION [dbo].[shiftRight0] (
@xINT int,
@sINT int
)
RETURNS TABLE
WITH SCHEMABINDING
AS
RETURN
SELECT y =
CASE WHEN @xINT >= 0 THEN
-- Equivalent to right-shift with sign-extension
s.y
ELSE
-- Calculates (x >> s) + (2 << ~s)
-- then truncates bits 32-63 and casts back to INT
CAST(CAST(s.y + (POWER(CAST(2 AS BIGINT), (~@sINT & 0x1F) + 1)) AS BINARY(4)) AS INT)
END
FROM dbo.shiftRight(@xINT, @sINT) s
