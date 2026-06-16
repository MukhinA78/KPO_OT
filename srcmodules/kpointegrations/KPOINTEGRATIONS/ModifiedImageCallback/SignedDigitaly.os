package KPOINTEGRATIONS::ModifiedImageCallback

public Object SignedDigitaly inherits WEBNODE::ModifiedImageCallback::GenericModifiedImageCallback
	override	Dynamic	fALT = "Document signed digitally"
	override	Boolean	fEnabled = TRUE
	override	Dynamic	fFilename = '/img/kpointegrations/img/signed.png'
	override	String	fIMG = '<IMG SRC="%1" ALT="%2" title="%3" WIDTH="21" HEIGHT="12" BORDER="0" style="margin-left:5px;">'
	public		String	fTitle = "Document signed digitally"
	
	override function Boolean _Enabled( \
		Object	prgCtx, \
		Record	request, \
		Record	node )
		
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
	
	override function Assoc Registration()
		Assoc	a
		// TRUE 	- for include types
		// FALSE 	- for exclude, FALSE + {} means this callback will be registered for all types
		a.include = TRUE
		a.applTypes = {144}
		a.nodetypes = {144}
		
		return a
	end
	
	override function String _IMG( \
		Object	prgCtx, \
		Record	request, \
		Record	nodeRec )
		
		return Str.Format(	.fIMG, \
							.fFilename, \
							//._URL( prgCtx, request, nodeRec ), \
							._ALT( prgCtx, request, nodeRec ), \
							.fTitle )
	end
	
	override function String Execute(\
			Object	prgCtx,\
			Record	request,\
			Record	node )
		
		String	img
		
		if ( ._Enabled( prgCtx, request, node ) )
			img = ._IMG( prgCtx, request, node )
		end
		
		return img
	end
end
