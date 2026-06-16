package KPOHR::AdminRequestHandlers::Settings::Process

public object wsMergeBindersProcess inherits KPOHR::#'KPOHR AdminLLRequestHandler'#
	override	Boolean	fEnabled = true
	override	List fPrototype = {
					{ "data",StringType, "Data for merge", false, Undefined }
				}
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		Object		prgCtx		=	.PrgSession()
		assoc logInfo
		r.data[1] = "["
		r.data[length(r.data)] = "]"
		dynamic data = Web.FromJSON( r.data )
		integer i = 1
		assoc	res, ret = assoc{ "ok" : true }, settings = $KPOHR.SettingsUtils.getOldDataMigrateSettings( prgCtx ) 
		boolean ok
		for( i = 1; i<=Length( data ); i+=1 )
			logInfo = Assoc{	"BinderDataID":0,
								"WSDataID":0, 
								"BinderName":"",
								"Status":0,
								"Message":""}
			ok = true
			prgCtx.fDbConnect.StartTrans()
			
			integer WSDataID = data[i].WS_DataID
			integer BinderDataID = data[i].B_DataID
			if( !IsDefined( WSDataID ) ) 
				DAPINODE oldNode = DAPI.GetNodeByID( prgCtx.DSession().fSession, DAPI.BY_DATAID, BinderDataID )
				string newWSName = oldNode.pName
				
				// create new WS
				//integer binderCatID = settings.data.srcCategoryID
				//integer binderPersonAttrID = settings.data.srcKeyPersonAttrID
				//integer binderPersonFullNameFieldID = settings.data.srcKeyPersonFullNameID
				//assoc binderFIOData = $KPOHR.MigrateUtils.getBinderFIOData( prgCtx, oldNode, binderCatID, binderPersonAttrID, binderPersonFullNameFieldID )
				assoc binderFIOData = $KPOHR.MigrateUtils.parseFIO(Str.Compress(Str.Trim(Str.Elements(newWSName, "(")[1])))
				assoc newWSData = $KPOHR.Utils.CreateEmployeeWS(
					prgCtx, 
					Str.StringToInteger( settings.data.dstTemplateWS_ID ),
					Str.StringToInteger( settings.data.dstFolder_ID ),
					newWSName,
					binderFIOData,
					//assoc{},
					settings )
				if( newWSData.ok )
					WSDataID = newWSData.nodeId
				else
					//$KPOHR.MigrateUtils.putToHistory( prgCtx, BinderDataID, 0, "", 0, "createNewWS-create empty node by template: " + newWSData.errMsg )
					logInfo.BinderDataID = BinderDataID
					logInfo.Message = "createNewWS-create empty node by template: " + newWSData.errMsg
					prgCtx.fDBConnect.EndTrans( false )
					$KPOHR.MigrateUtils.putToHistory( prgCtx, logInfo.BinderDataID, logInfo.WSDataID, logInfo.BinderName, logInfo.Status, logInfo.Message )
					continue
				end
			end
			// step One: merge attrs
			res = $KPOHR.MigrateUtils.mergeAttrs( prgCtx, WSDataID, BinderDataID, settings )
			if( !res.ok )
				//$KPOHR.MigrateUtils.putToHistory( prgCtx, BinderDataID, WSDataID, "", 0, "mergeAttrs: " + res.errMsg )
				logInfo.BinderDataID = BinderDataID
				logInfo.WSDataID = WSDataID
				logInfo.Message = "mergeAttrs: " + res.errMsg
				ok = false
			end
			// step Two: copy content
			res = $KPOHR.MigrateUtils.copyContent( prgCtx, WSDataID, BinderDataID, settings ) 
			if( !res.ok )
				//$KPOHR.MigrateUtils.putToHistory( prgCtx, BinderDataID, WSDataID, "", 0, "copyContent: " + res.errMsg )
				logInfo.BinderDataID = BinderDataID
				logInfo.WSDataID = WSDataID
				logInfo.Message = "copyContent: " + res.errMsg
				ok = false
			end
			
			if( ok )
				//$KPOHR.MigrateUtils.putToHistory( prgCtx, BinderDataID, WSDataID, "", 1, "success" )
				logInfo.BinderDataID = BinderDataID
				logInfo.WSDataID = WSDataID
				logInfo.Status = 1
				logInfo.Message = "success"
			end
			
			prgCtx.fDBConnect.EndTrans( ok )
			$KPOHR.MigrateUtils.putToHistory( prgCtx, logInfo.BinderDataID, logInfo.WSDataID, logInfo.BinderName, logInfo.Status, logInfo.Message )
			
		end
		
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( ret ) )
	end
	
	function void _test()
		Object prgCtx = $sscommon.Utils.GetAdminPrgCtx()
		Integer WSDataID = 4717288 //Izbassarov Arman
		Integer BinderDataID = 4361885 //Izbassarov Arman
		Assoc settings = $KPOHR.SettingsUtils.getOldDataMigrateSettings( prgCtx ) 
		Dynamic res = $KPOHR.MigrateUtils.mergeAttrs( prgCtx, WSDataID, BinderDataID, settings )
		echo( res) 
	end
end
