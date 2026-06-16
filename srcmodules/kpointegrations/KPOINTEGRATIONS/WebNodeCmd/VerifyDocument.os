package KPOINTEGRATIONS::WebNodeCmd

public Object VerifyDocument inherits KPOINTEGRATIONS::WebNodeCmd::WebNodeCmd
	override	Boolean	fEnabled = TRUE
	override	Dynamic	fName = "Verify Document"
	override	Integer	fMenuSectionID = 2
	override	String	fQueryString = 'func=kpointegrations.VerifySignature&nodeID=%1'
	override	Boolean	fIncludeNextURL = TRUE
	
	override function List _Nodetypes()
		return	{ 144 }
	end
	
	override function String _QueryString(\
		Record		args, \
		Dynamic		node )
		
		String		queryString
		
		queryString = Str.Format( .fQueryString, node.dataID )
		
		return queryString
	end
	
	override function Boolean _SubclassIsEnabled(\
		Object	prgCtx,\				//	Program session.
		Dynamic	node,\					//	WebNodes view row.
		Dynamic	parent = Undefined )	//	WebNodes view row.
		Assoc res
		
		String query = "SELECT * FROM RM_DocXRef x where x.DocXRefTyp = 'SIGN_ORIGINAL' and x.DataID = " + Str.String(node.DataID)
		
		res = $SSCOMMON.Utils.execSQL( prgCtx, this, query, false)
		if !res.ok
			return false
		end
		if Length(res.data) == 0
			return false
		end
		
		return true
	end
end
