package KPOTRANSMITTALEXTENSION::LLRequestHandlers

public object getRepDataOverallProject inherits KPOTRANSMITTALEXTENSION::LLRequestHandler
	
	override function Dynamic Execute( Dynamic ctxIn, Dynamic ctxOut, Record request ) 

		Object		prgCtx		 = .PrgSession()
		Assoc		ret
		String		sqlStr
		Dynamic 	status
		RecArray	docs, tasksLate, tasksActive, tasksStarted//, discipDocs = RecArray.Create({ 'EngineerID', 'EngineerName', 'DocId', 'DocName', 'Revision', 'Title', 'TRMNumber', 'IssueReason', 'DueDate', 'DaysToGo', 'Status' })
		Assoc		data, disciplineDocuments
		List 		documentsLate, documentsStarted, documentsActive,  reviewerDocs, focalDocs, approverDocs
		Record		t, d
		Assoc		extData
		//List		aDocs, lDocs
		Integer		i//, j
		//String		TRMNumber, RevisionStatus
		//Integer		DaysToGo
			
		ret.ok = true
		
		if !IsFeature(request, 'projectDictVal')
			ret.ok = false
			ret.errMsg = 'There is no parameter in request'
		end		
		
		if ret.ok
			sqlStr = 'select COUNT(*) as Placeholders from EDPMSupplierVendorDocuments where CompleteNumber is null and ProjectName = ' + request.projectDictVal
			status = CAPI.Exec(prgCtx.fDBConnect.fConnection, sqlStr)
			if IsError(status)
				ret.ok = false
				ret.errMsg = 'SQL Error: ' + sqlStr 
			end
		end
		
		if ret.ok
			data.placeholders = status[1].Placeholders
			sqlStr = 'select COUNT(*) as Total from EDPMSupplierVendorDocuments where ProjectName = ' + request.projectDictVal
			status = CAPI.Exec(prgCtx.fDBConnect.fConnection, sqlStr)
			if IsError(status)
				ret.ok = false
				ret.errMsg = 'SQL Error: ' + sqlStr 
			end
		end
		
		if ret.ok
			data.total = status[1].Total
			sqlStr = 'select COUNT(*) as Code145F from EDPMSupplierVendorDocuments where ReturnCode in (1, 4, 5, 7) and ProjectName = ' + request.projectDictVal
			status = CAPI.Exec(prgCtx.fDBConnect.fConnection, sqlStr)
			if IsError(status)
				ret.ok = false
				ret.errMsg = 'SQL Error: ' + sqlStr 
			end
		end
		
		if ret.ok
			data.code145F = status[1].Code145F
			sqlStr = 'select COUNT(*) as Code236 from EDPMSupplierVendorDocuments where ReturnCode in (2, 3, 6) and ProjectName = ' + request.projectDictVal
			status = CAPI.Exec(prgCtx.fDBConnect.fConnection, sqlStr)
			if IsError(status)
				ret.ok = false
				ret.errMsg = 'SQL Error: ' + sqlStr 
			end
		end
		
		if ret.ok
			data.code236 = status[1].Code236
			sqlStr = 'select * from DTreeCore where SubType = 31402 and Deleted = 0 and DateDue < GETDATE() and Status <> -1'
			status = CAPI.Exec(prgCtx.fDBConnect.fConnection, sqlStr)
			if IsError(status)
				ret.ok = false
				ret.errMsg = 'SQL Error: ' + sqlStr
			end
		end
		
		if ret.ok
			tasksLate = status
			sqlStr = 'select * from DTreeCore where SubType = 31402 and Deleted = 0 and DateDue > GETDATE() and Status <> -1'
			status = CAPI.Exec(prgCtx.fDBConnect.fConnection, sqlStr)
			if IsError(status)
				ret.ok = false
				ret.errMsg = 'SQL Error: ' + sqlStr
			end
		end
		
		if ret.ok
			tasksActive = status
			sqlStr = 'select * from DTreeCore where SubType = 31402 and Deleted = 0 and DateDue > GETDATE() and Status = 1'
			status = CAPI.Exec(prgCtx.fDBConnect.fConnection, sqlStr)
			if IsError(status)
				ret.ok = false
				ret.errMsg = 'SQL Error: ' + sqlStr
			end
		end
		
		if ret.ok
			tasksStarted = status
			sqlStr = 'select * from EDPMSupplierVendorDocuments where /*ReturnCode is null and*/ ProjectName = ' + request.projectDictVal
			status = CAPI.Exec(prgCtx.fDBConnect.fConnection, sqlStr)
			if IsError(status)
				ret.ok = false
				ret.errMsg = 'SQL Error: ' + sqlStr 
			end
		end
		
		if ret.ok
			docs = status
			
			disciplineDocuments = Assoc.CreateAssoc()
			documentsLate = {}
			documentsStarted = {} 
			documentsActive = {}
			reviewerDocs = {}
			focalDocs = {}
			approverDocs = {}
			
			for t in tasksLate
				extData = Str.StringToValue(t.ExtendedData)
				for d in docs
					for i = 1 to Length(extData.reviewDocs)
						if d.Name == extData.reviewDocs[i].Name 
							documentsLate = List.SetAdd(documentsLate, extData.reviewDocs[i].Name)
							if !IsFeature(disciplineDocuments, extData.Discipline.Discipline)
								disciplineDocuments.(extData.Discipline.Discipline) = Assoc.CreateAssoc()
								disciplineDocuments.(extData.Discipline.Discipline).docsLate = {}
								disciplineDocuments.(extData.Discipline.Discipline).docsActive = {}
								disciplineDocuments.(extData.Discipline.Discipline).docsStarted = {}
							end
							disciplineDocuments.(extData.Discipline.Discipline).docsLate = List.SetAdd(disciplineDocuments.(extData.Discipline.Discipline).docsLate, extData.reviewDocs[i].Name)
							if extData.RoleKey == 'R'
								reviewerDocs = List.SetAdd(reviewerDocs, extData.reviewDocs[i].Name)
							end
							if extData.RoleKey == 'F'
								focalDocs = List.SetAdd(focalDocs, extData.reviewDocs[i].Name)
							end
							if extData.RoleKey == 'A'
								approverDocs = List.SetAdd(approverDocs, extData.reviewDocs[i].Name)
							end
						end
					end
				end
			end
			
			for t in tasksActive
				extData = Str.StringToValue(t.ExtendedData)
				for d in docs
					for i = 1 to Length(extData.reviewDocs)
						if d.Name == extData.reviewDocs[i].Name 
							documentsActive = List.SetAdd(documentsActive, extData.reviewDocs[i].Name)
							if !IsFeature(disciplineDocuments, extData.Discipline.Discipline)
								disciplineDocuments.(extData.Discipline.Discipline) = Assoc.CreateAssoc()
								disciplineDocuments.(extData.Discipline.Discipline).docsLate = {}
								disciplineDocuments.(extData.Discipline.Discipline).docsActive = {}
								disciplineDocuments.(extData.Discipline.Discipline).docsStarted = {}
							end
							disciplineDocuments.(extData.Discipline.Discipline).docsActive = List.SetAdd(disciplineDocuments.(extData.Discipline.Discipline).docsActive, extData.reviewDocs[i].Name)
							/*if extData.RoleKey == 'R'
								reviewerDocs = List.SetAdd(reviewerDocs, extData.reviewDocs[i].Name)
							end
							if extData.RoleKey == 'F'
								focalDocs = List.SetAdd(focalDocs, extData.reviewDocs[i].Name)
							end
							if extData.RoleKey == 'A'
								approverDocs = List.SetAdd(approverDocs, extData.reviewDocs[i].Name)
							end*/
						end
					end
				end
			end
			
			for t in tasksStarted
				extData = Str.StringToValue(t.ExtendedData)
				for d in docs
					for i = 1 to Length(extData.reviewDocs)
						if d.Name == extData.reviewDocs[i].Name 
							documentsStarted = List.SetAdd(documentsStarted, extData.reviewDocs[i].Name)
							if !IsFeature(disciplineDocuments, extData.Discipline.Discipline)
								disciplineDocuments.(extData.Discipline.Discipline) = Assoc.CreateAssoc()
								disciplineDocuments.(extData.Discipline.Discipline).docsLate = {}
								disciplineDocuments.(extData.Discipline.Discipline).docsActive = {}
								disciplineDocuments.(extData.Discipline.Discipline).docsStarted = {}
							end
							disciplineDocuments.(extData.Discipline.Discipline).docsStarted = List.SetAdd(disciplineDocuments.(extData.Discipline.Discipline).docsStarted, extData.reviewDocs[i].Name)
							/*if extData.RoleKey == 'R'
								reviewerDocs = List.SetAdd(reviewerDocs, extData.reviewDocs[i].Name)
							end
							if extData.RoleKey == 'F'
								focalDocs = List.SetAdd(focalDocs, extData.reviewDocs[i].Name)
							end
							if extData.RoleKey == 'A'
								approverDocs = List.SetAdd(approverDocs, extData.reviewDocs[i].Name)
							end*/
						end
					end
				end
			end
		end
		
		data.documentsLate = documentsLate
		data.documentsActive = documentsActive
		data.documentsStarted = documentsStarted
		data.disciplineDocuments = disciplineDocuments
		data.reviewerDocs = reviewerDocs
		data.focalDocs = focalDocs
		data.approverDocs = approverDocs

		
		/*if ret.ok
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
					for i = 1 to Length(extData.Discipline.llusers)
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
									RecArray.AddRecord(enginDocs, {extData.Discipline.llusers[i].ID, extData.Discipline.llusers[i].FirstName + ' ' + extData.Discipline.llusers[i].LastName, d.DataID, d.Name, d.Revision, d.Title, TRMNumber, d.IssueReason, t.DateDue, DaysToGo, RevisionStatus })
								end
							end
						end
					end
				end
			end
		end	*/
		
		ret.data = data
		
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( ret ) )
	end
end
