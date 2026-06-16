package KPOFIN::WFPerformerEventScripts

public object WFPerformerEventScript inherits WFMAIN::CallbackEventScripts::PerformerCallbackScripts
	override	Boolean	fEnabled = false
	
	function Assoc GetGroupByName( Object uapiCtx, String groupName )
		
		Boolean		ok = TRUE
		Integer		groupID = UNDEFINED
		Assoc		retval
		
		retval.ok = TRUE
		
		// Cannot use $LLiApi.UsersPkg.GetUserByLoginName( uSession, groupName ) because
		// it fails also if user/group is not existing. Also criteria for type, and deleted are not possible.
		CAPIConnect	cnct = uapiCtx.fDBConnect.fConnection
		Dynamic groups = CAPI.Exec( cnct, "select * from KUAF where Type=:A1 and SpaceID=0 and Name=:A2 and Deleted=0", UAPI.Group, groupName )
		if ( IsError( groups ) )
			ok = false
			retval.ok = false
			retval.errMsg = Str.Format( [OTSAPWKSP_ERROR.CheckingExistanceOfGroupFailedDatabaseQueryFailedForName1], groupName )
		else
			if Length( groups ) > 0
				Record groupRecord = groups[ 1 ]
				groupID = groupRecord.ID
			end
		end
		
		if ( ok )
			if ( IsDefined( groupID ) )
				retval.groupExists = TRUE
				retval.groupID = groupID
			else
				retval.groupExists = FALSE
			end
		end
		
		return retval
	end
end
