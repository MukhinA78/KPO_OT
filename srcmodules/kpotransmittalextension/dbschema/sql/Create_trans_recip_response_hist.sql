CREATE TABLE [dbo].[trans_recip_response_hist](
	[id] [bigint] NOT NULL,
	[response] [nvarchar](max) NULL,
	[response_ip] [nvarchar](max) NULL,
	[reference] [nvarchar](max) NULL,
	[comment_originator_id] [bigint] NULL,
	[receipt_time] [datetime] NULL
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO