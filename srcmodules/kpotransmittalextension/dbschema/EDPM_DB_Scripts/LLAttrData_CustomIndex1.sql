CREATE NONCLUSTERED INDEX [CustomIndex1]
ON [dbo].[LLAttrData] ([AttrID])
INCLUDE ([ID],[ValInt])
