package PMEDOCATTACHMENTS::SimpleJobs::updateSubAttachmentsRights

public object updateSubAttachmentsRights inherits PMEDOCATTACHMENTS::SimpleJobs::PMEDocAttachmentsSimpleJobs

	override	Dynamic	fKey = "PMEDOCATTACHMENTS_updateSubAttachmentsRights"
	override	String	fName = "Distributed_Agent_updateSubAttachmentsRights"
	override	Boolean	fEnabled = true

	override function Assoc GetFingerprint() 
			
		Assoc 		rtnVal
		String		errMsg
		Dynamic		apiError
		String		fingerprint
		
		Boolean		ok	= true
		
		fingerPrint = Str.Format( "%1_%2", .Key(), Math.Random( 100000000 ) )
		
		rtnVal.ok = ok
		rtnVal.errMsg = errMsg
		rtnVal.apiError = apiError
		rtnVal.fingerprint = fingerprint
	
		return rtnVal	
	end
	
	override function Assoc Map()
		
		Assoc 		rtnVal
		String		errMsg
	
		Boolean		ok			= TRUE	
		RecArray	errDetail	= Undefined
		Object		prgCtx = $sscommon.Utils.GetAdminPrgCtx()
		Assoc 		iterData, initData = $PMEDOCATTACHMENTS.Utils.getDataForUpdateSubAttachmentsRights( prgCtx, 25 )
		Dynamic		item
		$PMEDOCATTACHMENTS.Utils.PurRecordToPMEUpdateAttachLog( prgCtx, "Message", "Start update attachments rights Job")
		if( initData.ok )
			Integer iter = 1
			for item in initData.dataForUpdate
				$PMEDOCATTACHMENTS.Utils.PurRecordToPMEUpdateAttachLog( prgCtx, "Message", "Start iteration " + Str.String( iter ) + " of " + Str.String( Length( initData.dataForUpdate ) ) )
				$PMEDOCATTACHMENTS.Utils.PurRecordToPMEUpdateAttachLog( prgCtx, "Message", "Try update rights for objects " + Str.ValueToString( item ) )
				//
				iterData = $PMEDOCATTACHMENTS.Utils.updateAttachSubFolderRightsPartial( prgCtx, item )
				//
				if( !iterData.ok )
					$PMEDOCATTACHMENTS.Utils.PurRecordToPMEUpdateAttachLog( prgCtx, "Error", iterData.errMsg )
				end
				$PMEDOCATTACHMENTS.Utils.PurRecordToPMEUpdateAttachLog( prgCtx, "Message", "Try update rights status : " + Str.ValueToString( iterData.ok ) )
				$PMEDOCATTACHMENTS.Utils.PurRecordToPMEUpdateAttachLog( prgCtx, "Message", "End iteration " + Str.String( iter ) )
				iter +=1
			end
		end
		$PMEDOCATTACHMENTS.Utils.PurRecordToPMEUpdateAttachLog( prgCtx, "Message", "End Job")
		rtnVal.ok = ok
		rtnVal.errMsg = errMsg
		rtnVal.errDetail = errDetail
		 
		return rtnVal
		
	end
end
