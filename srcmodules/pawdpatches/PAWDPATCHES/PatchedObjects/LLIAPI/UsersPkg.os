package PAWDPATCHES::PatchedObjects::LLIAPI

public Object UsersPkg inherits LLIAPI::UsersPkg


	override function Assoc GetUserByLoginName(
		Object		uapiCtx,
		String		loginName,
		Integer		spaceID					= Undefined,
		Boolean		includeExternalUser		= FALSE )

		Assoc       checkVal
		Assoc       rtnval
		CAPICONNECT cnct
		Dynamic     apiError
		List        params
		Object      prgCtx
		String      cacheKey
		String      errMsg

		RecArray    users = Undefined
		Boolean     ok = TRUE
		Boolean     mcFound = FALSE
		String      stmt = "SELECT ID, OwnerID, Type, SpaceID, Name, UserData, LeaderID, Deleted, GroupID, UserPrivileges, " + 
			"LastName, MiddleName, FirstName, MailAddress, Contact, Title, PWDExpireDate, PWDExpireMode, SettingsNum, Fax, " + 
			"OfficeLocation, TimeZone, PhotoID, Gender, Birthday, PersonalEmail, HomeAddress1, HomeAddress2, HomePhone, HomeFax, " + 
			"CellularPhone, Pager, Homepage, Favorites1, Favorites2, Favorites3, Interests FROM KUAF WHERE Name=:A1 "


		if ( IsUndefined( loginName ) || Length( loginName ) == 0 )

			ok = FALSE
			errMsg = [LLIAPI_ErrMsg.ABlankUserNameIsNotAllowed]

		end

		if ( ok )

			params = { loginName }

			cnct = uapiCtx.fDBConnect.fConnection

			if ( IsDefined( spaceID ) )

				stmt += "AND SpaceID = :A2 "
				params += { spaceID }

			else

				stmt += "AND SpaceID = 0 "

			end

			stmt += " AND Deleted = 0 AND " + $LLIApi.FormatPkg.GetIDsClauseFromList(
												._GetLoginUserTypes( includeExternalUser ),
												"Type" )
			// Before override (just prgCtx = uapiCtx.fPrgCtx)
			// Override Start
			if (isFeature(uapiCtx,'fPrgCtx'))
				
				prgCtx = uapiCtx.fPrgCtx
			else
				
				prgCtx = uapiCtx.fUSession.fPrgCtx
			end
			// Override end

			cacheKey = Str.Format(
						"LLIAPI.UserPkg.GetUserByLoginName.%1.%2.%3",
						params,
						includeExternalUser,
						._GetCachedKeyState( prgCtx ) )

			if ( IsDefined( prgCtx ) )

				users = prgCtx.GetSessionProperty( cacheKey )

			end

			if ( IsUndefined( users ) )

				checkVal = $LLIAPI.MemcachedUtil.GetValue( prgCtx, 'GetUserByLoginName', cacheKey )

				if ( checkVal.ok == TRUE && checkVal.found )

					if ( IsDefined( checkVal.value ) )

						users = checkVal.value
						mcFound = TRUE

					end

				end

			end

			if ( IsUndefined( users ) )

				users = CAPI.Exec( cnct, stmt, params )

				if ( IsError( users ) )

					ok = FALSE
					errMsg = Str.Format( [LLIAPI_ErrMsg.UnableToLocateUserWithName1], loginName )
					apiError = users

				end

			end

			if ( ok && IsDefined( prgCtx ) )

				prgCtx.SetSessionProperty( cacheKey, users )

				if ( !mcFound && ( Length( users ) > 0 ) )

					$LLIAPI.MemcachedUtil.SetValue( prgCtx, 'GetUserByLoginName', cacheKey, users )

				end

			end

		end

		if ( ok && ( 0 == Length( users ) ) )

			ok = FALSE
			errMsg = Str.Format( [LLIAPI_ErrMsg.UnableToLocateUserWithName1], loginName )
			users = Undefined

		end

		rtnval = Assoc{ 'ok': ok, 'errMsg': errMsg, 'apiError': apiError, 'users': users }

		return rtnval

	end

end
