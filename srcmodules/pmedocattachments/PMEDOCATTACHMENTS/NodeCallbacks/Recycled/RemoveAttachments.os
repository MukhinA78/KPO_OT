package PMEDOCATTACHMENTS::NodeCallbacks::Recycled

public object RemoveAttachments inherits PMEDOCATTACHMENTS::NodeCallbacks::NodeCallbacks

	override 	Boolean fEnabled = true
	override	List fApplTypes = {144}
	override	List fSubTypes = {144}
	
	override function Assoc CBDeleteInfo( \
		DAPINODE	node, \
		Dynamic		deleteInfo, \
		Dynamic		context = UNDEFINED )
		
		String		errMsg
		Dynamic		apiError
		
		Integer		status = DAPI.OK
		Boolean		ok = true
		
		//Object		prgCtx = $sscommon.Utils.GetAdminPrgCtx()
		//Boolean 	isRecycled = $SSCommon.Utils.IsRecycled( prgCtx, node.pID )
		//if( isRecycled )
		//	String 		sqlDelHistory = "delete from [PMERestoreAttachmentsHistory] where abs( LinkedNodeID ) = abs( " + Str.String( node.pID ) + ") or abs( DeletedNodeID ) = abs( " + Str.String( node.pID ) + ")"
		//	$SSCOMMON.Utils.execSQL( prgCtx, this, sqlDelHistory, true )
		//end
		
		return assoc{"OK" : ok, "ErrMsg" : errMsg, "Status" : status, "ApiError" : apiError }
	end
end
