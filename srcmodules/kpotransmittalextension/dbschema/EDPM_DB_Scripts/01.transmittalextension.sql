ALTER TABLE trans_recip_response ADD id BIGINT IDENTITY(1,1) NOT NULL
ALTER TABLE trans_recip_response ADD discipline NVARCHAR (64) NULL
ALTER TABLE trans_recip_response ADD reference NVARCHAR(MAX) NULL
ALTER TABLE trans_recip_response ADD comments_originator_id BIGINT NULL
ALTER TABLE trans_recip_response ADD comment_accepted BIGINT NULL
