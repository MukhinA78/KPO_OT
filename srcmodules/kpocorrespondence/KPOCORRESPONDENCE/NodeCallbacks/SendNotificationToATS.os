package KPOCORRESPONDENCE::NodeCallbacks

public object SendNotificationToATS inherits KPOCORRESPONDENCE::NodeCallbacks
	override	Boolean	fEnabled = true // Before installing the base modules must be able to "false"
	override	List	fSubTypes = {144}
	
	override function Assoc CBCreate( \
			Object		dapiCtx, \
			DAPINODE	node, \
			Assoc		createInfo, \
			Dynamic		context )
			
			Assoc		rtnVal
			String		errMsg
			Dynamic		apiError
			
			Boolean		ok = TRUE
			Object prgCtx = $sscommon.Utils.GetAdminPrgCtx()
			
			if !(.IsCorrespondence(prgCtx, node.pID))
				rtnVal.ok = ok
				rtnVal.errMsg = errMsg
				rtnVal.apiError = apiError
				return rtnVal
			end
			
			
			//we not catch errors, write into log file
			$KPOCORRESPONDENCE.Utils.SendToATS(prgCtx, node.pID, "Create")
		
			rtnVal.ok = ok
			rtnVal.errMsg = errMsg
			rtnVal.apiError = apiError
		
			return rtnVal
		end

	
	override function Assoc CBDeleteInfo( \
			DAPINODE	node, \
			Dynamic		deleteInfo, \
			Dynamic		context = UNDEFINED )
		            
			Assoc		rtnVal
			String		errMsg
			Dynamic		apiError
		            
			Integer		status = DAPI.OK
			Boolean		ok = TRUE
		 	Object prgCtx = $sscommon.Utils.GetAdminPrgCtx()
			
			if !(.IsCorrespondence(prgCtx, node.pID))
				rtnVal.ok = ok
				rtnVal.errMsg = errMsg
				rtnVal.apiError = apiError
				return rtnVal
			end
			
			//we not catch errors, write into log file
			$KPOCORRESPONDENCE.Utils.SendToATS(prgCtx, node.pID, "Delete")
		 
			if IsUndefined( rtnVal.OK )         
		
				rtnVal.OK = ok  
				rtnVal.ErrMsg = errMsg
				rtnVal.ApiError = apiError
				rtnVal.Status = status    
		
			end
		
			return rtnVal
		
		end

	
	override function Assoc CBCategoriesUpdatePost( \
			Object		dapiCtx, \
			DAPINODE	node, \
			Assoc		updateInfo, \
			Dynamic		context )
			
			Assoc		rtnVal
			String		errMsg
			Dynamic		apiError
			
			Boolean		ok = TRUE
			Object prgCtx = $sscommon.Utils.GetAdminPrgCtx()
			
			if !(.IsCorrespondence(prgCtx, node.pID))
				rtnVal.ok = ok
				rtnVal.errMsg = errMsg
				rtnVal.apiError = apiError
				return rtnVal
			end
			
			//we not catch errors, write into log file
			$KPOCORRESPONDENCE.Utils.SendToATS(prgCtx, node.pID, "Update")
		
			if IsUndefined( rtnVal.OK )	
				rtnVal.OK = ok
				rtnVal.ErrMsg = errMsg
				rtnVal.ApiError = apiError
			end
			
			return rtnVal
		end
		
		override function Assoc CBMovePost( \
			Object		dapiCtx, \
			DAPINODE	node, \
			Assoc		moveInfo, \
			Dynamic		context )
			
			Assoc		rtnVal
			String		errMsg
			Dynamic		apiError
			
			Boolean		ok = TRUE
			Object prgCtx = $sscommon.Utils.GetAdminPrgCtx()
			
			if !(.IsCorrespondence(prgCtx, node.pID))
				rtnVal.ok = ok
				rtnVal.errMsg = errMsg
				rtnVal.apiError = apiError
				return rtnVal
			end
			
			
			//we not catch errors, write into log file
			$KPOCORRESPONDENCE.Utils.SendToATS(prgCtx, node.pID, "Create")
		
			if IsUndefined( rtnVal.OK )	
				rtnVal.OK = ok
				rtnVal.ErrMsg = errMsg
				rtnVal.ApiError = apiError
			end
			
			return rtnVal
		end
		
		override function Assoc CBRename( \
			Object		dapiCtx, \
			DAPINODE	node, \
			Dynamic		newName, \
			Dynamic		context )
			
			Assoc		rtnVal
			String		errMsg
			Dynamic		apiError
			
			Boolean		ok = TRUE
			
			Object prgCtx = $sscommon.Utils.GetAdminPrgCtx()
			
			if !(.IsCorrespondence(prgCtx, node.pID))
				rtnVal.ok = ok
				rtnVal.errMsg = errMsg
				rtnVal.apiError = apiError
				return rtnVal
			end
			
			//we not catch errors, write into log file
			$KPOCORRESPONDENCE.Utils.SendToATS(prgCtx, node.pID, "Rename")
		
			if IsUndefined( rtnVal.OK )	
				rtnVal.OK = ok
				rtnVal.ErrMsg = errMsg
				rtnVal.ApiError = apiError
			end
			
			return rtnVal
		end
	
	function Boolean IsCorrespondence(Object prgCtx, Integer nodeID)
		Dynamic res
			
		res = CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'kpocorrespondence', 'CorrSettings' )
				
		if IsUndefined( res ) or IsError( res )
			return false
		end			
			
		Integer rootFolder = res.rootfolder_ID
		
		Dynamic			dbResults
		String			sqlStatement
		Object			dbConnect = prgCtx.fDbConnect
		CAPICONNECT 	LLConnect = dbConnect.fConnection
		
		sqlStatement = 	"select * from DTreeAncestors d" + \
  						" where d.DataID = " + Str.String(nodeID) + \
  						" and d.AncestorID = " + Str.String(rootFolder)
		dbResults = CAPI.Exec( LLConnect, sqlStatement)
				
		if IsError( dbResults )
			return false				
		end
		
		If Length(dbResults) > 0
			return true
		end
		
		return false
	end
		

	
	

end
