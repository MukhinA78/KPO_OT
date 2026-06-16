package KPOHR::LLRequestHandlers

public object GetPositionCandidates inherits KPOHR::#'KPOHR LLRequestHandler'#
	override	Boolean	fEnabled = true
	
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		Dynamic res
		Dynamic rec
		Object prgCtx		
		
		Assoc retVal = Assoc{"ok":true, "data":Undefined, "errMsg":Undefined}		
			
		prgCtx = $sscommon.Utils.GetAdminPrgCtx()		
		res = CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'kpohr', 'CreatePositionFoldersAgent' )
				
		if IsUndefined( res ) or IsError( res )
			retVal.ok = false
			retVal.errMsg = "Cannot read settings kpohr:CreateJobDescriptionFolder"
			return retVal
		end		
		
		string filter = "%%"
		if (isFeature(r, "filter"))
			Dynamic resFilter = Web.FromJSON(r.filter)
			if (isNotError(resFilter) && isDefined(resFilter))
				filter = '%' + resFilter[1].Value + '%'
			end
		end
		
		Integer page = Str.StringToInteger(r.page)
		Integer limit = Str.StringToInteger(r.limit)
		
		RecArray dataNew = RecArray.Create({"ID", "Name"})
			
		String stmt = 	"select v.POSITION_DOCNUM as PositionNumber, v.POSITION_NAME + ' (' + cast(v.POSITION_DOCNUM as nvarchar(20)) + ')' as FolderName " + \
						"from [ORGCHART].[ORGCHART].[dbo].[vw_INT_POSITIONS_CANDIDATES] v " + \
						"left join ( " + \
  						"	select DataID, Name " + \
  						"	from DTreeCore " + \
  						"	where ParentID = %1 and Deleted = 0 " + \
  						") q on q.Name = v.POSITION_NAME + ' (' + cast(v.POSITION_DOCNUM as nvarchar(20)) + ')' collate SQL_Latin1_General_CP1251_CI_AS " + \
  						"where q.DataID is null " + \
  						"and v.POSITION_NAME + ' (' + cast(v.POSITION_DOCNUM as nvarchar(20)) + ')' like '%2' " + \
  						"order by v.POSITION_NAME + ' (' + cast(v.POSITION_DOCNUM as nvarchar(20)) + ')' "
		
  		stmt = Str.Format(stmt, Str.String(res.RootFolder), filter)
		Dynamic dbResults = $SSCOMMON.Utils.execSQL( prgCtx, this, stmt )
		
		if !dbResults.ok
			retVal.ok = false 
			retVal.errMsg = dbResults.errMsg	
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON(retVal) )			
		end
		
		Integer ind = 0
		for rec in dbResults.data
			
			if (ind >= page*limit) 
				break
			end
			
			if (ind >= (page - 1)*limit && ind < page*limit)
				List attrValues = {rec.PositionNumber, rec.FolderName}					
				RecArray.AddRecord(dataNew, attrValues)				
			end			
			
			ind = ind + 1
		end
		
		retVal.ok = true
		retVal.data = dataNew
		retVal.totalCount = Length(dbResults.data)
		retVal.errMsg = ""	
		
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON(retVal) )
		
	end
			
end
