package KPODOCEXTENSION::GenericModifiedImageCallback

public object isRestricted inherits WEBNODE::ModifiedImageCallback::GenericModifiedImageCallback
	override	Dynamic	fALT = "Restricted"
	override	Boolean	fEnabled = true
	override	Dynamic	fFilename = ''
	override	String	fIMG = ''
	public		String	fTitle
	
	override function Boolean _Enabled( \
		Object	prgCtx, \
		Record	request, \
		Record	node )
		
		//we rewrite the features for each call, because this object is static
		.fFilename = "/img/kpodocextension/img/restricted.png"
		.fIMG = '<IMG SRC="%1" ALT="%2" title="%3" WIDTH="12" HEIGHT="12" BORDER="0" style="margin-left:5px;">'
		.fTitle = 'Restricted'
		return .fEnabled
	end
	
	override function Assoc Registration()
		Assoc	a
		// TRUE 	- for include types
		// FALSE 	- for exclude, FALSE + {} means this callback will be registered fo all types
		a.include = true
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
			assoc settings = $Kpodocextension.RestrictUtils.getRestrictedSettings( prgCtx )
			if ( .availabilityCheck( prgCtx, node, settings ) )
				img = ._IMG( prgCtx, request, node )
			end
		end
		
		return img
	end
	
	function boolean availabilityCheck( object prgCtx, record nodeRec, assoc settings )
		
		if IsError( settings ) || IsUnDefined( settings )
			
			return false
		end
		
		dapinode node = DAPI.GetNodeByID(prgCtx.DapiSess(), DAPI.BY_DATAID, nodeRec.DataID )
		if( isError( node ) )
			return false
		end
		
		if !IsFeature( settings, 'RestrictingClassificationID' ) || IsUnDefined( settings.RestrictingClassificationID )
			
			return false
		end
		
		assoc nodeClssifications = $Doctemplates.Util.GetClassifications( prgCtx, node, true )
		if ( !nodeClssifications.ok )
			
			return false
		end
		
		Dynamic	cl
		for cl in nodeClssifications.data
			
			if ( cl.pID == settings.FinanceInvoicesClassificationID || cl.pID == settings.RestrictingClassificationID )
				return true
			end
		end
		
		return false
	end
end