package KPOINTEGRATIONS::WebNodeCmd

public object Unlilink inherits WEBNODE::WebNodeCmd
	
	override	Boolean	fEnabled = True
	override	Boolean	fIncludeNextURL = True
	override	Integer	fMenuSectionID = 7
	override	Dynamic	fName = [PMEUNILINK_LABELS.UnilinkCMD]
	override	String	fQueryString = 'func=pmeuni.unilink&objId=%1'
	
	override function List _Nodetypes()
			
		return	{ 144/*attach*/, 749/*email*/ }
	end
	
	override function String _QueryString(\
		Record		args, \
		Dynamic		node )
		
		String		queryString
		
		queryString = Str.Format( .fQueryString, node.dataID )
		
		return queryString
	end
end