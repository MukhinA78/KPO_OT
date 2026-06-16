package KPOINTEGRATIONS::LLRequestHandlers::EDS

public Object SaveSignatured inherits KPOINTEGRATIONS::LLRequestHandlers::#'KPOINTEGRATIONS LLRequestHandler'#
	override	Boolean	fEnabled = true
	override	Dynamic	fPrototype = {\
					{ "parentID", IntegerType, "Parent ID", TRUE, Undefined}, \
					{ "origNodeID", IntegerType, "Original node ID", TRUE, Undefined}, \
					{ "base64Data", StringType, "base64 data", TRUE, Undefined} \
				}
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		Object	prgCtx	= $SSCommon.Utils.getAdminPrgCtx()
		Dynamic res
		
		CAPICONNECT	con = prgCtx.fDbConnect.fConnection
		CAPI.StartTransaction( con )
		
		Dynamic settings = CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'KPOINTEGRATIONS', 'EDSSettings' )
		
		if IsUndefined( settings ) or IsError( settings )
			CAPI.EndTransaction( con, CAPI.rollback )
			return .err( ctxOut, "Settings for EDS not set "  + Str.String( settings ) )
		end
		
		dapinode origNode = DAPI.GetNodeById( prgCtx.DSession().fSession, DAPI.BY_DATAID, r.origNodeID )
		if( isError( origNode ) )
			CAPI.EndTransaction( con, CAPI.rollback )
			return .err( ctxOut, Str.Format( "Can't get node ID = %1 : %2", r.nodeID, Str.String( origNode ) ) )
		end
		
		Bytes data = Bytes.FromBase64( r.base64Data )
		if IsError(data)
			CAPI.EndTransaction( con, CAPI.rollback )
			return .err( ctxOut, "Can`t convert base64 to bites" )
		end
		
		//
		res = $KPOINTEGRATIONS.SignUtils.CreateAttachment( prgCtx, settings.rootfolder_ID, origNode, data )
		if !res.ok
			CAPI.EndTransaction( con, CAPI.rollback )
			return .err( ctxOut, "Create attachment : " + Str.String( res.errMsg ) )
		end
		
		DAPINODE signNode = res.data
		
		//Save sign info to database service
		res = $KPOINTEGRATIONS.SignUtils.saveInfoToService( prgCtx, origNode, signNode )
		if !res.OK
			//DAPI.DeleteNode(signNode) 
			CAPI.EndTransaction( con, CAPI.rollback )
			return .err( ctxOut,  "Save info : " + Str.String( res.errMsg ) )
		end
		String giud = res.data
		
		//Create xReference
		res = $KPOINTEGRATIONS.SignUtils.CreateXReference( prgCtx, origNode.pID, signNode.pID, "SIGN_ORIGINAL", giud)
		if !res.ok
			//DAPI.DeleteNode(signNode)
			CAPI.EndTransaction( con, CAPI.rollback )
			return .err( ctxOut, "Create Xref : " + Str.String( res.errMsg ) )
		end
		
		CAPI.EndTransaction( con, CAPI.COMMIT )
		return .ok( ctxOut, 
		//Str.Format("<b>Document signed!</b> %1<br><a href='/otcs/cs.exe?func=ll&objaction=overview&objid=%2'>Overview signature</a>", ( res.data ) ? res.data : '', signNode.pID ),
		"<b>Document signed!</b>",
		Str.Format("%1/info/%2/signers", settings.host_port, giud	))
	end
	
	function String generateMessage(Assoc retVal, String success = Undefined)
		String value
		if IsDefined(retVal.errMsg) && length(retVal.errMsg) > 0
			value = "<b>Error:</b> " + retVal.errMsg
		else
			if retVal.ok
				if IsDefined(success)
					value = success
				else
					value = "<b>Success!</b>"
				end
			else
				value = "<b>Error!</b>"
			end
		end
		Assoc	options = Assoc{"type" : "Messages",
								"style" : retVal.ok ? "success" : "error",
								"values" : { value } }
		return .HTMLControl( options ) 
	end
	
	function dynamic err( dynamic ctxOut, string err )
		assoc ret = Assoc{"ok":false, "data":Undefined, "errMsg":err }
		ret.message = .generateMessage( ret )
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( ret ) )
	end
	
	function dynamic ok( dynamic ctxOut, string message, string url )
		assoc ret = Assoc{"ok":true, "data":Undefined, "errMsg":Undefined, "infoSigners": url}
		ret.message = .generateMessage( ret, message )
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( ret ) )
	end
end
