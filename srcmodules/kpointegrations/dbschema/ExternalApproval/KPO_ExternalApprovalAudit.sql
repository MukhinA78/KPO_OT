CREATE TABLE KPO_ExternalApprovalAudit (
  ID bigint IDENTITY,
  sys_id nvarchar(10) NOT NULL,
  wf_id bigint NOT NULL,
  step_id bigint NOT NULL,
  event_date datetime NOT NULL DEFAULT (getdate()),
  event_id int NOT NULL,
  recipients nvarchar(1024) NOT NULL,
  cc nvarchar(1024) NULL,
  subject nvarchar(255) NOT NULL,
  body nvarchar(max) NOT NULL,
  additional_info nvarchar(1024) NULL,
  errMsg nvarchar(1024) NULL,
  answer int NULL,
  attachments nvarchar(1024) NULL,
  sender nvarchar(255) NULL,
  CONSTRAINT PK_KPO_ExternalApprovalAudit_ID PRIMARY KEY CLUSTERED (ID)
)
ON [PRIMARY]
TEXTIMAGE_ON [PRIMARY]
GO