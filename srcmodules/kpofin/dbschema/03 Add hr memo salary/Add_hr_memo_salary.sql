ALTER TABLE dbo.KPO_FIN_CategoriesOfMemo
  ADD  Attr_TrSlApproval bit NULL DEFAULT (0)
GO

UPDATE KPO_FIN_CategoriesOfMemo SET Attr_TrSlApproval = CONVERT(bit, 'False')
GO

UPDATE KPO_FIN_CategoriesOfMemo SET showInAttr = 0, showInSearch = 0 WHERE Attr_MemoType = N'HR memorandums' AND Attr_MemoCategory = N'Final payment to Employee'
UPDATE KPO_FIN_CategoriesOfMemo SET showInAttr = 0, showInSearch = 0 WHERE Attr_MemoType = N'HR memorandums' AND Attr_MemoCategory = N'Monthly Salary of employees'
GO

INSERT KPO_FIN_Memo_Types(Attr_MemoType, showInAttr, showInSearch) VALUES (N'HR memorandums (Salary)', 1, 1)
GO

INSERT KPO_FIN_CategoriesOfMemo(Attr_MemoType, Attr_MemoCategory, Attr_FCApproval, Attr_APApproval, Attr_FAApproval, Attr_TrApproval, showInAttr, showInSearch, Attr_TrSlApproval) VALUES (N'HR memorandums (Salary)', N'Final payment to Employee', CONVERT(bit, 'False'), CONVERT(bit, 'False'), CONVERT(bit, 'False'), CONVERT(bit, 'False'), 1, 1, CONVERT(bit, 'True'))
INSERT KPO_FIN_CategoriesOfMemo(Attr_MemoType, Attr_MemoCategory, Attr_FCApproval, Attr_APApproval, Attr_FAApproval, Attr_TrApproval, showInAttr, showInSearch, Attr_TrSlApproval) VALUES (N'HR memorandums (Salary)', N'Monthly Salary of employees', CONVERT(bit, 'False'), CONVERT(bit, 'False'), CONVERT(bit, 'False'), CONVERT(bit, 'False'), 1, 1, CONVERT(bit, 'True'))
INSERT KPO_FIN_CategoriesOfMemo(Attr_MemoType, Attr_MemoCategory, Attr_FCApproval, Attr_APApproval, Attr_FAApproval, Attr_TrApproval, showInAttr, showInSearch, Attr_TrSlApproval) VALUES (N'HR memorandums (Salary)', N'Vacation advance', CONVERT(bit, 'False'), CONVERT(bit, 'False'), CONVERT(bit, 'False'), CONVERT(bit, 'False'), 1, 1, CONVERT(bit, 'True'))
INSERT KPO_FIN_CategoriesOfMemo(Attr_MemoType, Attr_MemoCategory, Attr_FCApproval, Attr_APApproval, Attr_FAApproval, Attr_TrApproval, showInAttr, showInSearch, Attr_TrSlApproval) VALUES (N'HR memorandums (Salary)', N'Loans, Social Aid and/or advances', CONVERT(bit, 'False'), CONVERT(bit, 'False'), CONVERT(bit, 'False'), CONVERT(bit, 'False'), 1, 1, CONVERT(bit, 'True'))
GO

INSERT KPO_FIN_Memo_MenagersRoles(Attr_Abriviature, showInAttr, showInSearch) VALUES (N'TrSl', 1, 1)
GO