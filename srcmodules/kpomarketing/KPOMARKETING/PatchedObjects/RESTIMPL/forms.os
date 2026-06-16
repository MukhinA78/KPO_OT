package KPOMARKETING::PatchedObjects::RESTIMPL

public Object forms inherits RESTIMPL::RestAPIs::forms


	override function Assoc ActionGetDraftProcessesUpdateForm(
		Object		prgCtx,
		Record		request )
	
		Assoc           retVal
	
		String          errMsg
	
		Assoc           returnData
		List            infos
		Assoc           info
		Assoc           checkVal
		Integer         statusCode
	
		Boolean         ok = TRUE
		Assoc           envelope = request.envelope
	
	
		if ( ok )
	
			checkVal = $WFREST.Forms.GetDraftProcessesUpdateInfos( prgCtx, request, envelope )
	
			if ( checkVal.ok == TRUE )
	
				returnData.data = checkVal.data
				infos = checkVal.infos
	
			else
	
				ok = FALSE
				errMsg = checkVal.errMsg
	
			end
	
		end
	
		if ( ok )
	
			returnData.forms = {}
	
			for info in infos
	
				checkVal = ._CreateForm( prgCtx, info, envelope )
	
				if ( checkVal.ok == TRUE )
	
					//copy the columns value to the output, so that it is transfered to the client
					checkVal.data[1].Columns = info.Columns
	
					returnData.forms = { @returnData.forms, checkVal.data[1] }
	
				else
	
					ok = FALSE
					errMsg = checkVal.errMsg
	
					break
	
				end
	
			end
	
		end
	
		if ( ok )
	
			// 200 OK
			statusCode = 200
	
		else
	
			// 500 Internal Server Error
			statusCode = 500
	
		end
	
	
		// TL MODIFICATIONS START
		$KPOMARKETING.WorkUtils.CopyCachedAttrsToWfForm( envelope.draftprocess_id, returnData.forms )	
		// TL MODIFICATIONS ENDS
		retVal.ok = ok
		retVal.errMsg = errMsg
		retVal.statusCode = statusCode
		retVal.data = returnData
	
		return retVal
	
	end

end
