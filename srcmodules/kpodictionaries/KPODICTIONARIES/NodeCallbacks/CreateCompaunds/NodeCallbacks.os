package KPODICTIONARIES::NodeCallBacks::CreateCompaunds

public object NodeCallbacks inherits LLIAPI::NodeCallbacks

	override	Boolean	fEnabled = true
	override	List	fSubTypes = {136}
	
	override function Assoc CBCreate(\
		Object		dapiCtx, \
		DAPINODE	node, \
		Assoc		createInfo, \
		Dynamic		context)
		
		Dynamic		prgCtx	= dapiCtx.fPrgCtx
		if (IsDefined(node) && IsNotError(node))
			
			String	sqlIns		= "INSERT INTO [PMEDocs_CreatedCompaundDocs]([NodeID],[NodeName],[IsCategoryCreated]) VALUES (%1, N'%2', 1)"
			sqlIns	= str.format(sqlIns, node.pID, Str.ReplaceAll(node.pNAME, "'", "''"))
			$SSCOMMON.Utils.execSQL(prgCtx, this, sqlIns, true)
		end
		
		return assoc{"ok" : true, "errMsg" : "", "apiError" : ""}
	end
end