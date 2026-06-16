package KPORECIPIENTSEXTENSION

public object ImportContacts inherits KPORECIPIENTSEXTENSION::WebAdminRequestHandler

	override	Boolean	fEnabled = TRUE
	override	String	fFuncPrefix = 'kporecip'
	
	/*
		* This is the method subclasses implement to provide their functionality.
		*
		* @param {Dynamic} ctxIn
		* @param {Dynamic} ctxOut
		* @param {Record} request
		*
		* @return {Dynamic} Undefined
		*/
	override function Dynamic Execute( \
				Dynamic		ctxIn, \
				Dynamic		ctxOut, \
				Record		r )
				
			Object		prgCtx	= .PrgSession()
			
			Dynamic distributionid = Str.StringToValue( r.distributionid ) 
			Dynamic folderid = Str.StringToValue( r.folderid )
				
			String strr = ""
			
			if IsUndefined( distributionid ) || Type( distributionid ) <> IntegerType || ( distributionid < 0 )
			
				strr = "error: " + " Define Distribution ID!"
			else			
				CAPICONNECT	LLConnect = prgCtx.fDbConnect.fConnection
									
				String sqlStr = " select groupID.Name groupName, kk.ID, kk.Name, kk.LastName, kk.FirstName, kk.MiddleName, kk.MailAddress, kk.Title from KUAF kk " 	
				sqlStr += " left join KUAF groupID on groupID.ID = kk.GroupID "
				sqlStr += " left join recip_contacts rc on rc.lluserid = kk.ID "
				sqlStr += " where  kk.Type = 0 and rc.dataid is null and kk.ID <> 1002 and kk.ID <> 6069 and not kk.Name like '%(Delete)%' "	
			 
				Dynamic dbResults = CAPI.Exec( LLConnect, sqlStr) 
				
				if IsError( dbResults ) 
				
					strr = "error: " + "There is error during searching users without contacts: "  + Error.ErrorToString( dbResults )
					
				elseif ( Length( dbResults ) == 0 )
				
					strr = "There is no users without contacts"  
				else
					// save distribution id				
					Integer		DistributionPref = $Kernel.Systempreferences.GetPrefInteger( "KPORecipientsExtension", "DistributionPref", -1 ) 
					Integer		FolderPref = $Kernel.Systempreferences.GetPrefInteger( "KPORecipientsExtension", "FolderPref", -1 )
							
					if !IsDefined( DistributionPref ) || ( DistributionPref == -1 ) 
					
						String valueD = Str.ValueToString( distributionid )
						Integer checkval = $Kernel.SystemPreferences.AddPref( 'KPORecipientsExtension', 'DistributionPref', valueD)
						if checkval != FilePrefs.OK
							strr = "error: There is error adding preference 'KPORecipientsExtension (DistributionPref)'"
						end
					end
					
					if IsDefined(folderid) && !IsDefined( FolderPref ) || ( FolderPref == -1 )
					
						String valueF = Str.ValueToString( folderid )
						Integer checkval = $Kernel.SystemPreferences.AddPref( 'KPORecipientsExtension', 'FolderPref', valueF)
						if checkval != FilePrefs.OK 
							strr = "error: There is error adding preference 'KPORecipientsExtension (FolderPref)'"
						end
					end  
			
					DAPINode ContractVolumeNode
					Dynamic GroupNode
					
					sqlStr = " Select DataID from DTree where SubType = 31325 " 	
				
					Dynamic dbRes = CAPI.Exec( LLConnect, sqlStr)
				
					if IsError( dbRes ) || ( Length(dbRes) == 0 )
						
						strr = "error: " + "There is error during searching contract volume: "  + Error.ErrorToString( dbRes )
					else
					
						ContractVolumeNode = DAPI.getNodeByID( prgCtx.DSession().fSession, dbRes[1].DataID )		
						
						Assoc groups, status	
						Dynamic item						 
						Integer loadContacts = 0, unloadContacts = 0
						String logFile = ""
						String pName
						DAPINODE ImportFolder
						
						if IsDefined(folderid)
							ImportFolder = DAPI.getNodeByID( prgCtx.DSession().fSession, Str.StringToInteger(r.folderid) )
						end
						
						for item in dbResults
						
							pName = item.LastName + " " + item.FirstName							
							
							if  IsDefined( pName ) && ( Str.Trim( pName ) <> "" )
							
								item.Name = pName
							end
						
							if IsDefined(folderid)
								GroupNode = ImportFolder							
							elseif IsDefined( groups.( item.groupName ) )
								
								GroupNode = groups.( item.groupName )
							else
								GroupNode = Undefined
							end
									
							status = $KPORECIPIENTSEXTENSION.Utils.CreateContact( prgCtx, item, distributionid, ContractVolumeNode, GroupNode )
							
							if status.ok 
								
								loadContacts += 1
								groups.( item.groupName ) = status.group
							else
							
								unloadContacts += 1
								logFile = $KPORECIPIENTSEXTENSION.Utils.AddMessageToLog( "ERROR", status.errMsg)
							end	 
						end
						
						if ( unloadContacts == 0 )
						
							strr = Str.Format("%1 Contacts are created; %2 Contacts are not created.", loadContacts, unloadContacts)
						else
							
							strr = Str.Format("%1 Contacts are created; %2 Contacts are not created; results in the log file %3", loadContacts, unloadContacts, logFile)
						end	
					end	 			
				end 
			end	
												
			String        headerString = "Pragma: no-cache" + Web.CRLF + \
		                                "Cache-Control: no-cache" + Web.CRLF + \
		                                "Content-Type: text/plain" + \
		                                ( Web.CRLF + Web.CRLF )
		
			Web.Write( ctxOut, headerString + strr + ( Web.CRLF + Web.CRLF ) )
		
			if ( Type( ctxOut ) == Socket.SocketType )
		            
		        	Socket.Close( ctxOut )
		  	       .fSocketClosed = TRUE    
			   end
			    
			return Undefined
				
		end
	
end
