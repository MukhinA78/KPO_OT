package PAWDPERMTEMPLATES::PatchedObjects::WEBUSER

public object SaveGroup inherits WEBUSER::UserRequestHandler::SaveGroup	//PAWDPERMTEMPLATES::PatchedObjects::Patch 

	//override	Boolean	fEnabled = true

	//private object SaveGroup = WEBUSER::UserRequestHandler::SaveGroup
	
	override script Execute
		
		function void Execute( Dynamic ctxIn, Dynamic ctxOut, Record r )
				
			Assoc		status
				
			Integer		groupID = r.groupID
		
			String		nextURL = r.NextURL
				
			Object		prgCtx = .PrgSession()
			Object		uapiCtx = prgCtx.USession()
			
			
			if ( IsFeature( r, 'ufunc') && ( Str.CmpI( r.ufunc , 'delete' ) == 0 ) )
					
				.DeleteGroup( uapiCtx, r.groupID )
				
			elseif ( IsFeature( r, 'ufunc') && ( Str.CmpI( r.ufunc , 'goNextURL' ) == 0 ) )
		
				//do nothing, go to nexturl
			else
				if groupID == 0
		
					
					status = $LLIAPI.UsersPkg.GroupNew( uapiCtx, Str.Trim( r.groupName ), UNDEFINED, UNDEFINED, r.SpaceID )
						
					if ( .CheckError( status ) )
						
						nextURL = Str.Format( "%1?func=userframe.editgroup&groupID=%2&redirectobj=%3", .URL(), status.GroupID,r.redirectobj )
						
					end
				
				else
						
					status = $LLIAPI.UsersPkg.GroupUpdate( uapiCtx, r.groupID, Str.Trim( r.groupName ), r.userID_list, r.adduserID_list, r.deleteuserID_list, r.leaderID )
						
					if ( .CheckError( status ) )
						// Patch: start
						Integer uID
						String Exclusion_date_uID
						String insertStmt = "insert into KUAFChildren_KPOExt (ID, ChildID, FromDate, ToDate) values (:A1, :A2, :A3, :A4)"
						String deleteStmt = "delete from KUAFChildren_KPOExt where ID = :A1 and ChildID = :A2"
						Dynamic res
						for uID in r.adduserID_list
							Exclusion_date_uID = "Exclusion_date_" + Str.String(uID)
							if ( IsFeature(r, Exclusion_date_uID) &&
									IsDefined(r.(Exclusion_date_uID)) )
								Date Exclusion_date = Str.StringToValue(r.(Exclusion_date_uID))
								If IsDefined(Exclusion_date)
									//write to DB
									res = $SSCOMMON.Utils.execSQL(prgCtx, this, insertStmt, false,
										{r.groupID, 
											uID, 
											Date.Now(), 
											Exclusion_date})
											
									if !res.ok or Length(res.data) == 0
										.fError = "Cannot insert exclusion date"
									end
								end
							end
						end
								
						for uID in r.DeleteUserID_list
							Exclusion_date_uID = "Exclusion_date_" + Str.String(uID)
							//write to DB
							res = $SSCOMMON.Utils.execSQL(prgCtx, this, deleteStmt, false,
								{r.groupID, 
									uID})
									
							if !res.ok
								.fError = "Cannot delete exclusion date"
							end
						end
						// Patch: end
					end
				end
			end
				
			// Check .fError to see what happened.
				
			if IsUndefined( .fError )
		
				.fLocation = nextURL
			end
		end


	endscript
	
/*
	public function New()
	
		Dynamic _new = OS.NewTemp( this )
		.WrapScript( .SaveGroup, 'Execute', .Execute )
		
		return _new
	end
	*/

end

