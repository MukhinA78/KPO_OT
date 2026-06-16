package KPOFIN::LLRequestHandlers::OriginDocsTracker

public object generateXlsxAsyncReport inherits KPOFIN::LLRequestHandlers::#'KPOFIN LLRequestHandler'#
	override	Boolean	fEnabled = true
	override	List fPrototype =\
		{\
			{"allData", booleanType, "allData", true} \
		}
	override function Dynamic Execute(\
			Dynamic		ctxIn,\
			Dynamic		ctxOut,\
			Record		r)
			
		Object	prgCtx = .PrgSession()
		assoc	cs = $KPOFIN.Utils.getSettings(prgCtx)
		dynamic	ts = $KPOFIN.Utils.getFCOrigDocTrackSettings(prgCtx)
		
		if(!isNotError(cs) || !isNotError(ts))
			
			return $SSCOMMON.Utils.sendJSON(ctxOut, this, web.ToJSON(assoc{"ok" : false, "errMsg": "Incorrect settings"}))
		end
		
		assoc res = $KPOFIN.TrackerUtils.getTrackerQueries(
			prgCtx,
			r.("filter[FI]"),
			r.("filter[Name]"),
			r.("filter[WFStatus]"),
			web.fromJSON(r.("filter[PostingYearID]")),
			Str.StringToInteger(r.("filter[DepCodeID]")),
			Str.StringToInteger(r.("filter[Initiator]")),
			Str.StringToInteger(r.("filter[Archivist]")),
			Str.StringToInteger(r.("filter[pageIndex]")),
			Str.StringToInteger(r.("filter[pageSize]")),
			true)
		String jsonDisplayedColumns = \
			"[	{""name"":""Name"", " + \
			"	""type"":""link"", " + \
			"	""linkTemplate"":""" + ts.ECMSystemUrl + "?func=ll&objId=%s&objAction=attrvaluesedit&version=1"", " + \
			"	""replacer"":""DataID""}, " + \
			"	{""name"":""Location"", ""type"":""text"", ""linkTemplate"":"""", ""replacer"":""""}, " + \
			"	{""name"":""PostingYear"", ""type"":""text"", ""linkTemplate"":"""", ""replacer"":""""}, " + \
			"	{""name"":""DepCode"", ""type"":""text"", ""linkTemplate"":"""", ""replacer"":""""}, " + \
			"	{""name"":""FI"", ""type"":""text"", ""linkTemplate"":"""", ""replacer"":""""}, " + \
			"	{""name"":""Initiator"", ""type"":""text"", ""linkTemplate"":"""", ""replacer"":""""}, " + \
			"	{""name"":""ArchiveAccepted"", ""type"":""text"", ""linkTemplate"":"""", ""replacer"":""""}, " + \
			"	{""name"":""Initiated"", ""type"":""text"", ""linkTemplate"":"""", ""replacer"":""""}, " + \
			"	{""name"":""Documents"", ""type"":""text"", ""linkTemplate"":"""", ""replacer"":""""}, " + \
			"	{""name"":""WFStatus"", ""type"":""text"", ""linkTemplate"":"""", ""replacer"":""""}, " + \
			"	{""name"":""Archivist"", ""type"":""text"", ""linkTemplate"":"""", ""replacer"":""""}]"
		String jsonAditionalParams = 
			"	{""countRecordsForDivide"": 65530,""pageDividerRule"":""byColumnValueChange""," + \
			"	""byColumnValueChange"":{""columnName"": ""PostingYear""}" + \
			"}"
		
		assoc authData = $KPOINTEGRATIONS.HarvesterUtils.getAuthToken(prgCtx, ts.DocHarvesterURL + "/token", ts.DocHarvesterUserName, ts.DocHarvesterUserPassword)
		res = $KPOINTEGRATIONS.HarvesterUtils.createXLSXofQuery(
			prgCtx, authData.data.Authorization,
			Web.Escape(res.dataQuery),
			"/otcs/cs.exe/api/v2/fin/uploadAssyncReport",
			jsonDisplayedColumns,
			jsonAditionalParams,
			prgCtx.fUsession.fUserId,
			prgCtx.fUsession.fUserName,
			ts.DocHarvesterUrl,
			ts.asyncReportFolderID)
			
		return $SSCOMMON.Utils.sendJSON(ctxOut, this, web.ToJSON(assoc{"ok":true}))
	end
end
