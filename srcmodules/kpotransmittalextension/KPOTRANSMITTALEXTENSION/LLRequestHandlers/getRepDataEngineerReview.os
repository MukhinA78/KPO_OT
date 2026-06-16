package KPOTRANSMITTALEXTENSION::LLRequestHandlers

public object getRepDataEngineerReview inherits KPOTRANSMITTALEXTENSION::LLRequestHandler
	
	override function Dynamic Execute( Dynamic ctxIn, Dynamic ctxOut, Record request ) 
		
		Object		prgCtx		 = .PrgSession()
		Assoc 		ret
		String 		sqlStr
		Dynamic 	status
		RecArray 	data, docs, tasks, enginDocs = RecArray.Create({ 'EngineerID', 'EngineerName', 'DocId', 'RetCode', 'IsReviewed', 'IsCommented' })
		Record		t, d, r
		Assoc		extData
		List		aDocs, lDocs, engineers
		Integer		i, j
		Boolean		isReviewed, isCommented
		String		engineerName
		Integer		totalAmount, noCommentsAmount, notReviewedAmount, closedNoCommentsAmount, isCommentedAmount
			
		ret.ok = true 
		
		if !IsFeature(request, 'projectDictVal')
			ret.ok = false
			ret.errMsg = 'There is no parameter in request'
		end		
		
		if ret.ok
			sqlStr = 'select DataID, Name, ReturnCode from EDPMSupplierVendorDocuments where ProjectName = ' + request.projectDictVal  
			status = CAPI.Exec(prgCtx.fDBConnect.fConnection, sqlStr)
			if IsError(status)
				ret.ok = false
				ret.errMsg = 'SQL Error: ' + sqlStr
			end
		end
		
		if ret.ok
			docs = status
			for d in docs 
				lDocs = List.SetAdd(lDocs, d.DataId)
			end
			sqlStr = \
			'select distinct DTT.* from trans_transmittal_history TH ' + \
				'inner join DTreeCore DTTL on DTTL.ParentID = TH.trans_id ' + \
				'inner join trans_data TD on TD.trans_id = TH.trans_id ' + \
				'inner join DTreeCore DTT on DTT.ParentID = -DTTL.DataID ' + \
			'where DTTL.Deleted = 0 and DTTL.SubType = 204 and TD.status = 3 ' + \
				(Length(aDocs) > 0 ? 'and TH.data_id in (' + Str.Join(lDocs, ',') + ')' : '')
			status = CAPI.Exec(prgCtx.fDBConnect.fConnection, sqlStr)
			if IsError(status)
				ret.ok = false
				ret.errMsg = 'SQL Error: ' + sqlStr
			end
		end
		
		if ret.ok
			tasks = status
			for t in tasks
				extData = Str.StringToValue(t.ExtendedData)
				if extData.RoleKey == 'R'
					for i = 1 to Length(extData.Discipline.llusers)
						for j = 1 to Length(extData.reviewDocs)
							for d in docs
								if d.Name == extData.reviewDocs[j].Name
									isReviewed = IsFeature(extData.reviewDocs[j], 'isReviewed') 
									sqlStr = \
									'select 1 from DTreeCore D ' + \
									'inner join trans_recip_response R on D.DataID = R.document_id ' + \
									'where D.OriginDataID = :A1 and R.trans_id = :A2 and R.discipline = :A3'
									status = CAPI.Exec(prgCtx.fDBConnect.fConnection, sqlStr, d.DataID, extData.TransmittalID, extData.Discipline.Discipline)
									if IsError(status) || Length(status) == 0
										isCommented = false
									else
										isCommented = true
									end
									RecArray.AddRecord(enginDocs, {extData.Discipline.llusers[i].ID, extData.Discipline.llusers[i].FirstName + ' ' + extData.Discipline.llusers[i].LastName, d.DataID, d.ReturnCode, isReviewed, isCommented})
								end
							end
						end
					end
				end
			end
		end
		
		for r in enginDocs
			engineers = List.SetAdd(engineers, r.EngineerID)
		end
		
		data = RecArray.Create( { 'EnginnerName', 'Total', 'NoComments', 'NotReviewed', 'ClosedNoComments', 'IsCommented' } )
		
		for i = 1 to Length(engineers)
			totalAmount = 0
			noCommentsAmount = 0
			notReviewedAmount = 0
			closedNoCommentsAmount = 0
			isCommentedAmount = 0
			for r in enginDocs
				if r.EngineerID == engineers[i]
					engineerName = r.EngineerName
					totalAmount += 1
					if !r.isCommented
						noCommentsAmount += 1
					else
						isCommentedAmount += 1
					end
					if !r.isReviewed
						notReviewedAmount += 1
					end
					if r.ReturnCode in { 1, 4, 6 }
						closedNoCommentsAmount += 1
					end
				end
			end
			RecArray.AddRecord(data, { engineerName, totalAmount, noCommentsAmount, notReviewedAmount, closedNoCommentsAmount, isCommentedAmount })
		end
		
		ret.data = data
		
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( ret ) )
	end
end
