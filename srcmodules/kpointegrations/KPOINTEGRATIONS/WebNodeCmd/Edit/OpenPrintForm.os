package KPOINTEGRATIONS::WebNodeCmd::Edit

public Object OpenPrintForm inherits WEBEDIT::WebNodeCmds::WebEditOpenDocument
	
	override	String	fName = "Open Print Form"
	override	String	fShortName = "Open Print Form"
	override	Boolean	fEnabled = true
	
	override function Boolean _SubclassIsEnabled(\
		Object		prgCtx,\
		Dynamic		node,\
		Dynamic		parent		= Undefined )
		
		.fName = "Open Print Form"
		.fShortName = "Open Print Form"
		.fQueryString = str.format( "func=kpointegrations.OpenPrintForm&nodeid=%1", node.DataID )
		
		String query = "SELECT * FROM RM_DocXRef x where x.DocXRefTyp = 'SIGN_ORIGINAL' and x.DataID = " + Str.String(node.DataID)
		
		Assoc res = $SSCOMMON.Utils.execSQL( prgCtx, this, query, false)
		if !res.ok
			return false
		end
		if Length(res.data) == 0
			return false
		end
		
		return .fEnabled
	end
end