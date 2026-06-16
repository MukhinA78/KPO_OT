
INSERT SAPDM_PARAMETERS(PARAMTYPE, PARAMNAME, DESCRIPTION, showInAttr, showInSearch) VALUES (N'Global', N'ExternalApprovalAttachFolder', N'Корневая папка для сохранения аттачментов из писем пользователей', 1, 1)
GO

INSERT SAPDM_SETTINGS(COMPANY_ID, [KEY], VALUE, showInAttr, showInSearch) VALUES (-1, (select sp.SYSTEM_ID from SAPDM_PARAMETERS sp where sp.PARAMNAME = 'ExternalApprovalAttachFolder'), N'8656681', 1, 1)
GO