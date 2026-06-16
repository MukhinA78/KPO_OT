package KPOTRANSMITTALEXTENSION::LLRequestHandlers

public object getRepDataOverallStatus inherits KPOTRANSMITTALEXTENSION::LLRequestHandler
	
	override function Dynamic Execute( Dynamic ctxIn, Dynamic ctxOut, Record request ) 

		Object		prgCtx		= .PrgSession()
		Assoc		ret
		String		sqlStr
		Dynamic	status
		RecArray	data, docs, tasks, temp
		Record		t, d, r
		Assoc		extData
		List		rDocs, aDocs, Disciplines
		Integer		i, DocumentsReceived, DocumentsDelayed, DocumentsReturned, DocumentsCode1Code4Code6, DocumentsReview, DocumentsApprove
		
		ret.ok = true 
		
		if !IsFeature(request, 'projectDictVal') || !IsFeature(request, 'supplierDictVal')
			ret.ok = false
			ret.errMsg = 'There is no parameter in request'
		end		
		
		if ret.ok
			sqlStr = 'select * from EDPMSupplierVendorDocuments where ProjectName = ' + request.projectDictVal + (request.supplierDictVal == '' ? '' : ' and SupplierName = ' + request.supplierDictVal) 
			status = CAPI.Exec(prgCtx.fDBConnect.fConnection, sqlStr)
			if IsError(status)
				ret.ok = false
				ret.errMsg = 'SQL Error: ' + sqlStr 
			end
		end
		
		if ret.ok
			docs = status
			sqlStr = 'select * from DTreeCore where SubType = 31402 and Deleted = 0 and Status >= 0'
			status = CAPI.Exec(prgCtx.fDBConnect.fConnection, sqlStr)
			if IsError(status)
				ret.ok = false
				ret.errMsg = 'SQL Error: ' + sqlStr
			end
		end
		
		if ret.ok
			tasks = status
			temp = RecArray.Create({ 'Id', 'Discipline', 'Received', 'Delayed', 'Returned', 'Code1Code4Code6' })
			for t in tasks
				extData = Str.StringToValue(t.ExtendedData)
				for i = 1 to Length(extData.reviewDocs)
					for d in docs
						if d.Name == extData.reviewDocs[i].Name
							if (extData.RoleKey == 'A' || extData.RoleKey == 'F') && !IsFeature(extData.reviewDocs[i], 'isApproved') && !IsFeature(extData.reviewDocs[i], 'isConsolidated')
								aDocs = List.SetAdd(aDocs, d.DataId)
							end
							if (extData.RoleKey == 'R') && !IsFeature(extData.reviewDocs[i], 'isReviewed')
								rDocs = List.SetAdd(rDocs, d.DataId)
							end
							RecArray.AddRecord(temp, { d.DataId, extData.Discipline.Discipline, IsDefined(d.IssueDate), IsUndefined(d.IssueDate), (d.ReturnCode in {2, 3, 5}), (d.ReturnCode in {1, 4, 6}) })
							Disciplines = List.SetAdd(Disciplines, extData.Discipline.Discipline)
						end
					end
				end
			end
			for i = 1 to Length(rDocs)
				aDocs = List.SetRemove(aDocs, rDocs[i]) 
			end
		end
		
		data = RecArray.Create({ 'Discipline', 'DocumentsReceived', 'DocumentsDelayed', 'DocumentsReturned', 'DocumentsCode1Code4Code6', 'DocumentsReview', 'DocumentsApprove' })
		
		for i = 1 to Length(Disciplines)
			DocumentsReceived = 0
			DocumentsDelayed = 0
			DocumentsReturned = 0
			DocumentsCode1Code4Code6 = 0 
			DocumentsReview = 0
			DocumentsApprove = 0
			for r in temp
				if r.Discipline == Disciplines[i]
					if r.Received
						DocumentsReceived += 1
					end
					if r.Delayed
						DocumentsDelayed += 1
					end
					if r.Returned
						DocumentsReturned += 1
					end
					if r.Code1Code4Code6
						DocumentsCode1Code4Code6 += 1
					end
					if r.Id in rDocs
						DocumentsReview += 1
					end
					if r.Id in aDocs
						DocumentsApprove += 1 
					end
				end
			end
			RecArray.AddRecord(data, {Disciplines[i], DocumentsReceived, DocumentsDelayed, DocumentsReturned, DocumentsCode1Code4Code6, DocumentsReview, DocumentsApprove })
		end
		
		RecArray.Sort(data, 'Discipline')
		ret.data = data
		
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( ret ) )
	end
end
