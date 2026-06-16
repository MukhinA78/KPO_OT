package KPORECIPIENTSEXTENSION

public object UserCallback inherits LLIAPI::UserCallbacks
	override	Boolean	fEnabled = TRUE
	
	override function Assoc CBUserNew( \
			Object		uapiCtx, \
			Assoc		newInfo )
		
			Assoc		rtnVal
			String		errMsg
			Dynamic		apiError
			
			Boolean		ok = TRUE
			Object 		prgCtx = uapiCtx.fPrgCtx
						
			if ( newInfo.UserType == 0 )
				
				rtnVal.OK = True 
									
				Dynamic groupinfo = UAPI.GetByID( prgCtx.USession().fSession, newInfo.GroupID )
						
				if IsDefined( groupinfo )
								
					Assoc item 
					Assoc attrs = newInfo.ExAttrs
					String firstName, lastName, title = "", mailaddress = [KPOREPIENTS.DefaultEmail], middleName = "" 
			
					if Assoc.IsKey( attrs, "firstName" ) && IsDefined( attrs.firstName ) && ( Str.Trim( attrs.firstName ) <> "" )
					
						firstName = Str.Trim( attrs.firstName )				
					end
					
					if rtnVal.OK && Assoc.IsKey( attrs, "lastName" ) && IsDefined( attrs.lastName ) && ( Str.Trim( attrs.lastName ) <> "" )
					
						lastName = Str.Trim( attrs.lastName )					
					end 	
						
					if rtnVal.OK	
						
						if Assoc.IsKey( attrs, "mailAddress" ) && IsDefined( attrs.mailAddress ) && ( Str.Trim( attrs.mailAddress ) <> "" )
					
							mailaddress = Str.Trim( attrs.mailAddress )
						end
						
						if Assoc.IsKey( attrs, "middleName" ) && IsDefined( attrs.middleName ) && ( Str.Trim( attrs.middleName ) <> "" )
					
							middleName = Str.Trim( attrs.middleName )
						end
						
						if Assoc.IsKey( attrs, "title" ) && IsDefined( attrs.title ) && ( Str.Trim( attrs.title ) <> "" )
					
							title = Str.Trim( attrs.title )
						end
						
						if str.Trim( lastName + " " + firstName ) <> ""
						
							item.Name = lastName + " " + firstName
						else
						
							item.Name = newInfo.UserName							
						end
								
						item.groupName = groupinfo[1].Name						
						item.ID = newInfo.UserID
						item.LastName = lastName
						item.FirstName = firstName
						item.MiddleName = middleName
						item.mailaddress = mailaddress
						item.title = title
						item.login = newInfo.UserName						
												
						Integer	DistributionPref = $Kernel.Systempreferences.GetPrefInteger( "KPORecipientsExtension", "DistributionPref", -1 ) 
									
						if !IsDefined( DistributionPref ) || ( DistributionPref == -1 )					
						
							rtnVal.OK = False
							rtnVal.ErrMsg = "Error getting DistributionPref for section KPORecipientsExtension in system preferences"
							rtnVal.ApiError = apiError		
						else 
							
							Integer	FolderPref = $Kernel.Systempreferences.GetPrefInteger( "KPORecipientsExtension", "FolderPref", -1 ) 
									
							if !IsDefined( FolderPref ) || ( FolderPref == -1 )					
							
								rtnVal = $KPORECIPIENTSEXTENSION.Utils.CreateContact( prgCtx, Assoc.ToRecord( item ), DistributionPref )										
							else				
								DAPINODE ImportFolder = DAPI.getNodeByID( prgCtx.DSession().fSession, FolderPref )
								rtnVal = $KPORECIPIENTSEXTENSION.Utils.CreateContact( prgCtx, Assoc.ToRecord( item ), DistributionPref, undefined, ImportFolder)
							end
						
						end								
					end
				end	
			end														
		
			if IsUndefined( rtnVal.OK )	
				rtnVal.OK = ok
				rtnVal.ErrMsg = errMsg
				rtnVal.ApiError = apiError
			end
			
			return rtnVal
		end

	
	override function Assoc CBDeleteUser( \
			Object		uapiCtx, \
			Integer		userID, \
			Record		user, \
			Dynamic		context )
		
			Assoc		rtnVal
			String		errMsg
			Dynamic		apiError
			
			Boolean		ok = TRUE
			Assoc 		result
			
			if ( user.Type == 0 )
				
				// find contact by ID
				
				Object 		prgCtx = uapiCtx.fPrgCtx
				CAPICONNECT	LLConnect = prgCtx.fDbConnect.fConnection 
				Object llNode = $LLIAPI.LLNodeSubsystem.GetItem( $TypeContact )
				Object llNodeDMC = $LLIAPI.LLNodeSubsystem.GetItem( $TypeDistributionMatrixContact )
																	
				String sqlStr = " select dataid, firstname from recip_contacts rc where rc.lluserid = :A1 " 	
				
				Dynamic dbResults = CAPI.Exec( LLConnect, sqlStr, userID)
				
				if !IsError( dbResults ) && ( Length( dbResults ) > 0 ) 
				
					
					DAPINODE ContactNode = DAPI.GetNodeByID( prgCtx.DapiSess(), dbResults[1].DataID )
					String userName = ContactNode.pName
					
					Dynamic pos1 = Str.Locate( userName, " (" )
							
					if  pos1 > 0
					
						userName = userName[ 1:( pos1 - 1) ] 
					else
					
						userName = ""
					end
					
					// try to delete contact
										
					Dynamic status = CAPI.Exec( LLConnect, " SELECT trans_id FROM trans_recipients WHERE recipient_id = :A1", ContactNode.pId )
	
					if !isError( status ) && length( status ) > 0
		
						result = llnode.NodeRename( ContactNode, ContactNode.pName + Str.Format(" (Delete_%1)", userID ))
						
						if result.ok
												
							Assoc updateInfo, info
			
							info.firstname = dbResults[1].FirstName + Str.Format(" (Delete_%1)", userID )																	
							updateInfo.request = Assoc.ToRecord( info )
				
							result = llNode.NodeUpdate( ContactNode, updateInfo)	
						
							if !result.ok
								
								ok = False
								errMsg = result.errMsg
							end						
						end	
					else
	
						status = CAPI.Exec( prgCtx.fDbConnect.fConnection, "select * FROM recip_matrix_contacts WHERE contactid = :A1", ContactNode.pID )
						
						if !IsError( status ) && ( Length( status ) > 0 ) 
							DAPINODE DMContactNode = DAPI.GetNodeByID( prgCtx.DapiSess(), status[1].dataid )
							if IsNotError (DMContactNode)
								status  = llNodeDMC.NodeDelete(DMContactNode)
								if status.ok
									status = llNode.NodeDelete( ContactNode )
								end
								if !status.ok
									result = llnode.NodeRename( ContactNode, ContactNode.pName + Str.Format(" (Delete_%1)", userID ))					
									if result.ok							
										Assoc updateInfo, info						
										info.firstname = dbResults[1].FirstName + Str.Format(" (Delete_%1)", userID )																	
										updateInfo.request = Assoc.ToRecord( info )							
										result = llNode.NodeUpdate( ContactNode, updateInfo)									
										if !result.ok											
											ok = False
											errMsg = result.errMsg
										end						
									end	
								end
							end
						end
						
						/*CAPICONNECT	cconn = prgCtx.fDbConnect.fConnection
						Dynamic startTrans = CAPI.StartTransaction( cconn )
			
						if ( IsError (startTrans) )
			
							ok = False
						else
			
							status = CAPI.Exec( cconn, "Delete FROM recip_matrix_contacts WHERE contactid = :A1", ContactNode.pID )
			
							if ( isError( status ) )
															
								CAPI.EndTransaction( cconn, CAPI.rollback )		
								ok = false			
							else
								CAPI.EndTransaction( cconn, CAPI.COMMIT )	
								result = llnode.NodeDelete( ContactNode )
								
								if !result.ok	
												
									CAPI.EndTransaction( cconn, CAPI.rollback )
									result = llnode.NodeRename( ContactNode, ContactNode.pName + Str.Format(" (Delete_%1)", userID ))
						
									if result.ok
															
										Assoc updateInfo, info
						
										info.firstname = dbResults[1].FirstName + Str.Format(" (Delete_%1)", userID )																	
										updateInfo.request = Assoc.ToRecord( info )
							
										result = llNode.NodeUpdate( ContactNode, updateInfo)	
									
										if !result.ok
											
											ok = False
											errMsg = result.errMsg
										end						
									end	
								end
									
							end	
						end	*/																
					end	
					
					if ok && ( userName <> "" )
										
						Dynamic prevContactNode									 
						
						String sqllStr = " select dd.DataID, rr.FirstName from DTree dd inner join recip_contacts rr on rr.dataid = dd.DataID "
						sqllStr += "where dd.SubType = 31327 and (dd.Name = N'" + userName + "' or dd.Name like N'" + userName + " (%)') and not dd.Name like N'" + userName + "%(Delete%)'"	
												 
						Dynamic dbRes = CAPI.Exec( LLConnect, sqllStr )
						llNode = $LLIAPI.LLNodeSubsystem.GetItem( $TypeContact )
						Dynamic pos
										
						if( !isError( dbRes ) && Length( dbRes ) == 1 )
							
							prevContactNode = DAPI.GetNodeByID( prgCtx.DapiSess(), dbRes[1].DataID) 	
														
							if IsError( prevContactNode )
							
								ok = False
								errMsg = Error.ErrorToString( prevContactNode )
							else	
																				
								pos = Str.Locate( prevContactNode.pName, " (" )
								
								if  pos > 0
									
									result = llnode.NodeRename( prevContactNode, prevContactNode.pName[ 1:( pos - 1) ] )
							
									if !result.ok	
													
										ok = False
										errMsg = result.errMsg
									end								
								end
								
								if ok
									pos = Str.Locate( dbRes[1].FirstName, " (" )
									
									if  pos > 0
															
										Assoc info1, updateInfo1							
									
										info1.firstname = dbRes[1].FirstName[ 1:( pos - 1) ]
										updateInfo1.request = Assoc.ToRecord( info1 )
										
										result = llNode.NodeUpdate( prevContactNode, updateInfo1 )	
							
										if !result.ok
									
											ok = False
											errMsg = result.errMsg
										end
									end	
								end	
							end																																									
						end	
					end							
				end											
			end		
					
			if IsUndefined( rtnVal.OK )	
				rtnVal.OK = ok
				rtnVal.ErrMsg = errMsg
				rtnVal.ApiError = apiError
			end
			
			return rtnVal
		end

	
	override function Assoc CBUserUpdate( \
			Object		uapiCtx, \
			Assoc		updateInfo )
		
			Assoc		rtnval
			String		errMsg
			Dynamic		apiError
		
			Boolean		ok = TRUE
		
			Assoc		newExAttrs = updateInfo.NewExAttrs
			Integer		userID = updateInfo.UserID
			Record		user = updateInfo.User
			String		newUserName = updateInfo.NewUserName
		
			if ( user.Type == 0 )
				
				// find contact by ID
				
				Assoc attrs = newExAttrs
				String firstName, lastName, title = "", mailaddress = [KPOREPIENTS.DefaultEmail], middleName = "", cName = "" 
			
				if Assoc.IsKey( attrs, "firstName" ) && IsDefined( attrs.firstName ) && ( Str.Trim( attrs.firstName ) <> "" )
					
					firstName = Str.Trim( attrs.firstName )				
				end
					
				if Assoc.IsKey( attrs, "lastName" ) && IsDefined( attrs.lastName ) && ( Str.Trim( attrs.lastName ) <> "" )
					
					lastName = Str.Trim( attrs.lastName )					
				end 	
										
				if Assoc.IsKey( attrs, "mailAddress" ) && IsDefined( attrs.mailAddress ) && ( Str.Trim( attrs.mailAddress ) <> "" )
					
					mailaddress = Str.Trim( attrs.mailAddress )
				end
						
				if Assoc.IsKey( attrs, "middleName" ) && IsDefined( attrs.middleName ) && ( Str.Trim( attrs.middleName ) <> "" )
					
					middleName = Str.Trim( attrs.middleName )
				end
						
				if Assoc.IsKey( attrs, "title" ) && IsDefined( attrs.title ) && ( Str.Trim( attrs.title ) <> "" )
					
					title = Str.Trim( attrs.title )
				end
						
				if str.Trim( lastName + " " + firstName ) <> ""
						
					cName = lastName + " " + firstName
				else
						
					cName = newUserName							
				end
				
				Assoc info							
				info.email = mailaddress
				info.lastname = lastName
				info.lluserid_ID = Str.ValueToString( userID )						
				info.MiddleInitial = middleName
				info.Organization = title
													
				Object 		prgCtx = uapiCtx.fPrgCtx
				CAPICONNECT	LLConnect = prgCtx.fDbConnect.fConnection
																	
				String sqlStr = " select dataid, firstname from recip_contacts rc where rc.lluserid = :A1 " 	
				
				Dynamic dbResults = CAPI.Exec( LLConnect, sqlStr, userID)
				
				if !IsError( dbResults ) && ( Length( dbResults ) > 0 ) 
				
					Object llNode = $LLIAPI.LLNodeSubsystem.GetItem( $TypeContact )
					
					DAPINODE ContactNode = DAPI.GetNodeByID( prgCtx.DapiSess(), dbResults[1].DataID )
															
					if Str.Locate( dbResults[1].FirstName, "(" ) > 0 
				
						info.firstname = ( IsDefined( firstName) && firstName <> "" ) ? Str.Format("%1 (%2)", firstName, newUserName ) : newUserName		
						cName = Str.Format("%1 %2 (%3)", lastName, firstName, newUserName)						
					else
					
						info.firstname = ( IsDefined( firstName) && firstName <> "" ) ? firstName : newUserName
					end	
											
					if IsDefined(cName)
										
						Assoc result = llnode.NodeRename( ContactNode, cName )
						
						if result.ok																
									 											
							updateInfo.request = Assoc.ToRecord( info )
				
							result = llNode.NodeUpdate( ContactNode, updateInfo)	
						
							if !result.ok
								
								ok = False
								errMsg = result.errMsg
							end						
						end	
					end							
				end											
			end									
		
			if IsUndefined( rtnval.OK )	
				rtnval.OK = ok
				rtnval.ErrMsg = errMsg
				rtnval.ApiError = apiError
			end
			
			return rtnval
		end

end
