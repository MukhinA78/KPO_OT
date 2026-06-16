package KPOINTEGRATIONS::ModifiedImageCallback

public object ICWarehouseProcessingErrors inherits WEBNODE::ModifiedImageCallback::GenericModifiedImageCallback
	override	Dynamic	fALT = "Error processing after OCR"
	override	Boolean	fEnabled = TRUE
	override	Dynamic	fFilename = ''
	override	String	fIMG = ''
	public		String	fTitle
	
	override function Boolean _Enabled( \
		Object	prgCtx, \
		Record	request, \
		Record	node )
		
		Assoc settings = $KPOINTEGRATIONS.ICUtils.getICSettings(prgCtx)
		if !settings.ok || !IsFeature(settings, "main") || !IsDefined(settings.main) || !settings.main.IsActive
			return false
		end
		//we rewrite the features for each call, because this object is static
		.fFilename = "/img/kpointegrations/img/warning.png"
		.fIMG = '<IMG SRC="%1" ALT="%2" title="%3" WIDTH="16" HEIGHT="16" BORDER="0" style="margin-left:5px;">'
		.fTitle = 'Error processing node: %1'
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
			Assoc res = $KPOINTEGRATIONS.ICUtils.getICSettings(prgCtx)
			if !res.ok
				return img
			end			
			//check path
			if !($KPOINTEGRATIONS.ICUtils.checkDocPath(prgCtx, node.DataID, res))
				return img
			end
			
			String err = .getError(prgCtx, node.DataID)
			if length(err) > 0
				.fTitle = Str.Format(.fTitle, err)
				img = ._IMG( prgCtx, request, node )
			end
			
		end
		
		return img
	end
	
	function String getError(Object prgCtx, Integer nodeId)
		String stmt = "select ErrMsg from KPO_Warehouse_ICErrors" + \
						" where DataID = %1"
		stmt = str.format( stmt, nodeId)
		Assoc res = $SSCOMMON.Utils.execSQL( prgCtx, this, stmt, true )
		if !res.ok
			echo(res.errMsg)
			return ''
		end
		if length(res.data) == 0
			return ''
		end
		return res.data[1].ErrMsg
	end
end
