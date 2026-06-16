package KPOTRANSMITTALEXTENSION::LLRequestHandlers

public object getRepDataEngineerReviewDocs inherits KPOTRANSMITTALEXTENSION::LLRequestHandler
	
	override function Dynamic Execute( Dynamic ctxIn, Dynamic ctxOut, Record request )
		
		Object		prgCtx		 = .PrgSession()
		Assoc 		ret, extData
		String 		sqlStr, TRMNumber, RevisionStatus
		Dynamic 	status
		RecArray 	docs, tasks, enginDocs = RecArray.Create({ /*'EngineerID', 'EngineerName',*/ 'Discipline', 'DocId', 'DocName', 'Revision', 'Title', 'TRMNumber', 'IssueReason', 'DueDate', 'DaysToGo', 'Status' })
		Record		t, d
		
		List		aDocs, lDocs
		Integer		j, DaysToGo
		
		ret.ok = true 
		
		if !IsFeature(request, 'projectDictVal')
			ret.ok = false
			ret.errMsg = 'There is no parameter in request'
		end
		
		if ret.ok
			sqlStr = 'select * from EDPMSupplierVendorDocumentsByEngineers where ProjectName = ' + request.projectDictVal  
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
					//for i = 1 to Length(extData.Discipline.llusers)
						for j = 1 to Length(extData.reviewDocs)
							for d in docs
								if d.Name == extData.reviewDocs[j].Name
									sqlStr = 'select Name from DTreeCore where DataID = :A1'
									status = CAPI.Exec(prgCtx.fDBConnect.fConnection, sqlStr, extData.TransmittalID)
									if IsNotError(status) && Length(status) > 0 
										TRMNumber = status[1].Name
									else
										TRMNumber = ''
									end
									if IsFeature(extData.reviewDocs[j], 'isRevieved')
										DaysToGo = 0
									else
										DaysToGo = (t.DateDue - Date.Date(Date.Now())) / 60 / 60 / 24
									end
									if DaysToGo < 0
										RevisionStatus = 'Overdue by'
									elseif d.ReturnCode in {1, 4, 6}
										RevisionStatus = 'Closed no comments'
									else 
										RevisionStatus = 'Comments made'
									end
									RecArray.AddRecord(enginDocs, {/*extData.Discipline.llusers[i].ID, extData.Discipline.llusers[i].FirstName + ' ' + extData.Discipline.llusers[i].LastName*/ extData.Discipline.Discipline, d.DataID, d.Name, d.Revision, d.Title, TRMNumber, d.IssueReason, t.DateDue, DaysToGo, RevisionStatus })
								end
							end
						end
					//end
				end
			end
		end
		
		ret.data = enginDocs
		
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( ret ) )
	end
end