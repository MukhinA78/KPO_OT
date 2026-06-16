package KPOHR::AdminRequestHandlers::Settings::Run

public object runMigrateAfterSAP2 inherits KPOHR::#'KPOHR AdminLLRequestHandler'#
	override	Boolean	fEnabled = true
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		Object		prgCtx		=	.PrgSession()
		Assoc		res, ret, settings = $KPOHR.SettingsUtils.getOldDataMigrateSettings( prgCtx ) 
		/*
		 1. We will be work data form SAP. (What was created after SAP migration).
		 1.1 We will find matching binders in the old schema.
		 1.2 Then we'll update the missing attributes and copy the file content.
		
		 2. We update the data that is not in the SAP.
		 2.1 We will find matching binders in the old schema.
		 2.2 Create it to new schema
		 2.3 Copy the file content.
		*/
		res = $KPOHR.MigrateUtils.getDataAfterSAPMigration( prgCtx )
		if ( !res.ok )
			return res
		end
		boolean ok = false
		recarray data = res.data
		integer i = 1
		for( i = 1; i<=Length( data ); i+=1 )
			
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
				assoc newWSData = $KPOHR.Utils.CreateEmployeeWS(
					prgCtx, 
					Str.StringToInteger( settings.data.dstTemplateWS_ID ),
					Str.StringToInteger( settings.data.dstFolder_ID ),
					newWSName,
					//( binderFIOData.ok && isDefined( binderFIOData.data ) ) ? binderFIOData.data : assoc{}, // values 
					assoc{},
					settings )
				if( newWSData.ok )
					WSDataID = newWSData.nodeId
				else
					$KPOHR.MigrateUtils.putToHistory( prgCtx, BinderDataID, 0, "", 0, "createNewWS-create empty node by template: " + newWSData.errMsg )
					prgCtx.fDBConnect.EndTrans( false )
					continue
				end
			end
			// step One: merge attrs
			res = $KPOHR.MigrateUtils.mergeAttrs( prgCtx, WSDataID, BinderDataID, settings )
			if( !res.ok )
				$KPOHR.MigrateUtils.putToHistory( prgCtx, BinderDataID, WSDataID, "", 0, "mergeAttrs: " + res.errMsg )
				ok = false
			end
			// step Two: copy content
			res = $KPOHR.MigrateUtils.copyContent( prgCtx, WSDataID, BinderDataID, settings ) 
			if( !res.ok )
				
				$KPOHR.MigrateUtils.putToHistory( prgCtx, BinderDataID, WSDataID, "", 0, "copyContent: " + res.errMsg )
				ok = false
			end
			 
			if( ok )
				$KPOHR.MigrateUtils.putToHistory( prgCtx, BinderDataID, WSDataID, "", 1, "success" )
			end
			
			prgCtx.fDBConnect.EndTrans( ok )
			
		end
		
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( ret ) )
	end
end
