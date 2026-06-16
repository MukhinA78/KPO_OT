package KPORECIPIENTSEXTENSION

public object Utils inherits KPORECIPIENTSEXTENSION::KPORecipientsExtensionRoot

	public function String AddMessageToLog( String MessageType, String  Message)
			
		String fname = Str.format("%1kpocrecipients_ext%2.log", $Kernel.SystemPreferences.GetPrefGeneral( "Logpath", "" ), System.ThreadIndex())
							
		File f = File.open( fname, File.AppendMode );
		
		File.Write(f, Str.format("%1: %2: %3 ", Date.DateToString( Date.now(), "%Y-%m-%d %H:%M:%S" ), MessageType, Message));
		
		return fname
		
	end
	
	public function Assoc createFolder(Object prgCtx, String name, DAPINODE parentNode)
	
		Object llNode = $LLIAPI.LLNodeSubsystem.GetItem( $TypeContactsFolder )
		Assoc result
		
		if IsNotError( llNode ) and IsDefined( llNode ) 
			
			result = llNode.NodeAlloc( parentNode, name )
			
			if result.ok
							
				result = llNode.NodeCreate( result.node, parentNode)												
			end
		else
			result.ok = False
			result.errMsg = Str.Format( "Error creating contact folder %1", name )	
		end
		
		return result
		
	end
	
	function Assoc CreateContact( Object prgCtx, Record item, Integer distibutionid = 0, DAPINODE ContractVolumeNode = Undefined, DAPINODE GroupNode = Undefined )
	
		Assoc status
		Boolean ok = True
		String errMsg = ""
		
		DAPINODE group
		
		CAPICONNECT	LLConnect = prgCtx.fDbConnect.fConnection
		String sqlStr 
		Dynamic dbRes
		Object llNode
		DAPINODE DistributionNode, Contact
		
		if ( ContractVolumeNode == Undefined )
		
			sqlStr = " Select DataID from DTree where SubType = 31325 " 	
				
			dbRes = CAPI.Exec( LLConnect, sqlStr)
				
			if IsError( dbRes ) || ( Length(dbRes) == 0 )
				
				ok = False		
				errMsg = "error: " + "There is error during searching contract volume: "  + Error.ErrorToString( dbRes )
			else
					
				ContractVolumeNode = DAPI.getNodeByID( prgCtx.DSession().fSession, dbRes[1].DataID )
			end
		end		
		
		if ok 
			if ( distibutionid > 0 )
			
				DistributionNode = DAPI.getNodeByID( prgCtx.DSession().fSession, distibutionid )
				
				if IsError( DistributionNode )
					
					ok = False
					errMsg = Str.Format("There is error during searching DistributionNode by ID %1", distibutionid)
				end
			else
				// get from preferences
			
				Integer	 DistributionPref = $Kernel.Systempreferences.GetPrefInteger( "KPORecipientsExtension", "DistributionPref", -1 ) 
							
				if !IsDefined( DistributionPref ) || ( DistributionPref == -1 )
					
					ok = False
					errMsg = "There is error during searching DistributionPref in opentext.ini file"
				else	
					
					DistributionNode = DAPI.getNodeByID( prgCtx.DSession().fSession, DistributionPref )
				
					if IsError( DistributionNode )
					
						ok = False
						errMsg = Str.Format("There is error during searching DistributionNode by ID %1", DistributionPref )
					end
				end 
			end
		end	
		
		if ok 
			if ( GroupNode == Undefined )
		
				sqlStr = Str.Format(" Select DataID from DTree where SubType = %1 and Name = N'%2' and ParentID = %3", \
							$TypeContactsFolder, item.groupName, ContractVolumeNode.pID ) 				
					
				dbRes = CAPI.Exec( LLConnect, sqlStr)
					
				if IsError( dbRes ) 
					
					ok = False		
					errMsg = "error: " + "There is error during searching contract group by name: "  + Error.ErrorToString( dbRes )
				
				elseif ( Length(dbRes) == 0 )
						
					status = $KPORECIPIENTSEXTENSION.Utils.createFolder( prgCtx, item.groupName, ContractVolumeNode )
					
					if !status.ok
					
						ok = False
						errMsg = status.erMsg
					else
					
						group = status.node
					end
				else
					
					group = DAPI.getNodeByID( prgCtx.DSession().fSession, dbRes[1].DataID )	
				end
			else
				
				group = GroupNode	
			end	
		end	
			
		if ok				
		
			// create contact
			
			Dynamic prevContactNode
			String contactName = item.Name			
			Assoc info			
			
			info.email = item.mailaddress
			info.lastname = item.LastName
			info.lluserid_ID = Str.ValueToString( item.ID )						
			info.MiddleInitial = item.MiddleName
			info.Organization = item.title
						 
			String sqllStr = " select DataID from DTree where SubType = 31327 and (Name = N'" + contactName + "' or Name like N'" + contactName + " (%)') and not Name like N'" + contactName + "%(Delete%)'"							 
			dbRes = CAPI.Exec( LLConnect, sqllStr)
							
			if( !isError( dbRes ) && Length( dbRes ) > 0)
				
				prevContactNode = dbRes[1].DataID
												
				info.firstname = ( IsDefined( item.FirstName ) && item.FirstName <> "" ) ? Str.Format("%1 (%2)", item.FirstName, item.login) : item.login								
				contactName = Str.Format("%1 %2 (%3)", item.LastName, item.FirstName, item.login)																					
			else
						
				info.firstname = ( IsDefined( item.FirstName ) && item.FirstName <> "" ) ? item.FirstName : item.Name
			end	
						
			
			llNode = $LLIAPI.LLNodeSubsystem.GetItem( $TypeContact )
			Assoc result, createInfo 					
			
			createInfo.request = info
			
			if IsNotError( llNode ) and IsDefined( llNode ) 
			
				result = llNode.NodeAlloc( group, contactName )
			
				if result.ok
							
					result = llNode.NodeCreate( result.node, group, createInfo)	
					
					if !result.ok
							
						ok = False
						errMsg = result.errMsg
					else
										
						Contact = result.node
						
						if IsDefined( prevContactNode )
						
							// change its name and firstname
							
							Dynamic prContactNode = DAPI.GetNodeByID( prgCtx.DapiSess(), prevContactNode)
							
							if IsError( prContactNode )
							
								ok = False
								errMsg = Error.ErrorToString( prContactNode )
							else
								
								result = $Recipients.Utils.GetContact( prgCtx, prevContactNode )
								
								if !result.ok
								
									ok = False
									errMsg = result.errMsg									
								else	
									Assoc updateInfo, info2
																	
									Dynamic prevUser = UAPI.GetByID( prgCtx.USession().fSession, result.contact.lluserid )
							
									if IsDefined( prevUser )
							 	
										info2.firstname = ( IsDefined( result.contact.FirstName ) && result.contact.FirstName <> "" ) ? Str.Format("%1 (%2)", result.contact.FirstName, prevUser[1].Name ) : prevUser[1].Name								
					
										contactName = Str.Format("%1 %2 (%3)", result.contact.LastName, result.contact.FirstName, prevUser[1].Name )
															
										updateInfo.request = Assoc.ToRecord( info2 )
							
										Assoc upresult = llNode.NodeUpdate( prContactNode, updateInfo )	
						
										if !upresult.ok
								
											ok = False
											errMsg = upresult.errMsg
										else
											
											result = llnode.NodeRename( prContactNode, contactName )
						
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
				else
					ok = False
					errMsg = result.errMsg													
				end
			else
				ok = False
				errMsg = Str.Format( "Error creating contact %1", item.Name )	
			end		
		end							
		
		if ok

			// add to distribution
			
			llNode = $LLIAPI.LLNodeSubsystem.GetItem( $TypeDistributionMatrix )
			
			status = llNode.NodeAddContact( DistributionNode, Contact.pID, item.Name )
			
			if !status.ok
			
				ok = status.ok
				errMsg = status.errMsg
			end
		end
		
		status.ok = ok
		status.errMsg = errMsg		
		status.group = group
		
		return status 
	
	end

end
