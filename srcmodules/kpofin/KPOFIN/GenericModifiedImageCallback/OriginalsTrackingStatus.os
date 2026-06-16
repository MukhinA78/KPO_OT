package KPOFIN::GenericModifiedImageCallback

public Object OriginalsTrackingStatus inherits WEBNODE::ModifiedImageCallback::GenericModifiedImageCallback
	override	Dynamic	fALT = "Originals Tracking status"
	override	Boolean	fEnabled = TRUE
	override	Dynamic	fFilename = ''
	override	String	fIMG = ''
	public		String	fTitle
	
	override function Boolean _Enabled( \
		Object	prgCtx, \
		Record	request, \
		Record	node )
		
		//we rewrite the features for each call, because this object is static
		.fFilename = "/img/kpofin/img/In_Progress.png"
		.fIMG = '<IMG SRC="%1" ALT="%2" title="%3" WIDTH="12" HEIGHT="12" BORDER="0" style="margin-left:5px;">'
		.fTitle = 'Originals in progress of workflow'
		return .fEnabled
	end
	
	override function Assoc Registration()
		Assoc	a
		// TRUE 	- for include types
		// FALSE 	- for exclude, FALSE + {} means this callback will be registered fo all types
		a.include = TRUE 
		a.applTypes = {136}
		a.nodetypes = {136}
		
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
			assoc settings = $kpofin.Utils.getSettings( prgCtx )
			assoc tSettings = $kpofin.Utils.getFCOrigDocTrackSettings( prgCtx )
			if ( .availabilityCheck( prgCtx, node, settings, tSettings ) )
				img = ._IMG( prgCtx, request, node )
			end
		end
		
		return img
	end
	
	function boolean availabilityCheck( object prgCtx, record nodeRec, assoc settings, assoc tsettings )
		
		//Boolean		go = false
		
		if IsError( settings ) || IsUnDefined( settings )
			
			return false
		end
		
		dapinode node = DAPI.GetNodeByID(prgCtx.DapiSess(), DAPI.BY_DATAID, nodeRec.DataID )
		if( isError( node ) )
			return false
		end
				
		if !IsFeature( settings, 'FinanceCompoundInvoicesClassificationID' ) || IsUnDefined( settings.FinanceCompoundInvoicesClassificationID )
			return false
		end
		
			
		assoc nodeClssifications = $Doctemplates.Util.GetClassifications( prgCtx, node, true )
		if ( !nodeClssifications.ok )
			
			return false
		end
		
		Dynamic	cl
		for cl in nodeClssifications.data
			if (cl.pID == settings.FinanceCompoundInvoicesClassificationID)
				Object llnode
				Assoc nodeData
				llnode = $LLIAPI.LLNodeSubsystem.GetItem( node.pSubType )
				nodeData = llnode.NodeCategoriesGet( node )
				dynamic attrData
				
				if( nodeData.OK )
					attrData = nodeData.AttrData
				else
					return false
				end
				List ArchiveAcceptedValue = $SSCOMMON.Utils.GetAttributeValueFromCategory(attrData, tsettings.CategoryODT, tsettings.AttrODTArchiveAccepted)
				if !( IsUndefined(ArchiveAcceptedValue) || length(ArchiveAcceptedValue) == 0 || IsUndefined(ArchiveAcceptedValue[1]) )
					.fFilename = "/img/kpofin/img/check.png"
					.fTitle = 'Originals accepted by Archive'
					
					return true
				end
				
				List InitiatedValue = $SSCOMMON.Utils.GetAttributeValueFromCategory(attrData, tsettings.CategoryODT, tsettings.AttrODTInitiated)
				if !( IsUndefined(InitiatedValue) || length(InitiatedValue) == 0 || IsUndefined(InitiatedValue[1]) 	)
					return true
				else
					return false
				end
				
			end
		end
		
		return false
		
	end
end
