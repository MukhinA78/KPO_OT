package KPOFIN::NodeCallbacks

public object UpdateInvoicePermissions inherits KPOFIN::NodeCallbacks::NodeCallbacks
	
	override	Boolean	fEnabled = true
	override	List	fSubTypes = { 144 }
	/*
	Thanks to this, we will be able to update the rights at any time if business requirements change.
	There is no other sense here.
	This does not affect the standard logic of the invoices.
	*/
	override function Assoc CBCategoriesUpdatePost( \
		Object		dapiCtx, \
		DAPINODE	node, \
		Assoc		updateInfo, \
		Dynamic		context )
		
		if dapiCtx.fSession.Login.UserID == 34901641//Test1
			return assoc{ "ok":true, "errMsg":"", "ApiError":"" }
		end
		
		Object prgCtx = dapiCtx.fPrgCtx
		
		Assoc	settings = $KPOFIN.Utils.getSettings( prgCtx )
		boolean	go = .availabilityDocCheck( prgCtx, node, settings )
		
		if( !go )
			return assoc{ "ok":true, "errMsg": "" }
		end
		
		dapiNode	compaundNode = DAPI.GetNodeByID( prgCtx.DapiSess(), DAPI.BY_DATAID, node.pPARENTID )
		if( isError( compaundNode ) )
			return assoc{ "ok":true, "errMsg": "" }
		end
		string	logicalParent = .getLogicalParent( prgCtx, node.pID, settings )
		Dynamic res = $Kpofin.Utils.setInvoicePermission( prgCtx, settings, node, compaundNode, updateInfo, logicalParent )
		if !res.ok
			return res
		end
		return assoc{ "ok":true, "errMsg": "" }
	end
end