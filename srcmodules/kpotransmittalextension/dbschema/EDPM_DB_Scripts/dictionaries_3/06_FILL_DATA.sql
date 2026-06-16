
DECLARE @tmp_KPO_EDPM_DisciplineEngineers TABLE(
	Attr_Discipline NVARCHAR(100), 
	Attr_Engineers nvarchar(100) NOT NULL,
	Attr_SharedMail nvarchar(50) NOT NULL,
	showInAttr int, 
	showInSearch int
)
INSERT @tmp_KPO_EDPM_DisciplineEngineers SELECT N'PDD - Execution Manager', N'trm1;trm2', N'gagari@kpo.kz', 1, 1
INSERT @tmp_KPO_EDPM_DisciplineEngineers SELECT N'PDD - Engineering Coordinator', N'cc1;approver1', N'gagari@kpo.kz', 1, 1
INSERT @tmp_KPO_EDPM_DisciplineEngineers SELECT N'PDD - Engineering Manager', N'trm1;trm2', N'gagari@kpo.kz', 1, 1
INSERT @tmp_KPO_EDPM_DisciplineEngineers SELECT N'PDD - Project Services', N'cc1;approver1', N'gagari@kpo.kz', 1, 1
INSERT @tmp_KPO_EDPM_DisciplineEngineers SELECT N'PDD - Interface and Integration Manager', N'trm1;trm2', N'gagari@kpo.kz', 1, 1
INSERT @tmp_KPO_EDPM_DisciplineEngineers SELECT N'Construction Management (KEP)', N'cc1;approver1', N'gagari@kpo.kz', 1, 1
INSERT @tmp_KPO_EDPM_DisciplineEngineers SELECT N'PED - Project Control', N'trm1;trm2', N'gagari@kpo.kz', 1, 1
INSERT @tmp_KPO_EDPM_DisciplineEngineers SELECT N'Construction Management (GPD)', N'cc1;approver1', N'gagari@kpo.kz', 1, 1
INSERT @tmp_KPO_EDPM_DisciplineEngineers SELECT N'Construction Management (4IC)', N'trm1;trm2', N'gagari@kpo.kz', 1, 1
INSERT @tmp_KPO_EDPM_DisciplineEngineers SELECT N'Construction Management (KGDBN)', N'cc1;approver1', N'gagari@kpo.kz', 1, 1
INSERT @tmp_KPO_EDPM_DisciplineEngineers SELECT N'PED - HSE', N'trm1;trm2', N'gagari@kpo.kz', 1, 1
INSERT @tmp_KPO_EDPM_DisciplineEngineers SELECT N'PED - Qauality', N'cc1;approver1', N'gagari@kpo.kz', 1, 1
INSERT @tmp_KPO_EDPM_DisciplineEngineers SELECT N'PED - Engineering Execution Manager', N'trm1;trm2', N'gagari@kpo.kz', 1, 1
INSERT @tmp_KPO_EDPM_DisciplineEngineers SELECT N'PED - Civil', N'cc1;approver1', N'gagari@kpo.kz', 1, 1
INSERT @tmp_KPO_EDPM_DisciplineEngineers SELECT N'PED - Electrical', N'trm1;trm2', N'gagari@kpo.kz', 1, 1
INSERT @tmp_KPO_EDPM_DisciplineEngineers SELECT N'PED - Mechanical & Piping', N'cc1;approver1', N'gagari@kpo.kz', 1, 1
INSERT @tmp_KPO_EDPM_DisciplineEngineers SELECT N'PED - Instrumentation', N'trm1;trm2', N'gagari@kpo.kz', 1, 1
INSERT @tmp_KPO_EDPM_DisciplineEngineers SELECT N'PED - Process', N'cc1;approver1', N'gagari@kpo.kz', 1, 1
INSERT @tmp_KPO_EDPM_DisciplineEngineers SELECT N'PED - Pipeline', N'trm1;trm2', N'gagari@kpo.kz', 1, 1
INSERT @tmp_KPO_EDPM_DisciplineEngineers SELECT N'PED - Welding', N'cc1;approver1', N'gagari@kpo.kz', 1, 1
INSERT @tmp_KPO_EDPM_DisciplineEngineers SELECT N'PED - Technical Safety', N'trm1;trm2', N'gagari@kpo.kz', 1, 1
INSERT @tmp_KPO_EDPM_DisciplineEngineers SELECT N'PED - Interface and Integration Manager', N'cc1;approver1', N'gagari@kpo.kz', 1, 1
INSERT @tmp_KPO_EDPM_DisciplineEngineers SELECT N'PED - Central DCC', N'trm1;trm2', N'gagari@kpo.kz', 1, 1
INSERT @tmp_KPO_EDPM_DisciplineEngineers SELECT N'Ops - Operations Readiness & Assurnance', N'cc1;approver1', N'gagari@kpo.kz', 1, 1
INSERT @tmp_KPO_EDPM_DisciplineEngineers SELECT N'Maintenance - Instrument Supretendent', N'trm1;trm2', N'gagari@kpo.kz', 1, 1
INSERT @tmp_KPO_EDPM_DisciplineEngineers SELECT N'Maintenance - Plant Integrity Assurance Supretendent', N'cc1;approver1', N'gagari@kpo.kz', 1, 1
INSERT @tmp_KPO_EDPM_DisciplineEngineers SELECT N'Maintenance - Electrical Supretendent', N'trm1;trm2', N'gagari@kpo.kz', 1, 1
INSERT @tmp_KPO_EDPM_DisciplineEngineers SELECT N'Maintenance - Mechanical Supretendent', N'cc1;approver1', N'gagari@kpo.kz', 1, 1
INSERT @tmp_KPO_EDPM_DisciplineEngineers SELECT N'PED - Permits, Licenses & Approvals', N'cc1;approver1', N'gagari@kpo.kz', 1, 1

MERGE INTO KPO_EDPM_DisciplineEngineers wt
	USING @tmp_KPO_EDPM_DisciplineEngineers t
	ON wt.Attr_Discipline = t.Attr_Discipline
	WHEN MATCHED THEN 
		UPDATE SET 
			wt.Attr_Engineers = t.Attr_Engineers,
			wt.Attr_SharedMail = t.Attr_SharedMail,
			wt.showInAttr = t.showInAttr,
			wt.showInSearch = t.showInSearch
	WHEN NOT MATCHED THEN
		INSERT (Attr_Discipline, Attr_Engineers, Attr_SharedMail, showInAttr, showInSearch) 
		VALUES (t.Attr_Discipline, t.Attr_Engineers, t.Attr_SharedMail, t.showInAttr, t.showInSearch); 
