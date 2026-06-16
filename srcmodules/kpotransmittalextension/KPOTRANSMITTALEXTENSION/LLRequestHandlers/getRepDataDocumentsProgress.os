package KPOTRANSMITTALEXTENSION::LLRequestHandlers

public object getRepDataDocumentsProgress inherits KPOTRANSMITTALEXTENSION::LLRequestHandler
	
	override function Dynamic Execute( Dynamic ctxIn, Dynamic ctxOut, Record request ) 
		
		Object		prgCtx		 = .PrgSession()
		Assoc 		ret, extData
		String 		sqlStr
		Dynamic 	status
		RecArray	data, docs, tasks, temp
		Record		r, d, t
		Integer		i, Total, Approved, InProgressMore, InProgressLess, NotStarted, Status3
		List		Disciplines
		
		ret.ok = true 
		
		if !IsFeature(request, 'projectDictVal')
			ret.ok = false
			ret.errMsg = 'There is no parameter in request'
		end		
		
		if ret.ok
			sqlStr = 'select * from EDPMSupplierVendorDocumentsProgress where ProjectName = ' + request.projectDictVal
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
			temp = RecArray.Create({ 'Discipline', 'ReturnCode', 'DocumentStatus' })
			for t in tasks
				extData = Str.StringToValue(t.ExtendedData)
				for i = 1 to Length(extData.reviewDocs)
					for d in docs
						if d.Name == extData.reviewDocs[i].Name
							RecArray.AddRecord(temp, { extData.Discipline.Discipline, d.ReturnCode, d.DocumentStatus })
							Disciplines = List.SetAdd(Disciplines, extData.Discipline.Discipline)
						end
					end
				end
			end
		end
		
		data = RecArray.Create({ 'Discipline', 'Total', 'Approved', 'InProgressMore', 'InProgressLess', 'NotStarted' })
		
		for i = 1 to Length(Disciplines) 
			Total = 0 
			Approved = 0 
			InProgressMore = 0 
			InProgressLess = 0 
			NotStarted = 0
			Status3 = 0
			for r in temp
				if r.Discipline == Disciplines[i]
					Total += 1
					if r.ReturnCode in {1, 4, 6}
						Approved += 1
					end
					if r.DocumentStatus == 3
						Status3 += 1 
					end
					if r.DocumentStatus in {1, 2}
						NotStarted += 1
					end
				end				
			end
			if Status3 * 2 < Total 
				InProgressMore = 0
			else
				InProgressMore = Status3
			end
			if Status3 * 2 > Total 
				InProgressLess = 0
			else
				InProgressLess = Status3
			end
			RecArray.AddRecord(data, { Disciplines[i], Total, Approved, InProgressMore, InProgressLess, NotStarted })
		end
		
		RecArray.Sort(data, 'Discipline')
		ret.data = data
		
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( ret ) )
	end
end
