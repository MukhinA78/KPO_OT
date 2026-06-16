package KPOMARKETING::EventScripts

public Object CreateDocAttributeLinkInAttachments inherits KPOMARKETING::GeneralCallback
	
	public		String	fKPO_CreateDocAttributeLinkInWFAttachments = 'KPO: Marketing: Create link for doc in attribute in WF attachments'
				String	fAttrName = "PDF for Signature"
	
	Script KPO_CreateDocAttributeLinkInWFAttachments
		
		function Assoc CreateDocAttributeLinkExecute(\
			Object			prgCtx,\ 
			WAPIWORK		work,\ 
			Integer			workID,\ 
			Integer			subWorkID,\ 
			Integer			taskID,\ 
			Integer			returnSubWorkID,\ 
			Integer			returnTaskID,\ 
			Dynamic			extraData )
			
			Assoc		retVal = Assoc{"ok":true, "errMsg":""}
			Object		pkgType = $WFMain.WFPackageSubsystem.GetItemByName( 'DAPIAttachments' )
			Assoc		res, attrVals
			String		textSQL = "select Data_UserData from WData where Data_WorkID = %1 and Data_SubWorkID = %2 and Data_Type = %3 and Data_SubType = %4"
			 
			Dynamic		docID, attachID, resSQL
				
			res = $KPOMARKETING.WfAttrUtils.GetWorkAttrValues( prgCtx, workID, work )
			
			if ( !res.ok )
				return res
			end
			
			attrVals = res.value
			
			if ( IsDefined( .fAttrName ) && IsFeature( attrVals, .fAttrName ) && \
				IsDefined( attrVals.( .fAttrName ) ) && Length( attrVals.( .fAttrName ) ) > 0 )
			
				docID = attrVals.( .fAttrName )[1]
			end
			
			if ( IsUndefined(docID) )
				retVal.ok = false
				retVal.errMsg = "PDF for Signature attribute is undefined"
				return retVal
			end
			
			textSQL = Str.Format( textSQL, workID, subWorkID, pkgType.fType, pkgType.fSubType)
			resSQL = CAPI.Exec( prgCtx.fDbConnect.fConnection, textSQL )
			
			if( IsNotError( resSQL ) && Length( resSQL ) > 0 )
				attachID = Str.StringToInteger( resSQL[1].Data_UserData )
			else
				retVal.ok = false
				retVal.errMsg = "Error getting Attachments node ID"
				return retVal
			end
			
			res = $WFInitiateFromItem.Utils.CreateAlias( prgCtx, docID, attachID )
			if !res.ok
				return assoc{"ok":false, "errMsg":res.errMsg}
			end
			
			return retVal
		end
		
	endscript

end
