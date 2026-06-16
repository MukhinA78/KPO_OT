package SAPDMUTILS

public object UserUtils inherits SAPDMUTILS::SapdmutilsRoot

	//Gets user ID by login or group ID by Name
	public function Integer GetIDByName(String userName, Object prgCtx, Integer domainID = 0)
		Integer userID = 0
		
		if (IsDefined(userName) && Length(userName) > 0)	
			SqlConnection sqlCnct = SQL.AllocFromConnect(prgCtx.fDBConnect.fConnection)
	
			Dynamic result = Sql.Exec(sqlCnct, SQL.NoCache, \
			   "select * from KUAF where Type in (0,1) and SpaceID=:A1 and lower(Name)=:A2 and Deleted=0", Str.ValueToString(domainID), Str.Lower(userName))
		
			if !IsError(result)
				if (Length(result) > 0)
					userID = result[1].ID
				end
			end
		end
		
		return userID	
	end

	public function String GetLocale(Object prgCtx)
	 return $Webll.UserSettingsSubsystem.GetItem("General" ).SettingsGet( prgCtx, 0 ).Settings.localeType
	end

	/*
	Author: Oleg Khripko
	Purpose: ????????? ??????? ???????????????? ??????, ??? ?????????? ????????????. ?? ?????????, ???????????? - Admin
	*/
	
	public function Object GetPrgCtx( String userName = "Admin" )
	
		Object		prgCtx = Undefined
		Dynamic		databaseName = $Kernel.SystemPreferences.GetPrefGeneral( 'DftConnection' )
	
		Assoc		loginInfo = Assoc.CreateAssoc()
					loginInfo.DBConnection = databaseName
					loginInfo.User = userName
					loginInfo.Password = Undefined
		
		Assoc	prgAssoc = $LLIApi.PrgSession.CreateNewNamed( loginInfo.DBConnection, { loginInfo.User, loginInfo.Password } )
		if( prgAssoc.ok ) 
			prgCtx = prgAssoc.pSession
			if !isDefined(prgCtx.fUSession)
				prgCtx.fUSession = $LLIApi.UapiSession.New( prgCtx.fDBConnect )
				if !isDefined(prgCtx.fUSession.fUserId)
					prgCtx.fUSession.fUserId = $SAPDMUTILS.Utils.GetUserIDByName(userName, prgCtx)
				end
				if !isDefined(prgCtx.fUSession.fSession)
					prgCtx.fUSession.fSession = UAPI.AllocSession( prgCtx.fDBConnect.fLogin )
				end
				if !isDefined(prgCtx.fUSession.fPrgCtx)
					prgCtx.fUSession.fPrgCtx = prgCtx
				end
			end
		end	
		
		return prgCtx
	end

	//Gets user ID by login
	public function Integer GetUserIDByName(String userName, Object prgCtx, Integer domainID = 0)
		Integer userID = 0
		
		if (IsDefined(userName) && Length(userName) > 0)	
			SqlConnection sqlCnct = SQL.AllocFromConnect(prgCtx.fDBConnect.fConnection)
	
			Dynamic result = Sql.Exec(sqlCnct, SQL.NoCache, \
			   "select * from KUAF where Type=0 and SpaceID=:A1 and lower(Name)=:A2 and Deleted=0", Str.ValueToString(domainID), Str.Lower(userName))
		
			if !IsError(result)
				if (Length(result) > 0)
					userID = result[1].ID	
				end
			end
		end
		
		return userID	
	end

end
