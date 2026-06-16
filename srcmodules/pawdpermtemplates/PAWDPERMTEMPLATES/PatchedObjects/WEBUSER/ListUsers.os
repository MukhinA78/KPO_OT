package PAWDPERMTEMPLATES::PatchedObjects::WEBUSER

public object ListUsers inherits WEBUSER::UserRequestHandler::ListUsers	//PAWDPERMTEMPLATES::PatchedObjects::Patch

	//override	Boolean	fEnabled = true

	//private object ListUsers = WEBUSER::UserRequestHandler::ListUsers
	
	override script UGActionCB
		function UGActionCB( Record u )
			// last version
			Assoc		result
			Boolean		canEditOthers
			Boolean		canEditSelf
			String		action
			//String		action2
			String		func
			String		nextURL
			String		retVal
			
			Object		uapiCtx			 = .PrgSession().USession()
			Object		dbConnect		 = .PrgSession().fDbConnect
			String		nTab			 = .fDefaultTabName
			
			if ( IsDefined( .fArgs._ug_spaceID ) && .fArgs._ug_spaceID > 0 )
				
				nextURL = web.escape( Str.Format( "%1?func=user.listusers&_ug_spaceID=%2", .URL(), .fArgs._ug_spaceID ) )
				
			else
				
				nextURL = web.escape( Str.Format( "%1?func=user.listusers", .URL() ) )
				
			end
			
			if ( u.Type in { UAPI.USER, UAPI.EXTERNALUSER } )
				
				if ( ( 1000 == u.ID ) && ( uapiCtx.fUserID != 1000 ) )
					
					// View, instead of Edit, should show up if the edited user is default Admin(1000) but 
					// the log in user is not.
					action = [WebUser_HTMLLabel.View]
					func = "user.viewuser"
					
				elseif ( u.Modifiable )
					
					// If the user can be modified
					action = [WebUser_HTMLLabel.Edit]
					func = "user.edituser"
					
				else
					
					//	Check edit tab permissions.
					
					if ( IsUndefined( .fCanEditOthers ) )
						
						result = $LLIAPI.UsersPkg.TabPermsGet( uapiCtx )
						
						if ( result.OK )
							
							.fCanEditOthers = ( Length( result.OthersAssoc ) > 0 )
							.fCanEditSelf = ( Length( result.SelfAssoc ) > 0 )
							
						else
							
							.fCanEditOthers = FALSE
							.fCanEditSelf = FALSE
						
						end
						
					end
					
					canEditOthers = .fCanEditOthers
					canEditSelf = .fCanEditSelf
					
					if ( canEditOthers || ( canEditSelf && ( CAPI.UserID( dbConnect.fLogin, 0 ) == u.ID ) ) )
						
						action = [WebUser_HTMLLabel.Edit]
						func = "user.edituser"
						
					else
						
						action = [WebUser_HTMLLabel.View]
						func = "user.viewuser"
						
					end
					
				end
				
				retVal = Str.Format(
							 '&nbsp;<A HREF="%1?func=%2&userID=%3&ntab=%4&nextURL=%5">%6</A>',
							 .URL(),
							 func,
							 u.ID,
							 nTab,
							 nextURL,
							 action )
				
				if ( .fPrgCtx.fDBConnect.HasByPassPerm() )
					
					retVal += Str.Format(
								 '&nbsp;<A HREF="%1?func=ll&objtype=%2&objaction=browse&userID=%3">%4</A>',
								 .URL(),
								 $TypeVolWorkbin,
								 u.ID,
								 [WebUser_HTMLLabel.Browse] )
					
					retVal += Str.Format(
								 '&nbsp;<A HREF="%1?func=user.groupsfor&userID=%2">%3</A>',
								 .URL(),
								 u.ID,
								 [WebUser_HTMLLabel.Groups] )
					
				end
				
			elseif ( u.Type in { UAPI.GROUP, UAPI.X_DOMAIN_GROUP, UAPI.EXTERNALGROUP } )
				
				retVal = Str.Format(
							 '&nbsp;<A HREF="%1?func=userframe.editgroup&groupID=%2&nextURL=%3">%4</A>',
							 .URL(),
							 u.ID,
							 nextURL,
							 u.Modifiable ? [WebUser_HTMLLabel.Edit] : [WebUser_HTMLLabel.View] )
			
			elseif ( u.Type == UAPI.DOMAIN )
				
				retVal = Str.Format(
							 '&nbsp;<A HREF="%1?func=user.editdomain&domainID=%2&nextURL=%3">%4</A>',
							 .URL(),
							 u.ID,
							 nextURL,
							 [WebUser_HTMLLabel.Edit] )
				
				retVal += Str.Format(
							 '&nbsp;<A HREF="%1?func=ll&objid=%2&objaction=browse">%3</A>',
							 .URL(),
							 -u.ID,
							 [WebUser_HTMLLabel.Browse] )
			
			end
			
			// patched: start
			
			String template = '<span style="float:right; margin-right:10px; %1">Exclusion date: %2</span>'
			//.fGroup.ID
			String selectStmt = "select ToDate from KUAFChildren_KPOExt where ID = :A1 and ChildID = :A2"
			Dynamic res
			Object prgCtx = $sscommon.Utils.GetAdminPrgCtx()
			res = $SSCOMMON.Utils.execSQL(prgCtx, this, selectStmt, false,
									{.fArgs._ug_groupId, 
									u.ID})
			
			if res.ok and Length(res.data) > 0
				String style = ''
				if res.data[1].ToDate < Date.Now()
					style = 'color:red;'
				end
				retVal += Str.Format( template, style, Date.DateToString(res.data[1].ToDate, "%d.%m.%Y"))
				
			end
			
			// patched: end
			return retVal
			
		end
	endscript

	override script ModHTMLPrefix
		function String ModHTMLPrefix( String moduleName = Undefined )
			moduleName = "webuser" //we want use original html path
			return .Module( moduleName ).HTMLPrefix()
		end
	endscript
	
/*
	public function New()
	
		Dynamic _new = OS.NewTemp( this )
		.WrapScript( .ListUsers, 'UGActionCB', .UGActionCB )
		.WrapScript( .ListUsers, 'ModHTMLPrefix', .ModHTMLPrefix )
		
		return _new
	end
	*/

end

