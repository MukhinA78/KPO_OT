package KPOTRANSMITTALEXTENSION::PatchedObjects::TRANSMITTAL

public object Utils inherits TRANSMITTAL::Utils 
	
		override function Assoc ValuesFromRequest(Dynamic request,Dynamic schema,DAPINODE template,Integer i,String prefix)
		
		Dynamic dateValue
		
		Assoc	formData = Assoc.CreateAssoc()
		formData.DataAssoc = schema.ValueTemplate
		formData.LL_TemplateVersion = template.pVersionNum
		Integer j,k
		String key
		for j = 1 to Length( schema.Children )
			if ( $AttrTypeSet == schema.Children[ j ].Type )
				for k = 1 to Length( schema.Children[ j ].Children )
						formData.DataAssoc.Values[ 1 ].( schema.Children[ j ].ID ).Values[ 1 ].( schema.Children[ j ].Children[ k ].ID ) = Assoc.CreateAssoc()
						formData.DataAssoc.Values[ 1 ].( schema.Children[ j ].ID ).Values[ 1 ].( schema.Children[ j ].Children[ k ].ID ).ID = \
						schema.Children[ j ].Children[ k ].ID
						if schema.Children[ j ].Children[ k ].Type == 14 || schema.Children[ j ].Children[ k ].Type == 305 //TL Add condition for Item Reference Attr (305)
							key = prefix+'_1_1_'+Str.String(schema.Children[ j ].ID)+'_'+Str.String(i)+'_'+Str.String(schema.Children[ j ].Children[ k ].ID)+'_'+'1'+'_ID_list'
							if IsFeature(request, key)
								List tempValues = {}
								Dynamic userValue
								for userValue in request.(key)
									tempValues = {@tempValues, Str.StringToInteger(Str.String(userValue))}
								end
								formData.DataAssoc.Values[ 1 ].( schema.Children[ j ].ID ).Values[ 1 ].( schema.Children[ j ].Children[ k ].ID ).Values = tempValues
							else
								key = prefix+'_1_1_'+Str.String(schema.Children[ j ].ID)+'_'+Str.String(i)+'_'+Str.String(schema.Children[ j ].Children[ k ].ID)+'_'+'1'+'_ID'
								if IsFeature(request, key)
									formData.DataAssoc.Values[ 1 ].( schema.Children[ j ].ID ).Values[ 1 ].( schema.Children[ j ].Children[ k ].ID ).Values = {Str.StringToInteger(Str.String(request.(key)))}
								end
							end
						elseif schema.Children[ j ].Children[ k ].Type == 301 || schema.Children[ j ].Children[ k ].Type == 12 || schema.Children[ j ].Children[ k ].Type == 13 || schema.Children[ j ].Type == 10058 //10058 for Calendar Attribute
								key = prefix+'_1_1_'+Str.String(schema.Children[ j ].ID)+'_'+Str.String(i)+'_'+Str.String(schema.Children[ j ].Children[ k ].ID)+'_'+'1'+'_list'
								if IsFeature(request, key)
									List dateValues = {}
									Dynamic dateval
									for dateValue in request.(key)
										dateval = Date.StringToDate(dateValue,$Kernel.Systempreferences.GetPrefLocale('ShortDateFormat'))
										if (Type(dateval) != DateType)
					         				dateval = STR.StringToValue(dateValue)                   
					        			end
										dateValues = {@dateValues, dateval}
									end
									formData.DataAssoc.Values[ 1 ].( schema.Children[ j ].ID ).Values[ 1 ].( schema.Children[ j ].Children[ k ].ID ).Values = dateValues
								else
									key = prefix+'_1_1_'+Str.String(schema.Children[ j ].ID)+'_'+Str.String(i)+'_'+Str.String(schema.Children[ j ].Children[ k ].ID)+'_'+'1'
									if IsFeature(request, key)
										dateValue = Date.StringToDate(request.(key),$Kernel.Systempreferences.GetPrefLocale('ShortDateFormat'))
									    if (Type(dateValue) != DateType)
					         				dateValue = STR.StringToValue(request.( key ))                   
					        			end
										formData.DataAssoc.Values[ 1 ].( schema.Children[ j ].ID ).Values[ 1 ].( schema.Children[ j ].Children[ k ].ID ).Values = {dateValue}					
									end
								end
						elseif schema.Children[ j ].Children[ k ].Type == 300
								key = prefix+'_1_1_'+Str.String(schema.Children[ j ].ID)+'_'+Str.String(i)+'_'+Str.String(schema.Children[ j ].Children[ k ].ID)+'_'+'1'
								if IsFeature(request, key)
									if (request.(key) == "1")
										request.(key) = true
									end
									formData.DataAssoc.Values[ 1 ].( schema.Children[ j ].ID ).Values[ 1 ].( schema.Children[ j ].Children[ k ].ID ).Values = {request.(key)}
								else
									formData.DataAssoc.Values[ 1 ].( schema.Children[ j ].ID ).Values[ 1 ].( schema.Children[ j ].Children[ k ].ID ).Values = {false}
								end
						else
							key = prefix+'_1_1_'+Str.String(schema.Children[ j ].ID)+'_'+Str.String(i)+'_'+Str.String(schema.Children[ j ].Children[ k ].ID)+'_'+'1'+'_list'
							if IsFeature(request, key)
								formData.DataAssoc.Values[ 1 ].( schema.Children[ j ].ID ).Values[ 1 ].( schema.Children[ j ].Children[ k ].ID ).Values = request.(key)
							else
								key = prefix+'_1_1_'+Str.String(schema.Children[ j ].ID)+'_'+Str.String(i)+'_'+Str.String(schema.Children[ j ].Children[ k ].ID)+'_'+'1'
								if IsFeature(request, key)
									formData.DataAssoc.Values[ 1 ].( schema.Children[ j ].ID ).Values[ 1 ].( schema.Children[ j ].Children[ k ].ID ).Values = {request.(key)}
								end
							end
						end
				end
			else
				if schema.Children[ j ].Type == 14 || schema.Children[ j ].Type == 305 //TL Add condition for Item Reference Attr (305)
					key = prefix+'_1_1_'+Str.String(schema.Children[ j ].ID)+'_'+Str.String(i)+'_ID_list'
					if IsFeature(request, key)
						List tempValues = {}
						Dynamic userValue
						for userValue in request.(key)
							tempValues = {@tempValues, Str.StringToInteger(Str.String(userValue))}
						end
						formData.DataAssoc.Values[ 1 ].( schema.Children[ j ].ID ).Values = tempValues
					else
						key = prefix+'_1_1_'+Str.String(schema.Children[ j ].ID)+'_'+Str.String(i)+'_ID'
						if IsFeature(request, key)
							formData.DataAssoc.Values[ 1 ].( schema.Children[ j ].ID ).Values = {Str.StringToInteger(Str.String(request.(key)))}
						end
					end
				elseif schema.Children[ j ].Type == 301 || schema.Children[ j ].Type == 12 || schema.Children[ j ].Type == 13 || schema.Children[ j ].Type == 10058 //10058 for Calendar Attribute
					key = prefix+'_1_1_'+Str.String(schema.Children[ j ].ID)+'_'+Str.String(i)+'_list'
					if IsFeature(request, key)
						List dateValues = {}		
						Dynamic dateVal						
						for dateValue in request.(key)
							dateVal = Date.DateToString(dateValue,$Kernel.Systempreferences.GetPrefLocale('ShortDateFormat'))
							if (Type(dateVal) != DateType)
					         	dateVal = STR.StringToValue(dateValue)                   
					        end
							dateValues = {@dateValues, dateVal}
						end
						formData.DataAssoc.Values[ 1 ].( schema.Children[ j ].ID ).Values = dateValues
					else
						key = prefix+'_1_1_'+Str.String(schema.Children[ j ].ID)+'_'+Str.String(i)
						if IsFeature(request, key)
					        dateValue = Date.StringToDate(request.( key ),$Kernel.Systempreferences.GetPrefLocale('ShortDateFormat'))
					        if (Type(dateValue) != DateType)
					         	dateValue = STR.StringToValue(request.( key ))                   
					        end             
					        formData.DataAssoc.Values[ 1 ].( schema.Children[ j ].ID ).Values = {dateValue}
						end
					end
				elseif (schema.Children[ j ].Type == 300) //Flag Checkbox
					key = prefix+'_1_1_'+Str.String(schema.Children[ j ].ID)+'_'+Str.String(i)
					if IsFeature(request, key)
						if (request.(key) == "1")
							request.(key) = true
						end
						formData.DataAssoc.Values[ 1 ].( schema.Children[ j ].ID ).Values = {request.(key)}
					end
				else
					key = prefix+'_1_1_'+Str.String(schema.Children[ j ].ID)+'_'+Str.String(i)+'_list'
					if IsFeature(request, key)
						formData.DataAssoc.Values[ 1 ].( schema.Children[ j ].ID ).Values = request.(key)
					else
						key = prefix+'_1_1_'+Str.String(schema.Children[ j ].ID)+'_'+Str.String(i)
						if IsFeature(request, key)
							formData.DataAssoc.Values[ 1 ].( schema.Children[ j ].ID ).Values = {request.(key)}
						end
					end
				end
			end
		end
		return formData
	end
	
	override function Assoc ValidateInput( \
		Object	prgCtx, \
		Dynamic	request, \
		Dynamic	response )
		
		Assoc 		rtnval
		String		errMsg
		List		required
		Dynamic		status
		Dynamic		node
		List		badNodes
		Integer		newNodeID
		Record		rec
		Integer		i
		Assoc		counts
		Dynamic		key
		String		documentName
		String		versionNumber
		
		Boolean		requiredError	= FALSE	
		Object		dapiCtx			= prgCtx.DSession()	
		Boolean		ok				= TRUE
		Dynamic 	documents   	= response.DocumentsData.Documents
		
		Boolean performRequiredFieldValidation = false;	
		//Header
		if IsFeature (request, "requestType")
			if (request.requestType != "-1")
				performRequiredFieldValidation = true;
			end
		end
		
		if ( ok && performRequiredFieldValidation)
			required = $FormAPI.FormUtil.CheckRequiredFields( response.HeaderData.HeaderFormTemplate, response.HeaderData.HeaderFormData.DataAssoc )
			if ( !required[ 1 ] )
				ok = FALSE
				errMsg = required[ 2 ]
			end // if
		end // if
	
		if ( IsUndefined( rtnval.OK ) )
			rtnval.OK = ok
			rtnval.ErrMsg = errMsg
		end // if
		
		
		//Documents
	
		// Go through the new nodes, and make sure that they are a valid subtype, and that
		// they have versions.
		//
		for i = 1 to Length( request.newNode_list )
		
		    if(Type(Str.StringToValue(Web.Unescape(request.newNode_list[ i ])))==IntegerType)
				newNodeID = Str.StringToValue(Web.Unescape(request.newNode_list[ i ]))
			else
				newNodeID = Str.StringToValue(Web.Unescape(request.newNode_list[ i ]))[1]
			end
			if ( newNodeID in badNodes )
				continue
			end // if
	
			status = DAPI.GetNodeByID( dapiCtx.fSession, newNodeID )
			if ( IsError( status ) )
				ok = FALSE
				errMsg = Str.Format( [TRANSMITTAL_HTMLLABEL.CouldNotReadNode1], newNodeID )
				badNodes = { @badNodes, newNodeID }
			else
				node = status
				//TL Get ECM Status Attribute
				Object llNode = $LLIAPI.LLNodeSubsystem.GetItem(node.pSubtype) 
				Dynamic nodeCatData = llnode.NodeCategoriesGet( node )
				Dynamic attrData = nodeCatData.AttrData
				Dynamic attrDataChildren, attrDefinition
				Boolean isSuperseded = False
				String supersededBy
				
				for key in Assoc.Keys( attrData.fDefinitions )
					attrDataChildren = attrData.fDefinitions.( key ).Children
					for attrDefinition in attrDataChildren
						if attrDefinition.DisplayName == 'ECM Status'
							if attrData.fData.( key ).Values[ 1 ].( attrDefinition.ID ).Values[1] == 6 //Value ID from Dictionary
								isSuperseded = True
							end
						end
						if attrDefinition.DisplayName == 'Superseded By'
							supersededBy = attrData.fData.( key ).Values[ 1 ].( attrDefinition.ID ).Values[1]
						end
					end
				end	
				//End TL Get ECM Status Attribute
				if node.pSubType in  {144,736,136}
					if ( IsUndefined( response.transListData.SubTypes ) && !$LLIAPI.LLNodeSubsystem.GetItem( node.pSubType ).fGenerationed )
						ok = FALSE
						errMsg += Str.Format( [TRANSMITTAL_ERRMSG.Item1DoesNotHaveAValidObjectType], node.pName )  + '\r\n'
						badNodes = { @badNodes, node.pID }
					elseif ( IsDefined( response.transListData.SubTypes ) && !( node.pSubType in response.transListData.SubTypes ) )
						ok = FALSE
						errMsg += Str.Format( [TRANSMITTAL_ERRMSG.Item1DoesNotHaveAValidObjectType], node.pName )  + '\r\n'
						badNodes = { @badNodes, newNodeID }

					//TL Condition to check document by ECM Status category attribute (6 = 06 - Superseded)
					elseif isSuperseded
						
						ok = FALSE
						errMsg += Str.Format( 'Item %1 is Superseded by %2', node.pName, supersededBy ) + '\r\n'
						badNodes = { @badNodes, newNodeID }
					
					else
						status = $Transmittal.Utils.GetObjectInfo( prgCtx, node.pID )
						if ( status.OK )
							if ( Length( status.versions ) == 0 && Length( status.releases ) == 0 )
								ok = FALSE
								if ( node.pSubType == $TypeCompoundDoc )
									errMsg += Str.Format( [TRANSMITTAL_ERRMSG.Item1DoesNotHaveAnyReleases], node.pName )  + '\r\n'
								else
									errMsg += Str.Format( [TRANSMITTAL_ERRMSG.Item1DoesNotHaveAnyVersions], node.pName )  + '\r\n'
								end
								badNodes = { @badNodes, newNodeID }
							end // if
						else
							ok = FALSE
							rtnval = status
						end // if
					end// if
					if !( newNodeID in badNodes ) AND (IsDefined($LIFECYCLE) AND IsDefined(response.transListData.validatestate) AND (response.transListData.validatestate == 1))
						if !$LifeCycle.Utils.ValidatePFStateToAllowTransmittals(prgCtx,newNodeID)
							ok = FALSE
							errMsg += [TRANSMITTAL_HTMLLABEL.PFStateInvalidForSubmitTransmittal] + "-" + node.pName + '\r\n'
							badNodes = { @badNodes, newNodeID }
						end
					end
				else 
					if IsDefined($LIFECYCLE) AND IsDefined(response.transListData.validatestate) AND (response.transListData.validatestate == 1)
						List newNodes		
						if ( $TypeFolder == node.pSubType )
							status = $LLIAPI.LLNodeSubsystem.GetItem( node.pSubType ).NodeListContents( node, 'DTree',  "SubType IN (144,736,136)", $PSee )
							if ( status.OK )
								newNodes = RecArray.ColumnToList( status.Contents, 'DataID' )
							end
						elseif ( 31066 == node.pSubType || 848 == node.pSubType )
							Integer pid = 	-node.pID		
											
							DAPINODE nodeIdNode = DAPI.GetNodeByID( prgCtx.DapiSess(), DAPI.BY_DATAID, pid)					
							status = $LLIAPI.LLNodeSubsystem.GetItem( node.pSubType ).NodeListContents( nodeIdNode, 'DTree', "SubType IN (144,736,136)", $PSee )						
										
							if ( status.OK )
								newNodes = RecArray.ColumnToList( status.Contents, 'DataID' )
							end
						elseif ( $TypeCollection == node.pSubType )
							String query = 'a.DataID IN ( SELECT Collections.DataID FROM Collections WHERE Collections.CollectionID = :A1 )'
							status = $LLIAPI.NodeUtil.ListNodes( prgCtx, query, { node.pID } )
							if ( status.OK )
								for rec in status.contents
									if ( rec.SubType in {144,736,136} )
										newNodes = { @newNodes, rec.DataID }
									end
								end
							end
						end
						if Length(newNodes)>0
							Dynamic docID
							for docID in newNodes
								if !$LifeCycle.Utils.ValidatePFStateToAllowTransmittals(prgCtx,docID)
									DAPINode invalidNode = DAPI.GetNodeByID( dapiCtx.fSession, docID )
									ok = FALSE
									errMsg += [TRANSMITTAL_HTMLLABEL.PFStateInvalidForSubmitTransmittal] + "-" + invalidNode.pName + '\r\n'
									badNodes = { @badNodes, docID }
								end//if
							end//for
						end//if
					end
				end//elseif
			end//else
		end//for
			
		for i = Length( documents ) downto 1
			if ( documents[ i ].DataID in badNodes )
				RecArray.DropRecord( documents, i )
			end // if
		end // for
	
		//
		// Before moving to a different step, check for required form fields and
		// duplicate documents.
		//
		
		for i = 1 to Length( documents )
			if (performRequiredFieldValidation && IsDefined(documents[ i ].FormData))
				required = $FormAPI.FormUtil.CheckRequiredFields( response.DocumentsData.FormTemplate, documents[ i ].FormData.DataAssoc )
				if ( !required[ 1 ] )
					ok = FALSE
	
					if ( IsDefined( documents[ i ].Error ) )
						documents[ i ].Error += '; ' + required[ 2 ]
					else
						documents[ i ].Error = required[ 2 ]
					end // if
	
					if ( !requiredError )
						errMsg += required[ 2 ] + '\r\n'
					end // if
					
					requiredError = TRUE
				end // if
			end			
			
			key = { documents[ i ].DataID, documents[ i ].VersionNum, documents[ i ].VerType }
			if ( Assoc.IsKey( counts, key ) )
				counts.( key ) = { @counts.( key ), i }
			else
				counts.( key ) = { i }
			end // if
		end //for
		
		for key in Assoc.Keys( counts )
			if ( Length( counts.( key ) ) > 1 )
				rec = documents[ counts.( key )[ 1 ] ]
				status = DAPI.GetNodeByID( dapiCtx.fSession, rec.DataID )
				if ( IsNotError( status ) )
					documentName = status.pName
				else
					documentName = Str.String( rec.DataID )
				end // if
				
				if ( IsDefined( rec.Major ) && IsDefined( rec.Minor ) )
					versionNumber = Str.Format( '%1.%2', rec.Major, rec.Minor )
				else
					versionNumber = Str.String( rec.VersionNum )
				end // if
				
				if ( IsDefined( rec.VerType ) )
					versionNumber += Str.Format( ' [%1]', rec.VerType )
				end // if

				String tmp = Str.Format( [TRANSMITTAL_ERRMSG.Version1OfItem2HasBeenSelectedMoreThanOnce], versionNumber, documentName )

				errMsg += tmp + '\r\n'

				for i = 1 to Length( counts.( key ) )
					if ( IsDefined( documents[ counts.( key )[ i ] ].Error ) )
						documents[ counts.( key )[ i ] ].Error += '; ' + tmp
					else
						documents[ counts.( key )[ i ] ].Error = tmp
					end // if
				end // for
				ok = FALSE
			end // if
		end // if
		if (IsDefined (documents) && Length(documents) > 0)
			response.DocumentsData.Documents = documents
		end
	
		//Recipients
		
		RecArray	recipients = response.RecipientData.Recipients		
		status = DAPI.GetNodeByID( dapiCtx.fSession, response.transListData.recip_template_id )
		if ( IsError( status ) )
			ok = FALSE
			errMsg = [TRANSMITTAL_ERRMSG.CouldNotGetTheRecipientFormTemplate]
		else
			response.RecipientData.FormTemplate = status
		end // if
		
		//			
		// Check to make sure that required values have been entered
		//
		if ok
			for i = 1 to Length( recipients ) 
				if ( performRequiredFieldValidation && IsDefined(recipients[ i ].FormData))
					required = $FormAPI.FormUtil.CheckRequiredFields( response.RecipientData.FormTemplate, recipients[ i ].FormData.DataAssoc )
					if ( !required[ 1 ] )
						ok = FALSE
						if ( !requiredError )
							errMsg += required[ 2 ] + '\r\n'
						end // if
						if ( IsDefined( recipients[ i ].Error ) )
							recipients[ i ].Error += '; ' + required[ 2 ]
						else
							recipients[ i ].Error = required[ 2 ]
						end // if
						
						requiredError = TRUE
					end // if
				end
				key = recipients[ i ].ContactID
				if ( Assoc.IsKey( counts, key ) )
					counts.( key ) = { @counts.( key ), i }
				else
					counts.( key ) = { i }
				end // if
			end //for
	
			for key in Assoc.Keys( counts )
				if ( Length( counts.( key ) ) > 1 )
					rec = recipients[ counts.( key )[ 1 ] ]
					
					String tmp = Str.Format( [TRANSMITTAL_ERRMSG.Recipient1HasBeenSelectedMoreThanOnce], rec.FullName )
	
					errMsg += tmp + '\r\n'
	
					for i = 1 to Length( counts.( key ) )
						if ( IsDefined( recipients[ counts.( key )[ i ] ].Error ) )
							recipients[ counts.( key )[ i ] ].Error += '; ' + tmp
						else
							recipients[ counts.( key )[ i ] ].Error = tmp
						end // if
					end // for
					ok = FALSE
				end // if
			end // if
		end	
		if (IsDefined (recipients) && Length(recipients) > 0)
			response.RecipientData.Recipients = recipients
		end
	    
	    
		if ( IsUndefined( rtnval.OK ) || ok == false)
			rtnval.OK = ok
			rtnval.ErrMsg = errMsg
		end // if
		return rtnval
	end
	
	override function Void EditPre(\
		Object		prgCtx,\
		Dynamic		request,\
		Dynamic		response )

		Assoc                           tmp
		Dynamic                         status
		File                            f
		Assoc                           dataAssoc
		String                          query

		Integer                         i = 1
		String                          timestamp = Date.DateToString( Date.Now(), "%Y%m%d%H%M%S" )
		String                          tempDir = $Kernel.FileUtils.GetTempDirWithName( "transmittal" )
		Boolean                         ok = TRUE
		Object                          dapiCtx = prgCtx.DSession()
		Object                          dbConnect = dapiCtx.fDbConnect
		Integer                         objId = Str.StringToInteger( request.objId )
		DAPINODE                        transnode = DAPI.GetNodeByID( prgCtx.DapiSess(), objId )
		Dynamic                         headerTemplate
		Dynamic                         docTemplate
		Dynamic                         recipTemplate
		Dynamic                         formNode
		Dynamic                         node
		Dynamic                         templateNode


		//Object		webNode		= $WebNode.WebNodes.GetItem( .fSubType )
		Boolean                         newtransmittal = FALSE


		//Get new transmittal tag

		if ( IsFeature( request, 'newtransmittal' ) )

			newtransmittal = TRUE

		end

		//Header
		status = $LLIAPI.LLNodeSubsystem.GetItem( transnode.pSubType ).GetMetadata( transnode )

		if ( !IsError( status ) )

			response.TransData = status.metadata

			if ( IsUndefined( response.Headerdata.HeaderComments ) )

				response.Headerdata.HeaderComments = response.TransData.comments

			end // if

			if ( IsUndefined( response.Headerdata.ISR ) )

				response.Headerdata.ISR = response.TransData.issued_for_reason

			end // if

			if ( IsUndefined( response.Headerdata.due_date ) )

				if IsDefined( response.TransData.due_date )

					response.Headerdata.due_date = Date.DateToString(
													response.TransData.due_date,
													$Kernel.Systempreferences.GetPrefLocale( 'ShortDateFormat' ) )

				end

			end // if

			if ( IsUndefined( response.Headerdata.pid ) )

				response.Headerdata.pid = response.TransData.project_id

			end // if

			if ( IsUndefined( response.Headerdata.email_subject ) )

				response.Headerdata.email_subject = response.TransData.email_subject

			end // if

		else

			ok = FALSE

		end // if

		//check due date display enabled transmittal draft status

		if response.transListData.calc_duedate_create == 1

			if ( IsUndefined( response.Headerdata.due_date ) )

				if ( IsDefined( response.transListData.duration ) && response.transListData.duration > 0 )

					Date                dueDate = Date.now()


					dueDate = Date.DateInteger(
								dueDate,
								Date.DateInteger( dueDate ) + response.transListData.duration )
					response.Headerdata.due_date = Date.DateToString(
													dueDate,
													$Kernel.Systempreferences.GetPrefLocale( 'ShortDateFormat' ) )

				end

			end

		end

		if ( ok )

			status = $LLIAPI.LLNodeSubsystem.GetItem( transnode.pSubType ).GetHeaderForm( transnode )

			if ( IsNotError( status ) )

				formNode = status.Form

			else

				ok = FALSE

			end // if

		end // if

		if ( ok && IsUndefined( response.Headerdata.FormData ) )

			status = $Transmittal.Utils.GetFormData( formNode )

			if ( IsNotError( status ) )

				response.Headerdata.FormData = status.FormData

			else

				ok = FALSE

			end // if

		end

		if ( ok )

			if ( IsDefined( response.transListData.header_view_id ) && response.transListData.header_view_id > 0 )

				response.Headerdata.TempFile = Str.Format( "%1transmittal_%2", tempDir, timestamp )

				while ( File.Exists( response.Headerdata.TempFile ) )

					response.Headerdata.TempFile = Str.Format( "%1transmittal_%2_%3", tempDir, timestamp, i )
					i += 1

				end

				status = File.Open( response.Headerdata.TempFile, File.WriteMode )

				if ( IsNotError( status ) )

					f = status

					tmp = Assoc.FromRecord( request )
					tmp.Node = formNode
					tmp.Func = 'form.editform'
					tmp.ctxOut = f

					//TRANS-1618 Checking Schema Cache ID for loading of view data.  

					if ( IsUnDefined( response.Headerdata.SchemaCacheID ) )

						if ( IsDefined( response.Headerdata.FormData ) )

							dataAssoc = response.Headerdata.FormData.DataAssoc

						else

							dataAssoc = UNDEFINED

						end // if

					else

						if ( IsDefined( response.Headerdata.HeaderFormData ) )

							dataAssoc = response.Headerdata.HeaderFormData.DataAssoc

						else

							dataAssoc = UNDEFINED

						end // if

					end // if

					$Transmittal.Utils.EditFormData(
						prgCtx,
						Assoc.ToRecord( tmp ),
						response,
						dataAssoc,
						FALSE,
						response.transListData.header_view_id )

					File.Close( f )

				end // if

			else

				//
				// Get the form template and schema so that we can generate a form.
				//

				if ( IsUndefined( response.transListData.header_template_id ) || response.transListData.header_template_id == 0 )

					ok = FALSE
					response.Error.message = [TRANSMITTAL_ERRMSG.NoHeaderFormTemplateHasBeenDefined]

				else

					status = DAPI.GetNodeByID( dapiCtx.fSession, response.transListData.header_template_id )

					if ( IsNotError( status ) )

						headerTemplate = status
						status = $FormAPI.FormTemplatePkg.GetTemplateFieldInfo( headerTemplate )

						if ( IsNotError( status ) )

							response.Headerdata.Schema = status.Schema

						else

							ok = FALSE

						end // if

					else

						ok = FALSE

					end // if			

				end // if			

			end

		end

		if ( ok )

			Assoc                       objectValue1


			objectValue1.RootSet = response.Headerdata.Schema

			status = $LLIAPI.CacheUtil.New( prgCtx, objectValue1 )

			if ( status.OK )

				response.Headerdata.SchemaCacheID = status.ObjectID

			else

				ok = FALSE

			end

		end

		if ( IsDefined( response.transListData.searchtemplate_id ) && response.transListData.searchtemplate_id > 0 )

			templateNode = DAPI.GetNodeByID( prgCtx.DSession().fSession, response.transListData.searchtemplate_id )

			if ( IsDefined( templateNode ) && IsNotError( templateNode ) )

				response.searchtemplate_name = templateNode.pName

			end

		end

		//Documents

		Record                          rec
		Assoc                           attrData
		Dynamic                         key
		DAPINODE                        docFolder
		List                            forms
		DAPINODE                        form
		Assoc                           formData
		DAPINODE                        document
		Integer                         j
		Integer                         k
		Assoc                           objectValue
		Assoc                           valueTemplate
		Assoc                           schema
		Object                          documentType
		DAPINODE                        collectionNode
		Dynamic                         queryResults
		Integer                         collectionId
		List                            collectionList
		String                          nodeId
		Integer                         maxRowID = 0

		List                            selectedversion


		if ( IsDefined( request.newNode_list ) && Length( request.newNode_list ) > 0 )

			for nodeId in request.newNode_list

				collectionId = Str.StringToInteger( nodeId )

				if ( collectionId > 0 )

					collectionNode = DAPI.GetNodeByID( dapiCtx.fSession, collectionId )

					if ( $TypeCollection == collectionNode.pSubType )

						collectionList = List.SetAdd( collectionList, collectionId )

					end

				end

			end

		end

		//Get the attributeID mapped for Document Attribute Due Date

		if ( IsDefined( response.transListData.duration ) && response.transListData.duration > 0 )

			if ( response.transListData.calc_duedate_create == 1 || response.TransData.status != 1 )

				if IsDefined( response.transListData.doc_mapping )

					List                each, map


					for each in response.transListData.doc_mapping

						if Type( each[1] ) == Assoc.AssocType

							List        seach, smap


							for seach in each[1]

								smap = seach[1]

								if ( smap[1] == 0 && smap[2] == 8 )

									response.DocumentsData.dueDatefieldName = smap[3]

								end

							end

						elseif Type( each[1] ) == ListType

							map = each[1]

							if ( map[1] == 0 && map[2] == 8 )

								response.DocumentsData.dueDatefieldName = map[3]

							end

						end

					end

				end

			end

		end

		//
		// If this is the first time this page is accessed, then we will need to build
		// up the documents RecArray.
		//
		// 1. Find a list of all the generation nodes within the documents folder.
		// 2. For each one of those documents, get the ID of the related form (from ExAtt1)
		// 3. Load the form node
		// 4. Store the document information, form data, and row index in the documents RecArray for display
		//
		Boolean                         isNewEdit = FALSE


		if !Isfeature( request, "cacheID" )

			if ( ok && ( !IsFeature( response.DocumentsData, 'Documents' ) || Length( response.DocumentsData.Documents ) == 0 ) )

				response.DocumentsData.Documents = RecArray.Create(
					{ 'RowID', 'GenerationID', 'FormID', 'DataID', 'VersionNum', 'Major', 'Minor', 'VerType', 'FormData', 'Error', 'New' } )

				status = DAPI.GetNodeByID( dapiCtx.fSession, response.TransData.doc_folder_id )

				if ( IsNotError( status ) )

					docFolder = status
					status = DAPI.ListSubNodes( docFolder, 'SubType=223' )

					if ( IsNotError( status ) )

						forms = status

						for form in forms

							status = DAPI.GetNodeByID( dapiCtx.fSession, Str.StringToInteger( form.pExAtt1 ) )

							if ( IsNotError( status ) )

								document = status
								status = $Transmittal.Utils.GetFormData( form )

								if ( IsNotError( status ) )

									formData = status.FormData
									maxRowID += 1
									RecArray.AddRecord(
										response.DocumentsData.documents,
										{ maxRowID, document.pID, form.pID, document.pOriginalID, document.pVersionNum, document.pMajor, document.pMinor, document.pExAtt1, formData, UNDEFINED, FALSE } )

								end // if

							end

						end // if

						if Isfeature(
							request,
							"delNode_list" ) && IsDefined( request.delNode_list ) && Length( request.delNode_list ) > 0

							request.delNode_list = List.Sort( request.delNode_list, List.Descending )

							for i = 1 to Length( request.delNode_list )

								RecArray.DropRecord( response.DocumentsData.documents, request.delNode_list[ i ] )

							end

						end

						isNewEdit = TRUE

					else

						ok = FALSE

					end // if

				else

					ok = FALSE

				end // if

			end // if

		end

		//
		// Get the form template and schema so that we can map cat/att values into the documents
		// array.  
		// 
		// Possible issue: what happens if the form template is changed on the transmittal list
		// after the transmittal has been created?
		//					

		if ( ok )

			status = DAPI.GetNodeByID( dapiCtx.fSession, response.transListData.doc_template_id )

			if ( IsNotError( status ) )

				docTemplate = status

			else

				ok = FALSE

			end // if

		end // if

		if ( ok )

			status = $FormAPI.FormTemplatePkg.GetTemplateFieldInfo( docTemplate )

			if ( IsNotError( status ) )

				response.DocumentsData.Schema = status.Schema
				valueTemplate = $Kernel.DataTools.DeepCopy( response.DocumentsData.Schema.ValueTemplate )

			else

				ok = FALSE

			end // if

		end // if

		Record                          rNodeRec


		response.DocumentsData.Renditon = 'true'
		String                          vtype = ""
		String                          vnum = ""


		//
		// Add some additional data to the documents array.
		//

		if ( ok )

			RecArray.AddField(
				response.DocumentsData.Documents,
				{ 'Name', 'NodeRec', 'Versions', 'Releases', 'DisplayVersion', 'rNodeRec', 'vnum' } )
			DAPIVERSION                 rendition
			List                        version
			Integer                     ObjNodeID
			Integer                     rowID
			Dynamic                     releaseData
			Dynamic                     statusInfo
			Dynamic                     releaseInfo


			for i = Length( response.DocumentsData.Documents ) downto 1

				response.DocumentsData.Documents[ i ].rNodeRec = undefined
				rowID = response.DocumentsData.Documents[ i ].rowID

				if ( response.DocumentsData.Documents[ i ].New ) // for new or updated documents

					status = DAPI.GetNodeByID( dapiCtx.fSession, response.DocumentsData.Documents[ i ].DataID )

					if ( IsNotError( status ) && ( $TypeCompoundDoc == status.pSubType ) )

						releaseData = $LLIAPI.ReleasePkg.ReleaseGet( status, status.pMajor, status.pMinor )

						if ( IsNotError( releaseData ) && IsFeature( releaseData, "Release" ) )

							if ( response.DocumentsData.Documents[i].VersionNum !=
									0 )// Case: Specific CDH version is selected in TL

								if ( status.pMajor <
										response.DocumentsData.Documents[ i ].Major ) //Case:when selected release in TL is deleted from CDH

									ObjNodeID = releaseData.Release.pID
									response.DocumentsData.Documents[i].Major = status.pMajor
									response.DocumentsData.Documents[i].Minor = status.pMinor

								elseif ( isUndefined( response.DocumentsData.Documents[ i ].Major ) && 
										isUndefined( response.DocumentsData.Documents[ i ].Minor ) )

									statusInfo = $Transmittal.Utils.GetObjectInfo(
													prgCtx,
													response.DocumentsData.Documents[i].VersionNum )

									if ( !statusInfo.OK )

										ObjNodeID = releaseData.Release.pID
										response.DocumentsData.Documents[i].Major = releaseData.Release.PMAJOR
										response.DocumentsData.Documents[i].Minor = releaseData.Release.PMINOR

									end

									if ( statusInfo.OK )

										if ( $TypeCompoundDoc == statusInfo.NodeRec.SubType && 
												Length( statusInfo.Releases ) > 0 )


											for releaseInfo in statusInfo.Releases

												if ( releaseInfo.NodeRec.DataID == 
														response.DocumentsData.Documents[i].VersionNum )

													ObjNodeID = releaseInfo.NodeRec.DataID
													response.DocumentsData.Documents[i].Major = releaseInfo.NodeRec.Major
													response.DocumentsData.Documents[i].Minor = releaseInfo.NodeRec.Minor

												end

											end

										end

									end

								else

									ObjNodeID = response.DocumentsData.Documents[i].VersionNum
									statusInfo = $Transmittal.Utils.GetObjectInfo(
													prgCtx,
													response.DocumentsData.Documents[i].VersionNum )

									if ( !statusInfo.OK )

										ObjNodeID = releaseData.Release.pID
										response.DocumentsData.Documents[i].Major = releaseData.Release.PMAJOR
										response.DocumentsData.Documents[i].Minor = releaseData.Release.PMINOR

									end

								end

							else // Case: When re-adding CDH (VersionNum == 0) fetch latest release information							

								ObjNodeID = releaseData.Release.pID

							end

						end

					else

						ObjNodeID = response.DocumentsData.Documents[ i ].DataID

					end

				else // edit transmittal case

					//ObjNodeID = response.DocumentsData.Documents[ i ].DataID
					status = DAPI.GetNodeByID( dapiCtx.fSession, response.DocumentsData.Documents[ i ].DataID )

					if ( IsNotError( status ) && ( $TypeCompoundDoc == status.pSubType ) )

						releaseData = $LLIAPI.ReleasePkg.ReleaseGet( status, status.pMajor, status.pMinor )

						if ( IsNotError( releaseData ) && IsFeature( releaseData, "Release" ) )

							ObjNodeID = releaseData.Release.pID

						end

					else

						ObjNodeID = response.DocumentsData.Documents[ i ].DataID //non compound documents case

					end

				end

				status = $Transmittal.Utils.GetObjectInfo( prgCtx, ObjNodeID )

				if ( status.OK )

					if ( $TypeCompoundDoc == status.NodeRec.SubType && Length( status.Releases ) == 0 )

						if ( !Assoc.IsKey( response.data, "pageError" ) )

							response.data.pageError = ''

						end

						response.data.pageError += Str.Format(
													[TRANSMITTAL_ERRMSG.NoReleasesExistForCompoundDocument1],
													status.NodeRec.Name ) + '\r\n'
						RecArray.DropRecord( response.DocumentsData.documents, i )

						continue

					end

					if ( Length( status.Versions ) > 0 )

						if ( IsFeature( request, 'node_Version_List' ) && IsDefined( request.node_Version_List ) && Length( request.node_Version_List ) > 0 )

							//If the transmittal is already in edit, and documents added/modified this code will execute

							if ( IsDefined ( request.node_Version_List[rowID] ) )

								// If the document is already in transmittal view, below code will execute
								String  nodeversionstr = Str.valueToString( request.node_Version_List[rowID] )


								nodeversionstr = Str.replaceall( nodeversionstr, "'", "" )
								selectedversion = Str.Elements( nodeversionstr, ":" )
								Integer len = length( selectedversion )


								vtype = selectedversion[len]
								vnum = selectedversion[len - 1]
								Integer v


								for v = 1 to length( status.versions )


									if ( isDefined( vnum ) && !IsError( vnum ) && vnum != "" )

										if status.Versions[v][1].pName == vnum

											if Type( status.Versions[Str.StringToInteger( vnum )] ) == ListType

												version = status.Versions[v]

											else

												version = { status.Versions[v] }

											end

											response.DocumentsData.Documents[ i ].vnum = vnum;

										end

									end

								end

								Dynamic ver


								if Type( version[1] ) == ListType

									ver = version[1][2]

								else

									ver = version[2]

								end

								for rendition in ver

									if ( isDefined( vtype ) && !IsError( vtype ) && vtype != "" )

										if ( rendition.pType == vtype )

											rNodeRec = $WebNode.WebNodeUtils.NodeToWebNode( status.Node, rendition )
											response.DocumentsData.Documents[ i ].rNodeRec = rNodeRec
											response.DocumentsData.Documents[ i ].VerType = rendition.pType

										end

									end

								end

							else

								//If the document is not in tranmittal view, which means it is a new document. if the
								//Rendition alone option is configured on TL, below code will execute to set rNodeRec(Rendtion)
								version = status.Versions[Length( status.Versions )]

								for rendition in version[ 2 ]

									if ( ( response.transListData.renditiontype == rendition.pType && response.transListData.rendition == 0 ) ||
											 
											( response.transListData.sendall_renditiontype == rendition.pType &&
											response.transListData.sendall_send_parent == FALSE ) )

										rNodeRec = $WebNode.WebNodeUtils.NodeToWebNode( status.Node, rendition )
										response.DocumentsData.Documents[ i ].rNodeRec = rNodeRec
										response.DocumentsData.Documents[ i ].VerType = rendition.pType
										response.DocumentsData.Documents[i].vnum = undefined;

									end

								end

							end

						else

							//If the transmittal is in first Edit or there are no documents in the transmittal, this
							//below code will execute.

							if ( IsDefined( response.DocumentsData.Documents[ i ].VersionNum ) && response.DocumentsData.Documents[ i ].VersionNum != 0 )

								Dynamic ver


								for ver in status.versions

									if ver[1].pNumber == response.DocumentsData.Documents[ i ].VersionNum

										version = ver

									end

								end

								response.DocumentsData.Documents[i].vnum = Str.ValueToString(
																			response.DocumentsData.Documents[ i ].VersionNum )

							else

								version = status.Versions[Length( status.Versions )]

							end

							if ( isNewEdit )

								//This condition to set rNodeRec(Rendition) of the document which is already saved

								if ( Length( version ) > 1 )

									for rendition in version[ 2 ]

										if ( response.DocumentsData.Documents[i].verType == rendition.pType )

											rNodeRec = $WebNode.WebNodeUtils.NodeToWebNode( status.Node, rendition )
											response.DocumentsData.Documents[ i ].rNodeRec = rNodeRec
											response.DocumentsData.Documents[ i ].VerType = rendition.pType

										end

									end

								end

							else

								// Set rnodeRec(Rendition) of the new document

								for rendition in version[ 2 ]

									if ( ( response.transListData.renditiontype == rendition.pType && response.transListData.rendition == 0 ) ||
											 
											( response.transListData.sendall_renditiontype == rendition.pType &&
											response.transListData.sendall_send_parent == FALSE ) )

										rNodeRec = $WebNode.WebNodeUtils.NodeToWebNode( status.Node, rendition )
										response.DocumentsData.Documents[ i ].rNodeRec = rNodeRec
										response.DocumentsData.Documents[ i ].VerType = rendition.pType

									end

								end

							end

						end

					end

					response.DocumentsData.Documents[ i ].NodeRec = status.NodeRec
					DAPINODE            current_node = DAPI.GetNodeByID( prgCtx.fDsession.fSession, ObjNodeID )


					if ( isNotError( current_node ) )

						Object          webNode = $WebNode.WebNodes.GetItem( current_node.pSubType )


						if ( IsDefined( response.DocumentsData.Documents[ i ].vnum ) && response.DocumentsData.Documents[ i ].vnum != "" )

							DAPIVERSION expected_version = DAPI.GetVersion(
															current_node,
															Str.StringTOInteger( response.DocumentsData.Documents[ i ].vnum ) )


							if ( isNotError( expected_version ) )

								Dynamic current_nodeRec = $WebNode.WebNodeUtils.NodeToWebNode(
															current_node,
															expected_version )


								if ( isNotError( current_nodeRec ) )

									current_nodeRec.GIF = webNode.GIF( current_nodeRec )
									response.DocumentsData.Documents[ i ].NodeRec = current_nodeRec

								end

							end

						end

					end

					response.DocumentsData.Documents[ i ].Versions = status.Versions
					response.DocumentsData.Documents[ i ].Releases = status.Releases
					response.DocumentsData.Documents[ i ].Name = status.NodeRec.Name

					node = status.Node

					if ( !response.DocumentsData.Documents[ i ].New ) // for new or updated documents)

						if ( $TypeCompoundDoc == status.NodeRec.SubType && IsNotError( releaseData ) && IsFeature( releaseData, "Release" ) )

							response.DocumentsData.Documents[ i ].VersionNum = releaseData.Release.pID

						end

					else

						if ( response.DocumentsData.Documents[ i ].VersionNum == 0 )

							if ( Length( response.DocumentsData.Documents[ i ].Releases ) > 0 )

								response.DocumentsData.Documents[ i ].VersionNum = response.DocumentsData.Documents[ i ].Releases[ 1 ].NodeRec.DataID

							elseif ( IsUndefined( response.DocumentsData.Documents[ i ].Error ) && 
									IsDefined( collectionList ) && 
									Length( collectionList ) > 0 && 
									Length( status.Versions ) > 0 )

								query = 
									'SELECT Version FROM Collections WHERE CollectionID = :A1 AND DataID = :A2 AND Version IS NOT NULL'

								for collectionId in collectionList

									if ( collectionId > 0 && 
											IsDefined( response.DocumentsData.Documents[ i ].versionNum ) && 
											response.DocumentsData.Documents[ i ].versionNum == 0 )

										queryResults = CAPI.Exec(
														dbConnect.fConnection,
														query,
														collectionId,
														node.pID )

										if ( IsNotError( queryResults ) && Length( queryResults ) > 0 )

											response.DocumentsData.Documents[ i ].versionNum = queryResults[ 1 ].Version

										end

									end

								end

							else

								response.DocumentsData.Documents[ i ].VersionNum = 
									response.DocumentsData.Documents[ i ].NodeRec.VersionNum

							end

						end

					end // if

					documentType = $TRANSMITTAL.DocumentTypeSubsystem.GetItemBySubType( node.pSubType )

					if ( $TypeCompoundDoc == node.pSubType )

						Dynamic         displayStatus = $Transmittal.Utils.GetObjectInfo(
													prgCtx,
													response.DocumentsData.Documents[ i ].DataID )


						status = documentType.GetDisplayVersion(
									displayStatus.Node,
									response.DocumentsData.Documents[ i ] )

						if ( status.OK )

							response.DocumentsData.Documents[ i ].DisplayVersion = status.DisplayVersion

						end

					else

						status = documentType.GetDisplayVersion( node, response.DocumentsData.Documents[ i ] )

						if ( status.OK )

							response.DocumentsData.Documents[ i ].DisplayVersion = status.DisplayVersion

						end

					end


					if ( response.DocumentsData.Documents[ i ].New )

						if ( IsUndefined( response.DocumentsData.Documents[ i ].FormData ) )

							schema = response.DocumentsData.schema

						else

							schema = $KERNEL.DataTools.DeepCopy( response.DocumentsData.schema )
							schema.ValueTemplate = response.DocumentsData.Documents[ i ].FormData.DataAssoc

						end

						status = $TRANSMITTAL.Utils.GetAttrData(
									prgCtx,
									node,
									response.DocumentsData.Documents[ i ].VersionNum )

						if ( status.OK )

							attrData = status.AttrData

							status = $Transmittal.Utils.MapDocumentData(
										prgCtx,
										node,
										response.DocumentsData.Documents[ i ].VersionNum,
										attrData,
										schema,
										response.transListData.doc_mapping,
										"_1_1",
										request )

							if ( IsError( status ) )

								ok = FALSE

								break

							end

						end

						response.DocumentsData.Documents[ i ].FormData = Assoc.CreateAssoc()
						response.DocumentsData.Documents[ i ].FormData.LL_TemplateVersion = docTemplate.pVersionNum
						response.DocumentsData.Documents[ i ].FormData.DataAssoc = $Kernel.DataTools.DeepCopy(
																					schema.ValueTemplate )

					end

				else

					response.DocumentsData.Documents[ i ].Name = Str.Format(
																	'Unknown (%1)',
																	response.DocumentsData.Documents[ i ].DataID )
					response.DocumentsData.Documents[ i ].DisplayVersion = 'Unknown'

				end // if				

			end // for

		end // if

		if ( ok )

			response.DocumentsData.Documents = RecArray.Sort(
												response.DocumentsData.Documents,
												{ 'Name', 'RowID', 'VersionNum', 'VerType' } )

		end

		// Rearranging in the rows.
		Integer Row = 1
		Record  trDoc


		for trDoc in response.DocumentsData.Documents

			trDoc.rowID = Row
			Row += 1

		end

		//
		// Build a fake "schema" with each row in the form being a row in the schema value template.
		// This is necessary to make cascading attributes work with ADN because it makes
		// certain assumptions about how form elements are named.  This schema object is 
		// cached because the cache ID is passed to the ADN routines.
		//

		if ( ok )

			for i = 1 to Length( response.DocumentsData.Documents )

				formData = response.DocumentsData.Documents[ i ].FormData

				for j = 1 to Length( response.DocumentsData.Schema.Children )

					if ( $AttrTypeSet == response.DocumentsData.Schema.Children[ j ].Type )

						for k = 1 to Length( response.DocumentsData.Schema.Children[ j ].Children )

							if ( i > Length( valueTemplate.Values[ 1 ].( response.DocumentsData.Schema.Children[ j ].ID ).Values ) )

								valueTemplate.Values[ 1 ].( response.DocumentsData.Schema.Children[ j ].ID ).Values[ i ] = Assoc.CreateAssoc()

							end

							valueTemplate.Values[ 1 ].( response.DocumentsData.Schema.Children[ j ].ID ).Values[ i ].( response.DocumentsData.Schema.Children[ j ].Children[ k ].ID ) = Assoc.CreateAssoc()
							valueTemplate.Values[ 1 ].( response.DocumentsData.Schema.Children[ j ].ID ).Values[ i ].( response.DocumentsData.Schema.Children[ j ].Children[ k ].ID ).ID = \
								response.DocumentsData.Schema.Children[ j ].Children[ k ].ID
							valueTemplate.Values[ 1 ].( response.DocumentsData.Schema.Children[ j ].ID ).Values[ i ].( response.DocumentsData.Schema.Children[ j ].Children[ k ].ID ).Values = \
								formData.DataAssoc.Values[ 1 ].( response.DocumentsData.Schema.Children[ j ].ID ).Values[ 1 ].( response.DocumentsData.Schema.Children[ j ].Children[ k ].ID ).Values

						end

					else

						valueTemplate.Values[ 1 ].( response.DocumentsData.Schema.Children[ j ].ID ).Values = \
							formData.DataAssoc.Values[ 1 ].( response.DocumentsData.Schema.Children[ j ].ID ).Values

					end

				end

			end

			objectValue.RootSet = response.DocumentsData.Schema

			status = $LLIAPI.CacheUtil.New( prgCtx, objectValue )

			if ( status.OK )

				response.DocumentsData.SchemaCacheID = status.ObjectID

			else

				ok = FALSE

			end

		end

		//Recipients

		DAPINODE	contactNode
		Dynamic		nocoversheet
		List		deliveryMethods
		RecArray	contents
		Integer		formID
		Boolean		found
		String		fullName
		String		defaultRole
		List		roleKeys


		maxRowID = 0

		if ( ok )

			query = "SELECT is_default, role_key, role_name FROM recip_role ORDER BY role_name"
			status = CAPI.Exec( dbConnect.fConnection, query )

			if ( IsNotError( status ) )

				response.RecipientData.roles = status
				roleKeys = RecArray.ColumnToList( response.RecipientData.roles, 'role_key' )

				for i = 1 to Length( response.RecipientData.roles )

					if ( response.RecipientData.roles[ i ].is_default == "Y" )

						defaultRole = response.RecipientData.roles[ i ].role_key

						break

					end

				end

			else

				ok = FALSE

			end // if

		end // if

		if !Isfeature( request, "cacheID" )

			if ( ok )

				if ( !IsFeature( response.RecipientData, 'Recipients' ) || IsUndefined( response.RecipientData.Recipients ) || Length( response.RecipientData.Recipients ) == 0 )

					response.RecipientData.Recipients = RecArray.Create(
															{ 'RowID', 'DataID', 'ContactID', 'FullName', 'Role', 'DeliveryMethod', 'AckType', 'FormID', 'FormData', 'Error', 'New', 'Primary', 'lluserid' } )

					query = "SELECT " + \
						"trans_recipients.recipient_id, " + \
						"trans_recipients.form_id, " + \
						"trans_recipients.role, " + \
						"trans_recipients.delivery_method, " + \
						"trans_recipients.ack_type, " + \
						"trans_recipients.is_primary, " + \
						"recip_contacts.firstname, " + \
						"recip_contacts.middleinitial, " + \
						"recip_contacts.lastname, " + \
						"recip_contacts.lluserid " + \
						"FROM trans_recipients, recip_contacts " + \
						"WHERE trans_id=:A1 " + \
						"AND trans_recipients.recipient_id = recip_contacts.dataid"

					status = CAPI.Exec( dbConnect.fConnection, query, transnode.pID )

					if ( IsNotError( status ) )

						contents = status

						for rec in contents

							formID = rec.form_id
							status = DAPI.GetNodeByID( dapiCtx.fSession, formID )

							if ( IsNotError( status ) )

								form = status
								status = $Transmittal.Utils.GetFormData( form )

								if ( IsNotError( status ) )

									formData = status.FormData

									fullName = $Recipients.Utils.FormatFullName(
												rec.firstName,
												rec.middleInitial,
												rec.lastName )
									maxRowID += 1
									RecArray.AddRecord(
										response.RecipientData.recipients,
										{ maxRowID, rec.recipient_id, rec.recipient_id, fullName, rec.role, rec.delivery_method, rec.ack_type, rec.form_id, formData, UNDEFINED, FALSE, rec.is_primary, rec.lluserid } )

								end // if

							end // if

						end // for

						if Isfeature(
							request,
							"delContact_list" ) && IsDefined( request.delContact_list ) && Length( request.delContact_list ) > 0

							request.delContact_list = List.Sort( request.delContact_list, List.Descending )

							for i = 1 to Length( request.delContact_list )

								RecArray.DropRecord( response.RecipientData.recipients, request.delContact_list[ i ] )

							end

						end

					end // if

				end // if

			end // if

		end

		if ( ok && response.modifyable && Length( response.RecipientData.Recipients ) > 0 )

			found = FALSE

			for i = 1 to Length( response.RecipientData.Recipients )

				if ( response.RecipientData.Recipients[ i ].Primary )

					found = TRUE

					break

				end

			end

			if ( !found )

				response.RecipientData.Recipients[ 1 ].Primary = TRUE

			end

		end

		if ( ok )

			if ( IsUndefined( response.transListData.recip_template_id ) || response.transListData.recip_template_id == 0 )

				ok = FALSE
				response.Error.message = [TRANSMITTAL_ERRMSG.CouldNotGetRecipientForm]

			else

				status = DAPI.GetNodeByID( dapiCtx.fSession, response.transListData.recip_template_id )

				if ( IsNotError( status ) )

					recipTemplate = status

				else

					ok = FALSE

				end // if			

			end // if	


		end // if

		if ( ok )

			status = $FormAPI.FormTemplatePkg.GetTemplateFieldInfo( recipTemplate )

			if ( IsNotError( status ) )

				response.RecipientData.Schema = status.Schema
				valueTemplate = $Kernel.DataTools.DeepCopy( response.RecipientData.Schema.ValueTemplate )

			else

				ok = FALSE

			end // if

		end // if	

		if ( ok )

			response.RecipientData.DeliveryMethods = RecArray.Create( { 'Name', 'ID' } )
			deliveryMethods = $Transmittal.DeliveryMethodSubsystem.GetItems()

			for i = 1 to Length( deliveryMethods )

				if ( deliveryMethods[ i ].IsEnabled( transnode ) )

					RecArray.AddRecord(
						response.RecipientData.DeliveryMethods,
						{ deliveryMethods[ i ].fName, deliveryMethods[ i ].fKey } )

				end // if

			end // for

			response.RecipientData.DeliveryMethods = RecArray.Sort(
														response.RecipientData.DeliveryMethods,
														{ 'Name' } )

			nocoversheet = CAPI.Exec(
							prgCtx.fDbConnect.fConnection,
							"SELECT coversheet_id FROM trans_list_data WHERE trans_list_id=:A1",
							transnode.pParentID )

			if Isdefined( nocoversheet ) && ( nocoversheet[1].coversheet_id == 0 )

				RecArray.DropRecord( response.RecipientData.DeliveryMethods, 3 )

			end

			if ( IsDefined( response.RecipientData.Recipients ) )

				RecArray.AddField( response.RecipientData.Recipients, { 'NodeRec', 'ResponseCount', 'Acknowledged' } )

				for rec in response.RecipientData.Recipients
					
					// OVERRIVE Start
					if !(isDefined(rec.DataID) && rec.DataID > 0)
						
						continue
					end
					// OVERRIVE End
					
					// Get the node, which may be a distribution code or matrix.
					status = DAPI.GetNodeByID( dapiCtx.fSession, rec.DataID )

					if ( IsNotError( status ) )

						node = status

					else

						ok = FALSE

						break

					end

					if ( rec.New )

						if ( $TypeDistributionCodeContact == node.pSubType )

							query = "SELECT recip_code_contacts.role, recip_code_contacts.deliverymethod FROM recip_code_contacts WHERE dataid=:A1"
							status = CAPI.Exec( dbConnect.fConnection, query, rec.DataID )

							if ( IsNotError( status ) )

								rec.Role = status[ 1 ].Role
								rec.DeliveryMethod = status[ 1 ].DeliveryMethod

							else

								ok = FALSE

								break

							end // if

						end

						// Added for Distribution matrix

						if ( $TypeDistributionMatrixContact == node.pSubType )

							query = "SELECT recip_matrix_contacts.deliverymethod FROM recip_matrix_contacts WHERE dataid=:A1"
							status = CAPI.Exec( dbConnect.fConnection, query, rec.DataID )

							if ( IsNotError( status ) )

								rec.DeliveryMethod = status[ 1 ].DeliveryMethod

							else

								ok = FALSE

								break

							end // if

							if ( rec.DeliveryMethod == 0 )

								rec.DeliveryMethod = 1

							end

						end

						status = $LLIAPI.LLNodeSubsystem.GetItem( node.pSubType ).GetContact( node )

						if ( IsNotError( status ) )

							contactNode = status.contact

						else

							ok = FALSE

							break

						end

						if ( $LLIAPI.LLNodeSubsystem.GetItem( contactNode.pSubType ).fAttrUsage )

							status = $LLIAPI.LLNodeSubsystem.GetItem( contactNode.pSubType ).NodeCategoriesGet(
										contactNode )

							if ( IsNotError( status ) )

								for key in Assoc.Keys( status.AttrData.fData )

									attrdata.( key[ 1 ] ) = status.AttrData.fData.( key )

								end // for

							elseif IsDefined( status.AttrData )

								ok = FALSE

								break

							end // if

						end // if

						status = $Transmittal.Utils.MapRecipientData(
									prgCtx,
									node,
									attrData,
									response.RecipientData.schema,
									response.transListData.recip_mapping )

						if ( IsNotError( status ) )

							rec.FormData = Assoc.CreateAssoc()
							rec.FormData.LL_TemplateVersion = recipTemplate.pVersionNum
							rec.FormData.DataAssoc = $Kernel.DataTools.DeepCopy(
														response.RecipientData.schema.ValueTemplate )

						else

							ok = FALSE

							break

						end

						//TRANS-1671 Commented the data id assigment to avoid trace when redirecting from functions menu 
						//rec.DataID = contactNode.pID

					else

						contactNode = node

					end

					rec.NodeRec = $WebNode.WebNodeUtils.NodeToWebNode( contactNode )

					//
					// If the transmittal has been sent, then we get the response and acknowledgement data.
					//

					if ( response.TransData.Status == $TransmittalStatusSent )

						query = "SELECT COUNT(*) FROM trans_recip_response WHERE trans_id=:A1 AND recipient_id=:A2"
						status = CAPI.Exec( dbConnect.fConnection, query, transnode.pID, rec.DataID )

						if ( IsNotError( status ) )

							rec.responseCount = status[ 1 ][ 1 ]

						else

							ok = FALSE

							break

						end // if

						if ( IsDefined( rec.AckType ) )

							query = "SELECT COUNT(*) FROM trans_recip_ack WHERE trans_id=:A1 AND recipient_id=:A2 AND acknowledgement != 0"
							status = CAPI.Exec( dbConnect.fConnection, query, transnode.pID, rec.DataID )

							if ( IsNotError( status ) )

								rec.acknowledged = ( status[ 1 ] [ 1 ] > 0 )

							else

								ok = FALSE

								break

							end // if

						end // if

					else

						rec.responseCount = 0
						rec.acknowledged = FALSE

					end // if

					if ( !( rec.role in roleKeys ) )

						rec.role = defaultRole

					end

				end // for			

			end // if

		end // if

		if ( ok )

			response.RecipientData.recipients = RecArray.Sort(
													response.RecipientData.Recipients,
													{ 'FullName', 'RowID' } )

		end

		//
		// Build a fake "schema" with each row in the form being a row in the schema value template.
		// This is necessary to make cascading attributes work with ADN because it makes
		// certain assumptions about how form elements are named.  This schema object is 
		// cached because the cache ID is passed to the ADN routines.
		//

		if ( ok )

			for i = 1 to Length( response.RecipientData.Recipients )

				formData = response.RecipientData.Recipients[ i ].FormData

				for j = 1 to Length( response.RecipientData.Schema.Children )

					if ( $AttrTypeSet == response.RecipientData.Schema.Children[ j ].Type )

						for k = 1 to Length( response.RecipientData.Schema.Children[ j ].Children )

							if ( i > Length( valueTemplate.Values[ 1 ].( response.RecipientData.Schema.Children[ j ].ID ).Values ) )

								valueTemplate.Values[ 1 ].( response.RecipientData.Schema.Children[ j ].ID ).Values[ i ] = Assoc.CreateAssoc()

							end

							valueTemplate.Values[ 1 ].( response.RecipientData.Schema.Children[ j ].ID ).Values[ i ].( response.RecipientData.Schema.Children[ j ].Children[ k ].ID ) = Assoc.CreateAssoc()
							valueTemplate.Values[ 1 ].( response.RecipientData.Schema.Children[ j ].ID ).Values[ i ].( response.RecipientData.Schema.Children[ j ].Children[ k ].ID ).ID = \
								response.RecipientData.Schema.Children[ j ].Children[ k ].ID
							valueTemplate.Values[ 1 ].( response.RecipientData.Schema.Children[ j ].ID ).Values[ i ].( response.RecipientData.Schema.Children[ j ].Children[ k ].ID ).Values = \
								formData.DataAssoc.Values[ 1 ].( response.RecipientData.Schema.Children[ j ].ID ).Values[ 1 ].( response.RecipientData.Schema.Children[ j ].Children[ k ].ID ).Values

						end

					else

						valueTemplate.Values[ 1 ].( response.RecipientData.Schema.Children[ j ].ID ).Values[ i ] = \
							formData.DataAssoc.Values[ 1 ].( response.RecipientData.Schema.Children[ j ].ID ).Values[ 1 ]

					end

				end

			end

			objectValue.RootSet = response.RecipientData.Schema

			status = $LLIAPI.CacheUtil.New( prgCtx, objectValue )

			if ( status.OK )

				response.RecipientData.SchemaCacheID = status.ObjectID

			else

				ok = FALSE

			end

		end

	end

end
