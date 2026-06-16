package KPODOCEXTENSION::WebNodeAction

public Object addCoverSheet inherits KPODOCEXTENSION::WebNodeAction::WebNodeAction
	
	override boolean fEnabled = True
	
	override function list _Nodetypes() 
		
		return { $TypeDocument }
		
	end
	
	


	override function Assoc _SubclassExecute(\
		Object		webNode,\
		Record		request )

		Assoc			response = ._NewResponse()
		Object			prgCtx = request.prgCtx
		Dapinode		node = request.node
		DAPINODE		pnode = DAPI.GetNodeByID( prgCtx.DapiSess(), DAPI.BY_DATAID, node.pPARENTID )
		List			foundCoverSheets
		/*String			fileExt = "xlsx" //temp TEM
		String			nameCoverSheet = pnode.pName + " Cover Sheet." + fileExt*/
		String			nameCoverSheet = pnode.pName + "% Cover Sheet"
		Dynamic			res
		
		foundCoverSheets = DAPI.ListSubNodes( pnode, Str.Format(" Name like '%1%2' ", nameCoverSheet, '%') )
		
		if IsNotError(foundCoverSheets) && Length(foundCoverSheets) > 0
			//$SSCommon.TemplateUtils.DeletePreviousTempFiles( prgCtx )
			
			String delSql = "delete from [SAPDM_DOC_TEMP_AUX] where [Guid] = N'%1'"
			delSql = Str.format( delSql, node.pGUID )
			Assoc sqlRes = $SSCOMMON.Utils.execSQL( prgCtx, this, delSql, true )
			
			//merge only for xls and pdf, try to convert word formats
			/*DAPIVERSION ver = DAPI.GetVersion( foundCoverSheets[1], DAPI.VERSION_GET_CURRENT )
			String extension = Str.Elements( ver.pFILENAME, "." )[ length( Str.Elements( ver.pFILENAME, "." ) ) ]
			
			if Str.Lower(extension) == 'doc' || Str.Lower(extension) == 'docx'
				res = $KPODOCEXTENSION.MergeUtils.convertWordToPDF( prgCtx, foundCoverSheets[1] )
				
				if !res.ok
					response.error.message = res.errMsg
					return response
				end
				
			end*/
			
			res = $KPODOCEXTENSION.MergeUtils.merge( prgCtx, node.pID, foundCoverSheets[1].pID )
			if !res.ok
				response.error.message = res.errMsg
			end
		else
			response.error.message = Str.Format( 'Please check if a cover sheet with name "%1" exists', nameCoverSheet )
		end
		
		if isFeature(request,'NextURL')
			response.location = request.NextURL
		else
			response.location = Str.format("%1?func=ll&objId=%2&objAction=browse", request.SCRIPT_NAME, node.pPARENTID)
		end

		return response

	end

end
