package TLDOCNUMBERING

public object Utils inherits TLDOCNUMBERING::TLdocnumberingRoot

	// Build Complete Number using template
	public function String BuildCompleteNumber( \
			String 		template, \
			RecArray 	attrValues, \
			Integer		sequenceNo, \
			Integer		seqNoFullLen, \
			Boolean		useSequenceNo, \
			Integer		subDrawing )
		
		String		completeNumber, parAttrID
		Integer		i
		
		completeNumber = template
		
		for i = 1 to Length( attrValues )
			
			parAttrID = "{" + Str.ValueToString( attrValues[i].ID ) + "}"
			if ( IsDefined( Str.LocateI( completeNumber, parAttrID ) ) )
				completeNumber = Str.Replace( completeNumber, parAttrID, IsDefined(attrValues[i].Value) ? attrValues[i].Value : '?' )
			end
		end
		
		if useSequenceNo
			
			if ( IsDefined( Str.LocateI( completeNumber, "{SN}" ) ) )
				completeNumber = Str.Replace( completeNumber, "{SN}", .FillWithZero( sequenceNo, seqNoFullLen ) )
			end
		end
		
		if ( IsDefined( Str.LocateI( completeNumber, "{SD}" ) ) )
			
			if subDrawing > 0
				completeNumber = Str.Replace( completeNumber, "{SD}", "-" + .FillWithZero( subDrawing, 2 ) )
			else
				completeNumber = Str.Replace( completeNumber, "{SD}", "" )
			end
		end
		
		return completeNumber
	end

	// Fill with zero characters: (13, 5) => '00013'
	public function String FillWithZero( Integer number, Integer totalLen )
		String ret, sNumber
		Integer len
		
		// Convert number to string
		sNumber = Str.ValueToString( number )
		
		if ( totalLen > 0 )
			// Get string length
			len = Str.ByteLength( sNumber )
			if (len < totalLen)
				// Add "0"
				ret = Str.Format("%1%2", Str.Set(totalLen - len, "0"), sNumber)
			else
				ret = sNumber
			end
		else
			ret = sNumber
		end
		
		return ret
	end
	
	public function Assoc CheckSequenceNumberUniquenessAndSave( \
		Object 		prgCtx, \
		Integer 	attrId, \
		Integer 	categoryId, \
		Integer 	objId, \
		Integer		seqNum, \
		Integer		subDrawing, \
		RecArray	selectedAttrValues )
		
		Assoc		retVal = Assoc.CreateAssoc()
		Object		dbConnect = prgCtx.fDbConnect
		String		query
		Integer		i
		
		//query = "set transaction isolation level serializable; " + \
		query = "set transaction isolation level repeatable read; " + \
				"begin tran; " + \
				"declare @SeqId bigint; " + \
				"declare @DataId bigint = " + Str.ValueToString( objId ) + "; " + \
				"declare @SeqNo bigint = " + Str.ValueToString( seqNum ) + "; " + \
				"declare @SubDrawing bigint = " + Str.ValueToString( subDrawing ) + "; " + \
				"declare @CategoryId bigint = " + Str.ValueToString( categoryId ) + "; " + \
				"declare @AttributeId bigint = " + Str.ValueToString( attrId ) + "; "
				//"select @SeqId = Id from CN_Sequences where CategoryId = @CategoryId and AttributeId = @AttributeId and DataId = @DataId; "
		
		query += "if not exists( "
		query += "	select 1 from CN_Sequences s with (updlock) "
		
		for i = 1 to Length( selectedAttrValues )
			if ( selectedAttrValues[i].Key == 1 )
				query += "	join CN_Attributes q" + Str.ValueToString( i ) + " on q" + Str.ValueToString( i ) + ".SequenceId = s.Id and q" + Str.ValueToString( i ) + ".AttributeId = " + Str.ValueToString(selectedAttrValues[i].ID)
				query += "		and q" + Str.ValueToString( i ) + ".AttributeValue " + (IsDefined(selectedAttrValues[i].Value) ? "= N'" + selectedAttrValues[i].Value + "' " : " is null ")
			end
		end
		
		query += "	where s.CategoryId = @CategoryId and s.AttributeId = @AttributeId and s.DataId <> @DataId "
		
		if (seqNum > 0)
			query += " and s.SequenceNo = @SeqNo) "
		else
			query += " and 1 = 1) "
		end
		
		query += "begin "
		query += "	select @SeqId = Id from CN_Sequences where CategoryId = @CategoryId and AttributeId = @AttributeId and DataId = @DataId; "
		query += "	if @SeqId is null "
		query += "	begin "
		query += "		insert into dbo.CN_Sequences (CategoryId, AttributeId, DataId, SequenceNo, SubDrawing)"
		query += "		values (@CategoryId, @AttributeId, @DataId, @SeqNo, @SubDrawing);"
		query += "		select @SeqId = SCOPE_IDENTITY();"
		query += "	end "
		query += "	else "
		query += "	begin "
		query += "		update dbo.CN_Sequences "
		query += "		set SequenceNo = @SeqNo, SubDrawing = @SubDrawing "
		query += "		where Id = @SeqId; "
		query += "	end "
		
		for i = 1 to Length( selectedAttrValues )
			if ( selectedAttrValues[i].Key == 1 )
				query += "	merge dbo.CN_Attributes as target "
				query += "	using (select @SeqId, " + Str.ValueToString(selectedAttrValues[i].ID) + ", " + (IsDefined(selectedAttrValues[i].Value) ? "N'" + selectedAttrValues[i].Value + "' " : "NULL") + ") as source (SequenceId, AttributeId, AttributeValue) "
				query += "	on (target.SequenceId = source.SequenceId and target.AttributeId = source.AttributeId) "
				query += "	when matched then "
				query += "		update set AttributeValue = source.AttributeValue "
				query += "	when not matched then "
				query += "		insert (SequenceId, AttributeId, AttributeValue) values (source.SequenceId, source.AttributeId, source.AttributeValue); "
			end
		end
		
		query += "end "
		query += "commit tran; "
		
		Dynamic dbResult = CAPI.Exec( dbConnect.fConnection, query )
		if (!IsError(dbResult))
			retVal.Ok = True
			retVal.Exists = dbResult == 0
		else
			retVal.Ok = False
			retVal.ErrMsg = "DB error occurred (CheckSequenceNumberUniquenessAndSave)."
		end
			
		return retVal
	end
	
	public function Assoc CheckSubDrawingUniquenessAndSave( \
		Object 		prgCtx, \
		Integer 	attrId, \
		Integer 	categoryId, \
		Integer 	objId, \
		Integer		seqNum, \
		Integer		subDrawing, \
		RecArray	selectedAttrValues )
		
		Assoc		retVal = Assoc.CreateAssoc()
		Object		dbConnect = prgCtx.fDbConnect
		String		query
		Integer		i
		
		//query = "set transaction isolation level serializable; " + \
		query = "set transaction isolation level repeatable read; " + \
				"begin tran; " + \
				"declare @SeqId bigint; " + \
				"declare @DataId bigint = " + Str.ValueToString( objId ) + "; " + \
				"declare @SeqNo bigint = " + Str.ValueToString( seqNum ) + "; " + \
				"declare @SubDrawing bigint = " + Str.ValueToString( subDrawing ) + "; " + \
				"declare @CategoryId bigint = " + Str.ValueToString( categoryId ) + "; " + \
				"declare @AttributeId bigint = " + Str.ValueToString( attrId ) + "; "
				//"select @SeqId = Id from CN_Sequences where CategoryId = @CategoryId and AttributeId = @AttributeId and DataId = @DataId; "
		
		query += "if not exists( "
		query += "	select 1 from CN_Sequences s with (updlock) "
		
		for i = 1 to Length( selectedAttrValues )
			if ( selectedAttrValues[i].Key == 1 )
				query += "	join CN_Attributes q" + Str.ValueToString( i ) + " on q" + Str.ValueToString( i ) + ".SequenceId = s.Id and q" + Str.ValueToString( i ) + ".AttributeId = " + Str.ValueToString(selectedAttrValues[i].ID)
				query += "		and q" + Str.ValueToString( i ) + ".AttributeValue " + (IsDefined(selectedAttrValues[i].Value) ? "= N'" + selectedAttrValues[i].Value + "' " : " is null ")
			end
		end
		
		query += "	where s.CategoryId = @CategoryId and s.AttributeId = @AttributeId and s.SequenceNo = @SeqNo and s.SubDrawing = @SubDrawing and s.DataId <> @DataId) "
		query += "begin "
		query += "	select @SeqId = Id from CN_Sequences where CategoryId = @CategoryId and AttributeId = @AttributeId and DataId = @DataId; "
		query += "	if @SeqId is null "
		query += "	begin "
		query += "		insert into dbo.CN_Sequences (CategoryId, AttributeId, DataId, SequenceNo, SubDrawing)"
		query += "		values (@CategoryId, @AttributeId, @DataId, @SeqNo, @SubDrawing);"
		query += "		select @SeqId = SCOPE_IDENTITY();"
		query += "	end "
		query += "	else "
		query += "	begin "
		query += "		update dbo.CN_Sequences "
		query += "		set SequenceNo = @SeqNo, SubDrawing = @SubDrawing "
		query += "		where Id = @SeqId; "
		query += "	end "
		
		for i = 1 to Length( selectedAttrValues )
			if ( selectedAttrValues[i].Key == 1 )
				query += "	merge dbo.CN_Attributes as target "
				query += "	using (select @SeqId, " + Str.ValueToString(selectedAttrValues[i].ID) + ", " + (IsDefined(selectedAttrValues[i].Value) ? "N'" + selectedAttrValues[i].Value + "' " : "NULL") + ") as source (SequenceId, AttributeId, AttributeValue) "
				query += "	on (target.SequenceId = source.SequenceId and target.AttributeId = source.AttributeId) "
				query += "	when matched then "
				query += "		update set AttributeValue = source.AttributeValue "
				query += "	when not matched then "
				query += "		insert (SequenceId, AttributeId, AttributeValue) values (source.SequenceId, source.AttributeId, source.AttributeValue); "
			end
		end
		
		query += "end "
		query += "commit tran; "
		
		Dynamic dbResult = CAPI.Exec( dbConnect.fConnection, query )
		if (!IsError(dbResult))
			retVal.Ok = True
			retVal.Exists = dbResult == 0
		else
			retVal.Ok = False
			retVal.ErrMsg = "DB error occurred (CheckSubDrawingUniquenessAndSave)."
		end
		
		return retVal
	end

	public function Assoc GenerateSequenceNumberAndSave( \
		Object 		prgCtx, \
		Integer		attrId, \
		Integer		categoryId, \
		Integer		objId, \
		RecArray	selectedAttrValues, \
		Integer		subDrawing, \
		Boolean		useOnlyMaxToGenerateSequenceNo,
		Integer 	oldCategoryId = -1
		)
		
		Assoc		retVal = Assoc.CreateAssoc()
		Object		dbConnect = prgCtx.fDbConnect
		String		query
		Integer		i
		
		//query = "set transaction isolation level serializable; " + \
		query = "set transaction isolation level repeatable read; " + \
				"begin tran; " + \
				"declare @SeqId bigint, @NewSeqNo bigint; " + \
				"declare @DataId bigint = " + Str.ValueToString( objId ) + "; " + \
				"declare @SubDrawing bigint = " + Str.ValueToString( subDrawing ) + "; " + \
				"declare @CategoryId bigint = " + Str.ValueToString( categoryId ) + "; " + \
				"declare @oldCategoryId bigint = " + Str.ValueToString( oldCategoryId ) + "; " + \
				"declare @AttributeId bigint = " + Str.ValueToString( attrId ) + "; " + \
				"select @SeqId = Id from CN_Sequences where CategoryId in ( @CategoryId, @oldCategoryId ) and AttributeId = @AttributeId and DataId = @DataId; "
		
		if ( useOnlyMaxToGenerateSequenceNo )
			
			query += "select @NewSeqNo = Max(isnull(q1.SequenceNo, 0)) + 1 "
			query += "from "
			query += "( "
			query += "	select distinct SequenceNo "
			query += "	from CN_Sequences s with (updlock) "
			
			for i = 1 to Length( selectedAttrValues )
				if ( selectedAttrValues[i].Key == 1 )
					query += "	join CN_Attributes q" + Str.ValueToString( i ) + " with (updlock) on q" + Str.ValueToString( i ) + ".SequenceId = s.Id and q" + Str.ValueToString( i ) + ".AttributeId = " + Str.ValueToString(selectedAttrValues[i].ID)
					query += "		and q" + Str.ValueToString( i ) + ".AttributeValue " + (IsDefined(selectedAttrValues[i].Value) ? "= N'" + selectedAttrValues[i].Value + "' " : " is null ")
				end
			end
			
			query += "	where s.CategoryId in( @CategoryId, @oldCategoryId ) and s.AttributeId = @AttributeId and s.DataId <> @DataId "
			query += "	union "
			query += "	select 0 as SequenceNo "
			query += ") q1 "
		else
			
			query += "select @NewSeqNo = "
			query += "	case "
			query += "		when q3.MinSeqNo is not null then q3.MinSeqNo "
			query += "		else q3.MaxSeqNo "
			query += "	end "
			query += "from "
			query += "( "
			query += "	select Min(case when q2.Diff > 1 then q2.SequenceNo end) + 1 as MinSeqNo, "
			query += "		Max(case when q2.Diff is null then q2.SequenceNo end) + 1 as MaxSeqNo "
			query += "	from "
			query += "	( "
			query += "		select q1.SequenceNo, lead(q1.SequenceNo) over (partition by null order by q1.SequenceNo) - q1.SequenceNo as Diff "
			query += "		from "
			query += "		( "
			query += "			select distinct SequenceNo "
			query += "			from CN_Sequences s with (updlock) "
			
			for i = 1 to Length( selectedAttrValues )
				if ( selectedAttrValues[i].Key == 1 )
					query += "			join CN_Attributes q" + Str.ValueToString( i ) + " with (updlock) on q" + Str.ValueToString( i ) + ".SequenceId = s.Id and q" + Str.ValueToString( i ) + ".AttributeId = " + Str.ValueToString(selectedAttrValues[i].ID)
					query += "				and q" + Str.ValueToString( i ) + ".AttributeValue " + (IsDefined(selectedAttrValues[i].Value) ? "= N'" + selectedAttrValues[i].Value + "' " : " is null ")
				end
			end
			
			query += "			where s.CategoryId in ( @CategoryId, @oldCategoryId ) and s.AttributeId = @AttributeId and s.DataId <> @DataId "
			query += "			union "
			query += "			select 0 as SequenceNo "
			query += "		) q1 "
			query += "	) q2 "
			query += ") q3 "
		end
		
		query += "if @SeqId is null "
		query += "begin "
		query += "	insert into dbo.CN_Sequences (CategoryId, AttributeId, DataId, SequenceNo, SubDrawing) "
		query += "	values (@CategoryId, @AttributeId, @DataId, @NewSeqNo, @SubDrawing); "
		query += "	select @SeqId = SCOPE_IDENTITY(); "
		query += "end "
		query += "else "
		query += "begin "
		query += "	update dbo.CN_Sequences "
		query += "	set SequenceNo = @NewSeqNo, SubDrawing = @SubDrawing "
		query += "	where Id = @SeqId; "
		query += "end "
		
		for i = 1 to Length( selectedAttrValues )
			if ( selectedAttrValues[i].Key == 1 )
				query += "merge dbo.CN_Attributes as target "
			query += "using (select @SeqId, " + Str.ValueToString(selectedAttrValues[i].ID) + ", " + (IsDefined(selectedAttrValues[i].Value) ? "N'" + selectedAttrValues[i].Value + "' " : "NULL") + ") as source (SequenceId, AttributeId, AttributeValue) "
					query += "on (target.SequenceId = source.SequenceId and target.AttributeId = source.AttributeId) "
					query += "when matched then "
					query += "	update set AttributeValue = source.AttributeValue "
					query += "when not matched then "
					query += "	insert (SequenceId, AttributeId, AttributeValue) values (source.SequenceId, source.AttributeId, source.AttributeValue); "
			end
		end
		
		query += "select @NewSeqNo as NewSeqNo; "
		query += "commit tran; "
		
		Dynamic dbResult = CAPI.Exec( dbConnect.fConnection, query )
		if (!IsError(dbResult) && Length(dbResult) > 0)
			retVal.Ok = True
			retVal.NewSeqNo = dbResult[2][1].NewSeqNo
		else
			retVal.Ok = False
			retVal.ErrMsg = "Error occurred during Sequence Number generating."
			retVal.ApiError = IsError( dbResult ) ? dbResult : Undefined
		end
		
		return retVal
	end

	public function Assoc GenerateSubDrawingAndSave( \
			Object 		prgCtx, \
			Integer 	attrId, \
			Integer 	categoryId, \
			Integer 	objId, \
			Integer		seqNum, \
			RecArray	selectedAttrValues )
		
		Assoc	retVal = Assoc.CreateAssoc()
		Object		dbConnect = prgCtx.fDbConnect
		String		query
		Integer		i
		
		//query = "set transaction isolation level serializable; " + \
		query = "set transaction isolation level repeatable read; " + \
				"begin tran; " + \
				"declare @SeqId bigint, @NewSubDrawing bigint; " + \
				"declare @DataId bigint = " + Str.ValueToString( objId ) + "; " + \
				"declare @SeqNo bigint = " + Str.ValueToString( seqNum ) + "; " + \
				"declare @CategoryId bigint = " + Str.ValueToString( categoryId ) + "; " + \
				"declare @AttributeId bigint = " + Str.ValueToString( attrId ) + "; " + \
				"select @SeqId = Id from CN_Sequences where CategoryId = @CategoryId and AttributeId = @AttributeId and DataId = @DataId; "
		
		query += "select @NewSubDrawing = Max(isnull(q1.SubDrawing, 0)) + 1 "
		query += "from "
		query += "( "
		query += "	select distinct SubDrawing "
		query += "	from CN_Sequences s with (updlock) "
		
		for i = 1 to Length( selectedAttrValues )
			if ( selectedAttrValues[i].Key == 1 )
				query += "	join CN_Attributes q" + Str.ValueToString( i ) + " with (updlock) on q" + Str.ValueToString( i ) + ".SequenceId = s.Id and q" + Str.ValueToString( i ) + ".AttributeId = " + Str.ValueToString(selectedAttrValues[i].ID)
				query += "		and q" + Str.ValueToString( i ) + ".AttributeValue " + (IsDefined(selectedAttrValues[i].Value) ? "= N'" + selectedAttrValues[i].Value + "' " : " is null ")
			end
		end
		
		query += "	where s.CategoryId = @CategoryId and s.AttributeId = @AttributeId and s.DataId <> @DataId and s.SequenceNo = @SeqNo "
		query += "	union "
		query += "	select 0 as SubDrawing "
		query += ") q1 "
		
		query += "if @SeqId is null "
		query += "begin "
		query += "	insert into dbo.CN_Sequences (CategoryId, AttributeId, DataId, SequenceNo, SubDrawing) "
		query += "	values (@CategoryId, @AttributeId, @DataId, @SeqNo, @NewSubDrawing); "
		query += "	select @SeqId = SCOPE_IDENTITY(); "
		query += "end "
		query += "else "
		query += "begin "
		query += "	update dbo.CN_Sequences "
		query += "	set SequenceNo = @SeqNo, SubDrawing = @NewSubDrawing "
		query += "	where Id = @SeqId; "
		query += "end "
		
		for i = 1 to Length( selectedAttrValues )
			if ( selectedAttrValues[i].Key == 1 )
			query += "merge dbo.CN_Attributes as target "
			query += "using (select @SeqId, " + Str.ValueToString(selectedAttrValues[i].ID) + ", " + (IsDefined(selectedAttrValues[i].Value) ? "N'" + selectedAttrValues[i].Value + "' " : "NULL") + ") as source (SequenceId, AttributeId, AttributeValue) "
					query += "on (target.SequenceId = source.SequenceId and target.AttributeId = source.AttributeId) "
					query += "when matched then "
					query += "	update set AttributeValue = source.AttributeValue "
					query += "when not matched then "
					query += "	insert (SequenceId, AttributeId, AttributeValue) values (source.SequenceId, source.AttributeId, source.AttributeValue); "
			end
		end
		
		query += "select @NewSubDrawing as NewSubDrawing; "
		query += "commit tran; "
		
		Dynamic dbResult = CAPI.Exec( dbConnect.fConnection, query )
		if (!IsError(dbResult) && Length(dbResult) > 0)
			retVal.Ok = True
			retVal.NewSubDrawing = dbResult[2][1].NewSubDrawing
		else
			retVal.Ok = False
			retVal.ErrMsg = "Error occurred during SubDrawing generating."
			retVal.ApiError = IsError( dbResult ) ? dbResult : Undefined
		end
		
		return retVal
	end

	public function Assoc SaveSequenceSettingsWithoutCheckingUniqueness( \
		Object 		prgCtx, \
		Integer 	attrId, \
		Integer 	categoryId, \
		Integer 	objId, \
		Integer		seqNum, \
		Integer		subDrawing, \
		RecArray	selectedAttrValues )
		
		Assoc	retVal = Assoc.CreateAssoc()
		Object		dbConnect = prgCtx.fDbConnect
		Dynamic		result
		String		query
		Integer		i
		
		//query = "set transaction isolation level serializable; " + \
		query = "begin tran; " + \
				"declare @SeqId bigint; " + \
				"declare @DataId bigint = " + Str.ValueToString( objId ) + "; " + \
				"declare @SeqNo bigint = " + Str.ValueToString( seqNum ) + "; " + \
				"declare @SubDrawing bigint = " + Str.ValueToString( subDrawing ) + "; " + \
				"declare @CategoryId bigint = " + Str.ValueToString( categoryId ) + "; " + \
				"declare @AttributeId bigint = " + Str.ValueToString( attrId ) + "; " + \
				"select @SeqId = Id from CN_Sequences where CategoryId = @CategoryId and AttributeId = @AttributeId and DataId = @DataId; "
		
		query += "if @SeqId is null "
		query += "begin "
		query += "	insert into dbo.CN_Sequences (CategoryId, AttributeId, DataId, SequenceNo, SubDrawing)"
		query += "	values (@CategoryId, @AttributeId, @DataId, @SeqNo, @SubDrawing);"
		query += "	select @SeqId = SCOPE_IDENTITY();"
		query += "end "
		query += "else "
		query += "begin "
		query += "	update dbo.CN_Sequences "
		query += "	set SequenceNo = @SeqNo, SubDrawing = @SubDrawing "
		query += "	where Id = @SeqId; "
		query += "end "
		
		for i = 1 to Length( selectedAttrValues )
			if ( selectedAttrValues[i].Key == 1 )
			query += "merge dbo.CN_Attributes as target "
			query += "using (select @SeqId, " + Str.ValueToString(selectedAttrValues[i].ID) + ", " + (IsDefined(selectedAttrValues[i].Value) ? "N'" + selectedAttrValues[i].Value + "' " : "NULL") + ") as source (SequenceId, AttributeId, AttributeValue) "
					query += "on (target.SequenceId = source.SequenceId and target.AttributeId = source.AttributeId) "
					query += "when matched then "
					query += "	update set AttributeValue = source.AttributeValue "
					query += "when not matched then "
					query += "	insert (SequenceId, AttributeId, AttributeValue) values (source.SequenceId, source.AttributeId, source.AttributeValue); "
			end
		end
		
		query += "commit tran; "
		
		result = CAPI.Exec( dbConnect.fConnection, query )
		if ( !IsError( result ))
			retVal.Ok = True
			retVal.Exists = False
		else
			retVal.Ok = False
			retVal.ErrMsg = "Error occurred during Sequence settings saving."
			retVal.ApiError = IsError( result ) ? result : Undefined
		end
		return retVal
	end

	public function Assoc SaveCompleteNumber( \
		Object		prgCtx, \
		Integer 	attrId, \
		Integer 	categoryId, \
		Integer 	objId, \
		String		completeNo )
		
		Assoc	retVal = Assoc.CreateAssoc()
		Object	dbConnect = prgCtx.fDbConnect
		Dynamic	result
		String	query
		
		query = "declare @DataId bigint = " + Str.ValueToString( objId ) + "; " + \
				"declare @CategoryId bigint = " + Str.ValueToString( categoryId ) + "; " + \
				"declare @AttributeId bigint = " + Str.ValueToString( attrId ) + "; " + \
				"declare @CompleteNo nvarchar(128) = '" + completeNo + "'; " + \
				"update CN_Sequences " + \
				"set CompleteNumber = @CompleteNo " + \
				"where CategoryId = @CategoryId and AttributeId = @AttributeId and DataId = @DataId;"
		
		result = CAPI.Exec( dbConnect.fConnection, query )
		if ( !IsError( result ))
			retVal.Ok = True
		else
			retVal.Ok = False
			retVal.ErrMsg = "Error occurred during Complete Number saving."
			retVal.ApiError = IsError( result ) ? result : Undefined
		end
		
		return retVal
	end

	public function ClearSequenceSettings( \
		Object 		prgCtx, \
		Integer 	attrId, \
		Integer 	categoryId, \
		Integer 	objId )
		
		Assoc		ret, retVal
		Integer		sequenceId
		
		retVal.Ok = True
		
		// Get sequence id
		ret = .GetSequenceId( prgCtx, attrId, categoryId, objId )
		if ( !ret.Ok )
			retVal.Ok = False
			retVal.ErrMsg = ret.ErrMsg
			return retVal
		end
		
		sequenceId = ret.Data
		if ( sequenceId != 0)
			// Delete all sequence attributes
			ret = .DeleteSequenceAttributes(prgCtx, sequenceId )
			if ( !ret.Ok )
				retVal.Ok = False
				retVal.ErrMsg = ret.ErrMsg
				return retVal
			end
			
			// Delete sequence
			ret = .DeleteSequence ( prgCtx, sequenceId )
			if ( !ret.Ok )
				retVal.Ok = False
				retVal.ErrMsg = ret.ErrMsg
				return retVal
			end
		end
		
		return ( retVal )
	end

	public function Assoc DeleteNodeSequenceSettings(\
			Object		prgCtx, \
			Integer		nodeID, \
			Integer		nodeSubType, \
			Integer		nodeVerNum )
		
		Assoc	retVal, ret, attrDef
		List		catList, thisCat
		Assoc		attr, childAttr
		Integer		categoryId
		Object		attrDataObj
		Dynamic		result
		RecArray	arrayData
		Boolean		isMigrationProcess

		retVal.Ok = True

		if ( nodeSubType in $TLDOCNUMBERING.Constants.fSupportedObjectTypes )
			attrDataObj = $LLIApi.AttrData.New( prgCtx, nodeID, nodeVerNum )
			result = attrDataObj.DBGet()
			if ( result.OK )
				attrDef = attrDataObj.fDefinitions
			else
				retVal = result
			end

			if ( retVal.OK )
				catList = Assoc.Keys( attrDef )

				// Check if current user is ServiceUser
				result = $SSCOMMON.Utils.GetSAPDMParam(prgCtx, "ServiceUserForMigration")
				if result.ok
					arrayData = UAPI.GetUser( prgCtx.Usession().fSession, result.data )
					if IsError( arrayData )
						isMigrationProcess = False
					else
						boolean yes = true, no = false
						isMigrationProcess = arrayData[1].ID != prgCtx.DSession().fUserID ? no : yes
					end
				else
					isMigrationProcess = False
				end
				for thisCat in catList
					categoryId = thisCat[1]
					for attr in attrDef.( thisCat ).Children
						if ( attr.Type == 10888 )
							if ( isMigrationProcess || !attr.RetainSequenceSetting )
								ret = .ClearSequenceSettings( prgCtx, attr.ID, categoryId, nodeID )
								if ( !ret.Ok )
									retVal.Ok = False
									retVal.ErrMsg = ret.ErrMsg
								end
							end
						elseif ( attr.Type == $AttrTypeSet )
							for childAttr in attr.Children
								if ( childAttr.Type == 10888 )
									if ( isMigrationProcess || !attr.RetainSequenceSetting )
										ret = .ClearSequenceSettings( prgCtx, childAttr.ID, categoryId, nodeID )
										if ( !ret.Ok )
											retVal.Ok = False
											retVal.ErrMsg = ret.ErrMsg
										end
									end
								end
								breakif ( !retVal.OK )
							end
						end
						
						breakif ( !retVal.OK )
					end
				end
			end
		end
		
		return retVal
	end

	public function Assoc DeleteSequence ( Object prgCtx, Integer sequenceId )
		Assoc	retVal = Assoc.CreateAssoc()
		Object		dbConnect = prgCtx.fDbConnect
		Dynamic		result
		String		query
		
		query =		"DELETE FROM CN_Sequences "
		query += 	"WHERE Id=:A1"
		
		result = CAPI.Exec( dbConnect.fConnection, query, sequenceId )
		if ( !IsError( result ))
			retVal.Ok = True
		else
			retVal.Ok = False
			retVal.ErrMsg = [TLDOCNUMBERING_ERRMSG.DeleteSequenceError]
			retVal.ApiError = IsError( result ) ? result : Undefined
		end
		
		return retVal
	end

	public function Assoc DeleteSequenceAttributes ( Object prgCtx, Integer sequenceId )
		
		Assoc	retVal = Assoc.CreateAssoc()
		Object	dbConnect = prgCtx.fDbConnect
		Dynamic	result
		String	query
		
		query =		"DELETE FROM CN_Attributes "
		query += 	"WHERE SequenceId=:A1"
		
		result = CAPI.Exec( dbConnect.fConnection, query, sequenceId )
		if ( !IsError( result ))
			retVal.Ok = True
		else
			retVal.Ok = False
			retVal.ErrMsg = [TLDOCNUMBERING_ERRMSG.DeleteSequenceAttributesError]
			retVal.ApiError = IsError( result ) ? result : Undefined
		end
		
		return retVal
	end
	
	public function Assoc GetFirstValueOfMultivalueAttribute( \
			Object 		prgCtx, \
			Integer		value, \
			Integer		CatID, \
			Integer		AttrID, \
			Integer		DictID )
		
		Assoc		retVal
		String		query
		RecArray	dataRecs
		
		boolean isOldScheme = $KPODICTIONARIES.ChangeSchemaUtils.isOldSchemaValue( prgCtx, value )
		if( isOldScheme )
			query =		"select top 1 p.RecID "
			query += 	" from PMEDocDictList p "
			query += 	" join "
			query += 	" ( "
			query += 	" select Max(Version) as maxVerNum, DocID, CatID, AttrID, DictID "
			query += 	" from PMEDocDictList "
			query += 	" group by DocID, CatID, AttrID, DictID "
			query += 	" ) q on q.maxVerNum = p.Version and q.DocID = p.DocID and q.CatID = p.CatID and q.AttrID = p.AttrID and q.DictID = p.DictID "
			query += 	" where p.CatID = " + Str.ValueToString(CatID)
			query += 	" and p.AttrID = " + Str.ValueToString(AttrID)
			query += 	" and p.DictID = " + Str.ValueToString(DictID)
			query += 	" and p.DocID = " + Str.ValueToString(value)
		else
			
			query +=	" 	select top 1 RecordID RecID	from KPO_MDicts_Values p "
			query +=	str.format( "	where p.Value = %1 and  RecordID is not null ", value )
		end
		
		//dataRecs = CAPI.Exec( prgCtx.fDbConnect.fConnection, query, CatID, AttrID, DictID, nodeID )
		dataRecs = CAPI.Exec( prgCtx.fDbConnect.fConnection, query )
		if( !IsError( dataRecs ) )
			retVal.Ok = True
			retVal.Value = Length(dataRecs) > 0 ? dataRecs[1].RecID : Undefined
		else
			retVal.Ok = False
			retVal.ErrMsg = ""
			retVal.ApiError = dataRecs
		end
		
		return retVal
	end
	
	public function Assoc GetSequenceId( Object prgCtx, Integer attrId, Integer categoryId, Integer objId )
		
		Assoc	retVal = Assoc.CreateAssoc()
		Object		dbConnect = prgCtx.fDbConnect
		RecArray	dataRecs
		String		query
		
		query =		"SELECT TOP 1 Id FROM CN_Sequences "
		query += 	"WHERE CategoryId=:A1 AND AttributeId=:A2 AND DataId=:A3"
		
		dataRecs = CAPI.Exec( dbConnect.fConnection, query, categoryId, attrId, objId )
		if IsError( dataRecs )
			retVal.Ok = FALSE
			retVal.ErrMsg = Str.Format([TLDOCNUMBERING_ERRMSG.CouldNotLoadSequenceId], categoryId, attrId, objId )
			retVal.ApiError = dataRecs
		else
			retVal.Ok = TRUE
			retVal.ErrMsg = ''
			retVal.Data = Length(dataRecs) == 1 ? dataRecs[1].Id : 0
		end
		
		return retVal
	end
	
	public function Assoc GetDictionaryAttributeValue( \
		Object 		prgCtx, \
		String		tableName, \
		String		primaryKeyName, \
		String		attrName, \
		Integer		keyValue )
		
		Assoc		retVal
		String		query
		RecArray	dataRecs
		
		query =		"select CAST(" + attrName + " as nvarchar(50)) as Value "
		query += 	" from " + tableName
		query += 	" where " + primaryKeyName + " = :A1"
		
		dataRecs = CAPI.Exec( prgCtx.fDbConnect.fConnection, query, keyValue )
		if( !IsError( dataRecs ) )
			retVal.Ok = True
			retVal.Value = Length(dataRecs) > 0 ? dataRecs[1].Value : Undefined
		else
			retVal.Ok = False
			retVal.ErrMsg = Str.Format([TLDOCNUMBERING_ERRMSG.CouldNotLoadDictionaryAttributeValue], tableName, primaryKeyName, attrName, keyValue )
			retVal.ApiError = dataRecs
		end
		
		return retVal
	end

	public function Assoc RenameNode( \
			Object		dapiCtx, \
			Integer		parentID, \
			DAPINODE	node, \
			String		newName )
		
		Assoc		retVal
		DAPINODE	parentNode, dNode
		String		curName
		Dynamic 	status
		Integer		i, limit = 100
		
		retVal.Ok = False
		retVal.ErrMsg = [TLDOCNUMBERING_ERRMSG.TooManyNodesWithSimilarNames]
		
		// Get parent node
		parentNode = DAPI.GetNodeById( dapiCtx.fSession, DAPI.BY_DATAID, parentID )
		
		if ( IsError( parentNode ) )
			return assoc{ "ok" : false, "errMsg" : Str.String( parentNode ) }
		end
		
		curName = newName
		
		// Replace all ":" with "_"
		if ( IsDefined( Str.LocateI( curName, ":" ) ) )
			curName = Str.ReplaceAll( curName, ":", "_" )
		end
		
		for i = 1 to limit
			// Try to get node with curName in parentNode
			dNode = DAPI.GetNode( curName, parentNode )
			if !( IsError( dNode ) || dNode.pID == node.pID )
				curName = curName + "_" + Str.String( node.pID )
				continue
			end
			
			// Rename node
			Dynamic	llnode, webNode = $WebNode.WebNodes.GetItem( node.pSubType );
			if( IsError( webNode ) )
				return assoc{ "ok" : false, "errMsg" : "Can not get webnode by objID = " + Str.String( node.pID ) }
			end
			
			llnode = WebNode.LLNode();
			if( IsError( llnode ) )
				return assoc{ "ok" : false, "errMsg" : "Can not get llnode by objID = " + Str.String( node.pID ) }
			end
			Dynamic l
			Assoc	nodeRetInfo = $LLIAPI.LanguagePkg.GetMultilingualNames( dapiCtx.fprgCtx, node.pID )
			Assoc	multilingualName = $LLIAPI.LanguagePkg.GetMultilingualNamesWithCoreValue( dapiCtx.fprgCtx, node.pID )
			
			if ( nodeRetInfo.ok == true && multilingualName.ok == true)
				for l in Assoc.Keys( multilingualName.names )
					multilingualName.names.( l ) = curName
				end
				
				status = llnode.NodeRename( node, multilingualName.names )
				if( !status.ok )
					return assoc{ "ok": false, "errMsg" : [TLDOCNUMBERING_ERRMSG.CouldNotRenameNode] }
				end
				
			else
				status = llnode.NodeRename( node, curName )
				if( !status.ok )
					return assoc{ "ok": false, "errMsg" : [TLDOCNUMBERING_ERRMSG.CouldNotRenameNode] }
				end
			end
			//
			return assoc{ "Ok": true, "ErrMsg" : "" }
		end
		return retVal
	end
	
	public function Assoc GetCategoryAttributeDefs( Object prgCtx, List catDefs)
		
		Assoc		ret, retVal
		List		validAttributeTypes
		Assoc		attr, childAttr
		Integer		setID
		RecArray	attrs, dicAttrs
		Boolean		isValid
		List		rec
		Record		lst

		retVal.Ok = True
		validAttributeTypes = $TLDOCNUMBERING.Constants.fSupportedAttributeTypes
		attrs = RecArray.Create( {"SetID", "ID", "Name", "Type", "IsValid", "DictionaryAttributes" } )

		for attr in catDefs
			setID = 1
			if ( attr.Type == $AttrTypeSet )
				setID = attr.ID
				for childAttr in attr.Children
					
					// Attribute can be used in complete number generation
					boolean yes = true, no = false
					isValid = childAttr.Type in validAttributeTypes ? yes : no
					
					// Dictionary attribute
					dicAttrs = RecArray.Create( {"Name" } )
					if ( childAttr.Type == 600 || childAttr.Type == 620 )
						
						// Load dictionary attributes
						ret = .GetDictionaryAttributes( prgCtx, childAttr.DictionaryTableName )
						if ( ret.Ok )
							for	lst in ret.Attributes
								rec = { lst.Name }
								RecArray.AddRecord( dicAttrs, rec )
							end
						else
							retVal.Ok = False
							retVal.ErrMsg = ret.ErrMsg
						end
					end
					
					breakif ( !retVal.OK )
					
					rec = { setID, childAttr.ID, childAttr.DisplayName, childAttr.Type, isValid, dicAttrs }
					RecArray.AddRecord( attrs, rec )
				end
			else
				
				// Attribute can be used in complete number generation
				boolean yes = true, no = false
				isValid = attr.Type in validAttributeTypes ? yes : no
				
				// Dictionary attribute
				dicAttrs = RecArray.Create( {"Name" } )
				if ( attr.Type == 600 || attr.Type == 620 )
					
					// Load dictionary attributes
					ret = .GetDictionaryAttributes( prgCtx, attr.DictionaryTableName )
					if ( ret.Ok )
						for	lst in ret.Attributes
							rec = { lst.Name }
							RecArray.AddRecord( dicAttrs, rec )
						end
					end
				end
				
				rec = { setID, attr.ID, attr.DisplayName, attr.Type, isValid, dicAttrs }
				RecArray.AddRecord( attrs, rec )
			end
			
			breakif ( !retVal.OK )
		end
		
		retVal.Attributes = attrs
		return retVal
	end

	public function Assoc GetDictionaryAttributes( Object prgCtx, String tableName )
		Assoc		retVal
		String		query
		Dynamic		res

		query =		"select a.InternalAttrName as Name "
			query += 	"from PMEDocs_DictionariesAttrs a "
			query += 	"join PMEDocs_DictionariesList l on l.ID = a.DictId "
			query += 	"where l.TableName = :A1"
		
		res = CAPI.Exec( prgCtx.fDbConnect.fConnection, query, tableName )
		if( !IsError( res ) )
			retVal.Ok = True
			retVal.Attributes = res
		else
			retVal.Ok = False
			retVal.ErrMsg = Str.Format([TLDOCNUMBERING_ERRMSG.CouldNotLoadDictionaryAttributes], tableName )
			retVal.ApiError = res
		end
		
		return retVal
	end

	script UpdateCompleteNumbers

		function Assoc UpdateCompleteNumbersEx( \
				Object		prgCtx, \
				Integer		nodeID, \
				String		nodeName, \
				Integer		nodeSubType, \
				Integer		nodeVerNum, \
				Assoc		actionInfo, \
				Assoc		attrDef, \
				Assoc		attrData )
			
			Assoc		retVal, ret
			Dynamic		result
			Object		attrDataObj
			List		thisCat, catList
			Assoc		childAttr, childAttr1
			Integer 	setID
			
			Boolean		changeNodeName = false
			String		newName
			Boolean		needUpdate = False
			//Assoc		origAttrData = Undefined
			
			retVal.OK = True
			
			if ( nodeSubType in $TLDOCNUMBERING.Constants.fSupportedObjectTypes )
				
				attrDataObj = $LLIApi.AttrData.New( prgCtx, nodeID, nodeVerNum )
				result = attrDataObj.DBGet()
				
				if ( result.OK )
					if ( !IsDefined( attrDef ) || !IsDefined( attrData ) )
						needUpdate = True
						attrDef = attrDataObj.fDefinitions
						attrData = attrDataObj.fData
					else
						//origAttrData = attrDataObj.fData
					end
				else
					retVal = result
				end
				
				//!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
				
				if( length( assoc.keys( attrDataObj.fDefinitions ) ) == 0 )
					attrDef = actionInfo.fDefinitions
					attrData = actionInfo.fData
				end
				
				if ( retVal.OK )
					catList = Assoc.Keys( attrDef )
					for thisCat in catList
						for childAttr in attrDef.( thisCat ).Children
							
							setID = 1
							if ( childAttr.Type == 10888 )
								ret = UpdateCompleteNumber( \
											prgCtx, \
											nodeID, \
											nodeSubType, \
											nodeVerNum, \
											attrDef, \
											attrData, \
											childAttr, \
											setID, \
											thisCat )
								
								if ( !ret.Ok )
									retVal.Ok = False
									retVal.ErrMsg = ret.ErrMsg
								else
									changeNodeName = childAttr.ChangeNodeName
									newName = ret.CompleteNumber
								end
								
							elseif ( childAttr.Type == $AttrTypeSet )
								
								setID = childAttr.ID
								for childAttr1 in childAttr.Children
									
									if ( childAttr1.Type == 10888 )
										
										ret = UpdateCompleteNumber( \
													prgCtx, \
													nodeID, \
													nodeSubType, \
													nodeVerNum, \
													attrDef, \
													attrData, \
													childAttr1, \
													setID, \
													thisCat )
										
										if ( !ret.Ok )
											retVal.Ok = False
											retVal.ErrMsg = ret.ErrMsg
										else
											changeNodeName = childAttr.ChangeNodeName
											newName = ret.CompleteNumber
										end
									end
									
									breakif ( !retVal.OK )
								end
							end
							
							breakif ( !retVal.OK )
						end
					end
					
					if ( retVal.Ok && needUpdate )
						
						result = attrDataObj.DBPut()
						
						if ( result.OK )
							retVal.OK = True
						else
							retVal.OK = False
						end
					end
				end
			end
			
			retVal.ChangeNodeName = changeNodeName
			retVal.NewNodeName = newName
			
			return( retVal )
		end
		
		function Assoc UpdateCompleteNumber( \
				Object		prgCtx, \
				Integer		nodeID, \
				Integer		nodeSubType, \
				Integer		nodeVerNum, \
				Assoc		attrDef, \
				Assoc		attrData, \
				Assoc		cnAttr, \
				Integer		setID, \
				List		thisCat )
			
			Assoc		ret, retVal, snAttr, subAttr
			RecArray	selectedAttrValues, arrayData
			Boolean		isDefinedSequenceNo, isDefinedSubDrawing, isMigrationProcess
			Integer		categoryId, seqNo, subDrawing, seqFullLen
			String		completeNo, snAttrName, subAttrName
			
			Boolean		subDrawingIsUndefined = false, useOnlyMaxToGenerateSequenceNo = false
			
			categoryId = thisCat[1]
			
			// Find attributes values which will be used in complete number building
			ret = GetAttributeValues( prgCtx, cnAttr.AttributeList, thisCat, attrDef, attrData )
			if ( !ret.Ok )
				retVal.Ok = False
				retVal.ErrMsg = ret.ErrMsg
				return retVal
			end
			
			selectedAttrValues = ret.Data
			boolean yes = true, no = false
			isDefinedSequenceNo = Length( cnAttr.SequenceNumAttribute ) > 0 ? yes : no
			isDefinedSubDrawing = Length( cnAttr.SubdrawingAttribute ) > 0 ? yes : no
			useOnlyMaxToGenerateSequenceNo = IsDefined(cnAttr.UseOnlyMaxToGenerateSequenceNo) ? cnAttr.UseOnlyMaxToGenerateSequenceNo : false
				
			// Check if current user is ServiceUser
			ret = $SSCOMMON.Utils.GetSAPDMParam(prgCtx, "ServiceUserForMigration")
			if ret.ok
				arrayData = UAPI.GetUser( prgCtx.Usession().fSession, ret.data )
				if IsError( arrayData )
					isMigrationProcess = False
				else
					isMigrationProcess = arrayData[1].ID != prgCtx.DSession().fUserID ? no : yes
				end
			else
				isMigrationProcess = False
			end
			
			if ( isDefinedSubDrawing )
				// Get attribute definition for SubDrawing attribute
				ret = GetAttrDef( attrDef, thisCat, cnAttr.SubdrawingAttribute[2] )
				if ( !ret.Ok )
					retVal.Ok = False
					retVal.ErrMsg = ret.ErrMsg
					return retVal
				end
				
				subAttr = ret.Attr
				subAttrName = subAttr.DisplayName
				
				// Get SubDrawing attribute value
				ret = GetIntegerValue( cnAttr.SubdrawingAttribute, thisCat, attrData )
				if ( !ret.Ok )
					retVal.Ok = False
					retVal.ErrMsg = ret.ErrMsg
					return retVal
				end
				
				subDrawingIsUndefined = IsUndefined( ret.Value )
				subDrawing = IsDefined( ret.Value ) && ret.Value > 0 ? ret.Value : 0
			else
				subDrawing = 0
			end
			
			if ( isDefinedSequenceNo )
				
				seqFullLen = Str.StringToValue( cnAttr.SeqNoFullLength )
				
				// Get attribute definition for SequenceNo attribute
				ret = GetAttrDef( attrDef, thisCat, cnAttr.SequenceNumAttribute[2] )
				if ( !ret.Ok )
					retVal.Ok = False
					retVal.ErrMsg = ret.ErrMsg
					return retVal
				end
				
				snAttr = ret.Attr
				snAttrName = snAttr.DisplayName
				
				// Get SequenceNo attribute value
				ret = GetIntegerValue( 	cnAttr.SequenceNumAttribute, thisCat, attrData )
				if ( !ret.Ok )
					retVal.Ok = False
					retVal.ErrMsg = ret.ErrMsg
					return retVal
				end
				
				// SequenceNo should be zero or positive number
				seqNo = IsDefined( ret.Value ) && ret.Value > 0 ? ret.Value : 0
				
				if ( seqNo != 0 )
					
					if ( !isMigrationProcess )
						// Check SequenceNo uniqueness and save settings if OK
						ret = .CheckSequenceNumberUniquenessAndSave( prgCtx, cnAttr.ID, categoryId, nodeID, seqNo, subDrawing, selectedAttrValues )
					else
						// Save settings without checking
						ret = .SaveSequenceSettingsWithoutCheckingUniqueness( prgCtx, cnAttr.ID, categoryId, nodeID, seqNo, subDrawing, selectedAttrValues )
					end
					
					if ( !ret.Ok )
						retVal.Ok = False
						retVal.ErrMsg = ret.ErrMsg
						return retVal
					end
					
					if ( ret.Exists )
						if ( isDefinedSubDrawing )
							if ( !cnAttr.SubdrawingAutoGenerate )
								// Check SubDrawing uniqueness and save settings if OK
								ret = .CheckSubDrawingUniquenessAndSave( prgCtx, cnAttr.ID, categoryId, nodeID, seqNo, subDrawing, selectedAttrValues )
								if ( !ret.Ok )
									retVal.Ok = False
									retVal.ErrMsg = ret.ErrMsg
									return retVal
								end
								
								if ( ret.Exists )
									retVal.Ok = False
									retVal.ErrMsg = Str.Format([TLDOCNUMBERING_ERRMSG.SubDrawingIsNotUnique], snAttrName, subAttrName)
									return retVal
								end
							else
								if ( subDrawingIsUndefined )
									// Check if SubDrawing = 0 is unique then save settings
									ret = .CheckSubDrawingUniquenessAndSave( prgCtx, cnAttr.ID, categoryId, nodeID, seqNo, 0, selectedAttrValues )
									if ( !ret.Ok )
										retVal.Ok = False
										retVal.ErrMsg = ret.ErrMsg
										return retVal
									end
									
									if ( !ret.Exists )
										subDrawing = 0
									else
										// Generate unique SubDrawing and save settings
										ret = .GenerateSubDrawingAndSave( prgCtx, cnAttr.ID, categoryId, nodeID, seqNo, selectedAttrValues )
										if ( !ret.Ok )
											retVal.Ok = False
											retVal.ErrMsg = ret.ErrMsg
											return retVal
										end
										
										subDrawing = ret.NewSubDrawing
									end
								else
									// Check SubDrawing uniqueness and save settings if OK
									ret = .CheckSubDrawingUniquenessAndSave( prgCtx, cnAttr.ID, categoryId, nodeID, seqNo, subDrawing, selectedAttrValues )
									if ( !ret.Ok )
										retVal.Ok = False
										retVal.ErrMsg = ret.ErrMsg
										return retVal
									end
									
									if ( ret.Exists )
										retVal.Ok = False
										retVal.ErrMsg = Str.Format([TLDOCNUMBERING_ERRMSG.SubDrawingIsNotUnique], snAttrName, subAttrName)
										return retVal
									end
								end
							end
						else
							retVal.Ok = False
							retVal.ErrMsg = Str.Format([TLDOCNUMBERING_ERRMSG.SequenceNumberIsNotUnique], snAttrName)
							return retVal
						end
					end
				else
					// Generate new SequenceNo and save settings
					ret = .GenerateSequenceNumberAndSave( prgCtx, cnAttr.ID, categoryId, nodeID, selectedAttrValues, subDrawing, useOnlyMaxToGenerateSequenceNo )
					if ( !ret.Ok )
						retVal.Ok = False
						retVal.ErrMsg = ret.ErrMsg
						return retVal
					end
					
					seqNo = ret.NewSeqNo
				end
				
				// Get Complete Number value
				List cnInfo = { setID, cnAttr.ID }
				ret = GetStringValue( cnInfo, thisCat, attrData )
				if ( !ret.Ok )
					retVal.Ok = False
					retVal.ErrMsg = ret.ErrMsg
					return retVal
				end
				completeNo = IsDefined( ret.Value ) ? ret.Value : ''
				
				if (!isMigrationProcess || completeNo == '')
					completeNo = .BuildCompleteNumber( cnAttr.Template, selectedAttrValues, seqNo, seqFullLen, True, subDrawing )
				end
				
				// Save Complete Number attribute value
				ret = UpdateAttributeValue( prgCtx, thisCat, attrDef, attrData, setID, cnAttr, completeNo )
				if ( !ret.Ok )
					retVal.Ok = False
					retVal.ErrMsg = ret.ErrMsg
					return retVal
				end
				
				// Save SequenceNo attribute value
				ret = UpdateAttributeValue( prgCtx, thisCat, attrDef, attrData, cnAttr.SequenceNumAttribute[1], snAttr, seqNo )
				if ( !ret.Ok )
					retVal.Ok = False
					retVal.ErrMsg = ret.ErrMsg
					return retVal
				end
				
				// Save SubDrawing attribute value
				if ( isDefinedSubDrawing )
					ret = UpdateAttributeValue( prgCtx, thisCat, attrDef, attrData, cnAttr.SubdrawingAttribute[1], subAttr, subDrawing )
					if ( !ret.Ok )
						retVal.Ok = False
						retVal.ErrMsg = ret.ErrMsg
						return retVal
					end
				end
				
				// Save Complete Number into DB
				ret = .SaveCompleteNumber( prgCtx, cnAttr.ID, categoryId, nodeID, completeNo )
				if ( !ret.Ok )
					retVal.Ok = False
					retVal.ErrMsg = ret.ErrMsg
					return retVal
				end
				
			else
				if ( KeyAttributesExist( cnAttr.AttributeList ) )
					if ( !isMigrationProcess )
						// Check uniqueness and save settings if OK (SequenceNo = 0)
						ret = .CheckSequenceNumberUniquenessAndSave( prgCtx, cnAttr.ID, categoryId, nodeID, 0, 0, selectedAttrValues )
						if ( !ret.Ok )
							retVal.Ok = False
							retVal.ErrMsg = ret.ErrMsg
							return retVal
						end
					else
						ret.Ok = True
						ret.Exists = False
					end
					
					if ( ret.Exists )
						retVal.Ok = False
						retVal.ErrMsg = [TLDOCNUMBERING_ERRMSG.CompleteNumberIsNotUnique]
						return retVal
					end
				else
					// Clear sequence settings
					ret = .ClearSequenceSettings( prgCtx, cnAttr.ID, categoryId, nodeID )
					if ( !ret.Ok )
						retVal.Ok = False
						retVal.ErrMsg = ret.ErrMsg
						return retVal
					end
				end
				
				// Build complete number
				completeNo = .BuildCompleteNumber( cnAttr.Template, selectedAttrValues, 0, 0, False, 0 )
				
				// Save Complete Number attribute value
				ret = UpdateAttributeValue( prgCtx, thisCat, attrDef, attrData, setID, cnAttr, completeNo )
				if ( !ret.Ok )
					retVal.Ok = False
					retVal.ErrMsg = ret.ErrMsg
					return retVal
				end
				
				// Save Complete Number into DB
				ret = .SaveCompleteNumber( prgCtx, cnAttr.ID, categoryId, nodeID, completeNo )
				if ( !ret.Ok )
					retVal.Ok = False
					retVal.ErrMsg = ret.ErrMsg
					return retVal
				end
			end
			
			retVal.Ok = True
			retVal.CompleteNumber = completeNo
			
			return ( retVal )
		end
		
		// Get values of attributes which are used to generate complete number
		function Assoc GetAttributeValues( \
				Object 		prgCtx, \
				RecArray	selectedAttrDefs, \
				List		thisCat, \
				Assoc		attrDef, \
				Assoc		attrData )

			Assoc		retVal, ret, dicAttr
			Integer 	setID, attrID, isKey, attrType, num, i
			String 		value
			List		rec
			Dynamic		temp
			RecArray	arr
			
			retVal.Ok = True
			arr = RecArray.Create( {"ID", "Key", "Value" } )
			
			for i = 1 to Length( selectedAttrDefs )
				
				setID = selectedAttrDefs[i].SetID
				attrID = selectedAttrDefs[i].ID
				isKey = selectedAttrDefs[i].Key
				attrType = selectedAttrDefs[i].Type
				
				if ( setID == 1 )
					if( !isFeature( attrData.( thisCat ).Values[ 1 ], attrID ) )
						retVal.Ok = False
						retVal.ErrMsg = str.format( "Attribute ID=%1 wasn't found in category.", attrID )
						return retVal
					end
					if IsDefined( attrData.( thisCat ).Values[ 1 ].( attrID ).Values )
						temp = attrData.( thisCat ).Values[ 1 ].( attrID ).Values[ 1 ]
						value = type(temp) != StringType ? Str.ValueToString( temp ) : temp
					end
				else
					if IsDefined( attrData.( thisCat ).Values[ 1 ].( setID ).Values[ 1 ].( attrID ).Values )
						temp = attrData.( thisCat ).Values[ 1 ].( setID ).Values[ 1 ].( attrID ).Values[ 1 ]
						value = type(temp) != StringType ? Str.ValueToString( temp ) : temp
					end
				end
				
				// Load value from dictionary
				if ( attrType == 600 )
					
					ret = GetAttrDef( attrDef,thisCat, selectedAttrDefs[i].ID )
					if ( ret.Ok )
						dicAttr = ret.Attr
					else
						retVal.Ok = False
						retVal.ErrMsg = "Could not find attribute definition."
						return retVal
					end
					
					num = Str.StringToValue( value )
					ret = .GetDictionaryAttributeValue( \
							prgCtx, \
							dicAttr.DictionaryTableName, \
							dicAttr.CurrentPrimaryKey, \
							selectedAttrDefs[i].DictAttribute, \
							num )
					
					if ( ret.Ok )
						retVal.Ok = True
						value = ret.Value
					else
						retVal.Ok = False
						retVal.ErrMsg = ret.ErrMsg
						return retVal
					end
				
				elseif ( attrType == 620 )
					
					ret = GetAttrDef( attrDef,thisCat, selectedAttrDefs[i].ID )
					if ( ret.Ok )
						dicAttr = ret.Attr
					else
						retVal.Ok = False
						retVal.ErrMsg = "Could not find attribute definition."
						return retVal
					end
					
					num = Str.StringToValue( value )
					ret = .GetFirstValueOfMultivalueAttribute(
									prgCtx, \
									num, \
									thisCat[1], \
									dicAttr.ID, \
									dicAttr.DictionaryID )
					
					if ( ret.Ok )
						if IsDefined( ret.Value )
							
							ret = .GetDictionaryAttributeValue( \
											prgCtx, \
											dicAttr.DictionaryTableName, \
											dicAttr.CurrentPrimaryKey, \
											selectedAttrDefs[i].DictAttribute, \
											ret.Value )
							if ( ret.Ok )
								retVal.Ok = True
								value = ret.Value
							else
								retVal.Ok = False
								retVal.ErrMsg = ret.ErrMsg
								return retVal
							end
						else
							value = Undefined
						end
					else
						retVal.Ok = False
						retVal.ErrMsg = ret.ErrMsg
						return retVal
					end
				end
				
				rec = { attrID, isKey, value }
				RecArray.AddRecord( arr, rec )
			end
			
			retVal.Data = arr
			return retVal
		end
		
		// Check if key attributes exist
		function Boolean KeyAttributesExist( RecArray selectedAttrDefs )
			Boolean		found = False
			Integer		i
			
			for i = 1 to Length( selectedAttrDefs )
				if ( selectedAttrDefs[i].Key == 1 )
					found = True
					break
				end
			end
			
			return found
		end
		
		// Get attribute definition
		function Assoc GetAttrDef( Assoc attrDef, List thisCat, Integer attrId )
			
			Assoc		retVal, childAttr, childAttr1
			retVal.Ok = False
			for childAttr in attrDef.( thisCat ).Children
				if ( childAttr.ID == attrId )
					retVal.Ok = true
					retVal.Attr = childAttr
				elseif ( childAttr.Type == $AttrTypeSet )
					for childAttr1 in childAttr.Children
						if ( childAttr1.ID == attrId )
							retVal.Ok = true
							retVal.Attr = childAttr1
						end
					end
				end
			end
			
			return retVal
		end
		
		// Update attribute value
		function Assoc UpdateAttributeValue( \
				Object		prgCtx,\
				List		thisCat,\
				Assoc		attrDef,\
				Assoc		attrData,\
				Integer		setID,\
				Assoc		attr,\
				Dynamic		value )
			
			Assoc		rootDef
			Object		attrObj
			Dynamic		result
			
			rootDef = attrDef.( thisCat )
			rootDef.ValueTemplate = attrData.( thisCat )
			attrObj = $LLIApi.LLAttributeSubsystem.GetItem( attr.Type )
			
			if ( setID == 1 )
				result = attrObj.ValueSet( prgCtx, attr, rootDef.ValueTemplate.Values[ 1 ].( attr.ID ), value )
			else
				result = attrObj.ValueSet( prgCtx, attr, rootDef.ValueTemplate.Values[ 1 ].( setID ).Values[ 1 ].( attr.ID ), value )
			end
			
			if ( result.OK )
				if ( setID == 1 )
					rootDef.ValueTemplate.Values[ 1 ].( attr.ID ).Values[ 1 ] = value
				else
					rootDef.ValueTemplate.Values[ 1 ].( setID ).Values[ 1 ].( attr.ID ).Values[ 1 ] = value
				end
				
				return assoc{ "ok" : true }
			else
				return assoc{ "ok" : false }
			end
		end
		
		function Assoc GetIntegerValue( List defs, List thisCat, Assoc attrData )
			Integer	setID, attrID, value
			
			setID = defs[1]
			attrID = defs[2]
			
			if ( setID == 1 )
				if IsDefined( attrData.( thisCat ).Values[ 1 ].( attrID ).Values )
					value = attrData.( thisCat ).Values[ 1 ].( attrID ).Values[ 1 ]
				end
			else
				if IsDefined( attrData.( thisCat ).Values[ 1 ].( setID ).Values[ 1 ].( attrID ).Values )
					value = attrData.( thisCat ).Values[ 1 ].( setID ).Values[ 1 ].( attrID ).Values[ 1 ]
				end
			end
			
			return assoc{ "ok" : true, "value": value }
		end
		
		function Assoc GetStringValue( List defs, List thisCat, Assoc attrData )
			Integer		setID, attrID
			String		value
			
			setID = defs[1]
			attrID = defs[2]
			
			if ( setID == 1 )
				if IsDefined( attrData.( thisCat ).Values[ 1 ].( attrID ).Values )
					value = attrData.( thisCat ).Values[ 1 ].( attrID ).Values[ 1 ]
				end
			else
				if IsDefined( attrData.( thisCat ).Values[ 1 ].( setID ).Values[ 1 ].( attrID ).Values )
					value = attrData.( thisCat ).Values[ 1 ].( setID ).Values[ 1 ].( attrID ).Values[ 1 ]
				end
			end
			
			return assoc{ "ok" : true, "value": value }
		end
		
	endscript
	
	/* add 19.05.2017 by voropaevm */
	public function Assoc UpdateCompleteNumbersAndRenameNode( Object dapiCtx, DAPINODE node, Assoc copyInfo, Dynamic context )
		
		assoc	ret
		if( node.pSubType in $TLDOCNUMBERING.Constants.fSupportedObjectTypes )
			
			ret = $TLDOCNUMBERING.Utils.UpdateCompleteNumbers( \
									dapiCtx.fPrgCtx, \
									node.pID, \
									node.pName, \
									node.pSubType, \
									node.pVersionNum, \
									copyInfo, \
									Undefined, \
									Undefined )
			
			if( !ret.ok )
				return ret
			end
			
			if( ret.ok && ret.ChangeNodeName )				
				if ( node.pName != ret.NewNodeName )					
					ret = $TLDOCNUMBERING.Utils.RenameNode( dapiCtx, node.pParentID, node, ret.NewNodeName )
					return ret
				end
			end
		end
		
		return assoc{ "ok" : true, "errMsg" : "" }
	end
end
