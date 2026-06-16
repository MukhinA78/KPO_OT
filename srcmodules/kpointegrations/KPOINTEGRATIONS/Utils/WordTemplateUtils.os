package KPOINTEGRATIONS::Utils

public Object WordTemplateUtils inherits KPOINTEGRATIONS::KPOINTEGRATIONSRoot
	
	String fErrorPrefixAddCoverSheet = ""
	
	function void test()
		
	end
	//	This function essentially does the following:
	//		If no cover sheet node exists, create it
	//		Allocate a new version for the cover sheet
	//		Start with the word template, extract to a temp file
	//		foreach document form
	//			insert the form fields using MergeForm() and a specified prefix
	//		foreach recipient form
	//			insert the form fields using MergeForm() and a specified prefix
	//		insert the form fields from the header using MergeForm()
	//
	//		stream the document to the caller to use Edit.Edit (presumes IE) where a set of macros
	//		will translate the custom fields written by MergeForm() into the document fields as needed
	
	function void AddCoverSheet( Dynamic	parm )
		
		//------------------------
		//    preparing data
		//------------------------
		
		Dynamic		key, attrData, recipientID, genid, status, csparentid,delivery_method
		Record		transData, transListData, rec, thisForm
		Object		llnode, documentType, propertyWriter
		DAPINODE	docNode, coverNode, gen, original, headerForm, folderNode, transmittalVol
		DAPIVERSION	docVer
		RecArray	formList
		Integer		formId, index, i, j
		Assoc		fetchInfo, createInfo, addVerInfo, recipient,
					formData, schema, attr, projectDetails
		String		tmpFile, fieldPrefix, customField, query, projectName, nextUrl, renamed
		List		attrset
		Date		dueDate
		
		Assoc		response	= parm.response
		Record		request		= parm.request
		Assoc		err			= response.error
		Object 		prgCtx		= parm.prgCtx
		Object		dapiCtx		= prgCtx.DSession()
		Integer 	objId		= request.objId
		DAPINODE 	transmittal	= request.node
		Object		dbConnect	= prgCtx.fDbConnect
		String 		coverName	= "" 
		Boolean		ok			= TRUE
		Date		now			= dbConnect.Now()
		
		$Transmittal.Utils.Log(4,Str.Format( "Action-AddCoversheet: start, nodeid: %1", transmittal.pID ) )
		
		//	Set the error prefix.
		err.prefix = .fErrorPrefixAddCoverSheet
		
		// Get the transmittal metadata	
		if ( ok )
			status = .LLNode().GetMetadata( transmittal )
			if ( ._IsNotError( dbConnect, status, err ) )
				transData = status.metadata
			else
			ok = FALSE
			end 
		end
		
		// Get the transmittal list metadata
		if ( ok )
			status = .LLNode().GetTransmittalList( transmittal )
			if ( ._IsNotError( dbConnect, status, err ) )
				status = $LLIAPI.LLNodeSubsystem.GetItem( status.TransmittalList.pSubType ).GetMetadata( status.TransmittalList )
				if ( ._IsNotError( dbConnect, status, err ) )
					transListData = status.metadata
				else
					ok = FALSE
				end
			else
				ok = FALSE
			end
		end
		
		// Get the cover sheet template ID
		if ( ok )
			if ( IsDefined( transListData.coversheet_id ) && Type( transListData.coversheet_id ) == IntegerType && transListData.coversheet_id > 0 )
				status = DAPI.GetNodeByID( dapiCtx.fSession, transListData.coversheet_id )
				if ( ._IsNotError( dbConnect, status, err ) )
					docNode = status
				else
					ok = FALSE
				end
			else
				ok = false
				response.error.message = [TRANSMITTAL_ERRMSG.NoCoverSheetIDDefined]
			end 
		end	
		
		// Get the existing cover sheet ID.
		if ( ok && IsDefined( transData.coversheet_id ) && transData.coversheet_id > 0 )
			status = DAPI.GetNodeByID( dapiCtx.fSession, transData.coversheet_id )
			if ( ._IsNotError( dbConnect, status, err ) )
				coverNode = status
			else
				ok = FALSE
			end
		end
		
		/////////////////////////////////////////////////////////////
		// Can't send a transmittal without any documents
		/////////////////////////////////////////////////////////////
		if ( ok )
			status = $LLIAPI.NodeUtil.ListNodes( prgCtx, "ParentID=:A1 AND SubType=:A2", { transData.doc_folder_id, $TypeGeneration } )
			if ( ._IsNotError( dbConnect, status, err ) )
				if ( Length( status.Contents ) == 0 )
					ok = FALSE
					response.error.message = [TRANSMITTAL_ERRMSG.TransmittalMustContainDocs]
				end
			else
					ok = FALSE
			end
		end	
		
		/////////////////////////////////////////////////////////////
		// Can't send a transmittal without any recipients
		/////////////////////////////////////////////////////////////
		if ( ok )	
			status = .LLNode().GetRecipients(transmittal)
				if ( ._IsNotError( dbConnect, status, err ) )
					if ( Length( status.recipients ) == 0 )
						ok = FALSE
					response.error.message = [TRANSMITTAL_ERRMSG.TransmittalMustContainRecips]
					end
				else
				ok = FALSE
				end
		end
		
		/////////////////////////////////////////////////////////////
		// Apply the ADN category to the transmittal
		/////////////////////////////////////////////////////////////
		if ( ok && \
			transData.status == $TransmittalStatusDraft && \
			$ADN && \
			IsDefined( transListData.adn_category_id ) && \
			transListData.adn_category_id != 0 )
		
			$Transmittal.Utils.Log(4,Str.Format("Action-AddCoversheet: apply adn cat to transmittal start, nodeid: %1",transmittal.pID))
			
			// Get the header form DAPINODE	
			status = .LLNode().GetHeaderForm( request.node )
			if ( ._IsNotError( dbConnect, status, err ) )
				headerForm = status.form
			else
				ok = FALSE
			end
		
			// Get the header form data assoc
			if ( ok )
				status = $Transmittal.Utils.GetFormData( headerForm )
				if ( ._IsNotError( dbConnect, status, err ) )
					formData = status.FormData
				else
					ok = FALSE
				end
			end	
	
			// Get the transmittal categories.
			if ( ok )
				attrData = $LLIAPI.AttrData.New( prgCtx, transmittal.pID, transmittal.pVersionNum ) // current version
				status = attrData.DBGet()
				if ( !._IsNotError( dbConnect, status, err ) )
					ok = FALSE
				end
			end
			
			// Apply the category to the transmittal node, if it isn't already there.
			if ( ok )
				attrSet = {}
				for key in Assoc.Keys( attrData.fData )
					if ( key[ 1 ] == transListData.adn_category_id )
						attrSet = key
						break
					end
				end
				
				if ( Length( attrSet ) == 0 )
					status = attrData.AttrGroupAdd( transListData.adn_category_id )
					if ( ._IsNotError( dbConnect, status, err ) )
						attrSet = status.attrSet
					else
						ok = FALSE
					end
				end
				schema = attrData.fDefinitions.( attrSet )
			end
			
			// Map data from header form to ADN category
			if ( ok && IsDefined( transListData.adn_mapping ) )
				status = $Transmittal.Utils.FormDataToCategory( prgCtx, formData, attrData, attrSet, schema, schema.ValueTemplate, transListData.adn_mapping )
				if ( !._IsNotError( dbConnect, status, err ) )
					ok = FALSE
				end
			end
			
			// Use the supplied Utility function to rename the transmittal	
			if ( ok )
				attr = UNDEFINED
				// It is possible to put a different auto-name category
				// onto the Transmittal List and not use that one to
				// number the transmittal.
				if ( IsDefined( transListData.adn_category_id ) )
					for key in Assoc.Keys( attrData.fDefinitions )
						if ( key == attrSet )
							continue
						end
						
						for i = 1 to Length( attrData.fDefinitions.( key ).Children )
							if ( $AttrTypeSet == attrData.fDefinitions.( key ).Children[ i ].Type )
								for j = 1 to Length( attrData.fDefinitions.( key ).Children[ i ].Children )
									if ( $AttrTypeADNID == attrData.fDefinitions.( key ).Children[ i ].Children[ j ].Type )
										attrData.fDefinitions.( key ).Children[ i ].Children[ j ].ResetNameTag = FALSE
										attrData.fDefinitions.( key ).Children[ i ].Children[ j ].AutoGenerate = FALSE
										attrData.fDefinitions.( key ).Children[ i ].Children[ j ].NewObjectName = FALSE
									end
								end
							elseif ( $AttrTypeADNID == attrData.fDefinitions.( key ).Children[ i ].Type )
								attrData.fDefinitions.( key ).Children[ i ].ResetNameTag = FALSE
								attrData.fDefinitions.( key ).Children[ i ].AutoGenerate = FALSE
								attrData.fDefinitions.( key ).Children[ i ].NewObjectName = UNDEFINED
							end
						end
					end
				end
				
				if ( IsDefined( transListData.adn_autoname_attr_id ) )
					for i = 1 to Length( schema.Children )
						if ( $AttrTypeSet == schema.Children[ i ].Type )
							for j = 1 to Length( schema.Children[ i ].Children )
								attr = schema.Children[ i ].Children[ j ]
								if ( transListData.adn_autoname_attr_id == attr.ID )
									attr.ResetNameTag = TRUE
									attr.AutoGenerate = TRUE
									attr.NewObjectName = '<ADN />'
								end
							end
						else
							attr = schema.Children[ i ]
							if ( transListData.adn_autoname_attr_id == attr.ID )
								attr.ResetNameTag = TRUE
								attr.AutoGenerate = TRUE
								attr.NewObjectName = '<ADN />'
							end
						end
					end
				end
				
				status = .LLNode().UpdateDocumentID( \
					prgCtx, \
					transmittal.pID, \
					transmittal.pSubType, \
					transmittal.pVersionNum, \
					attrData.fDefinitions, \
					attrData.fData, \
					FALSE, \
					TRUE, \
					TRUE, \
					TRUE )
					
				attrData.DBPut()
	
				if ( ._IsNotError( dbConnect, status, err ) )
					// Update the transmittal object with new data
					DAPI.RefreshNode(transmittal)
				else
					ok = FALSE
				end	
			end
			$Transmittal.Utils.Log(4,Str.Format( "Action-AddCoversheet: apply adn cat to transmittal finish, nodeid: %1",transmittal.pID ) )
		end
			
		if( ok )	// HTML cover sheet code starts here. 
					// If docNode Type is WebReport , then just set response.location to execute the webreport.
					// Set nexturl to the new webnode action that just updates the table with the coversheetid.
			
			if ( docNode.pSubType == 30303 )
				
				if ( IsDefined( coverNode ) )
					csparentid = coverNode.pParentID
				else
					// Get the transmittal volume
					status = .LLNode().NodeAssociatedVolumeGet( transmittal )
					if ( ._IsNotError( dbConnect, status, err ) )
						transmittalVol = status.Volume
						//ignore Object permissions on folder
						prgCtx = $Transmittal.Utils.GetPrgCtx()
						transmittalVol = DAPI.GetNodeByID( prgCtx.fDSession.fSession, transmittalVol.pID )
						//first check if coversheet folder is already added 
						status = $LLIAPI.NodeUtil.ListNodes( prgCtx, "ParentID=:A1 AND Name=:A2", { -transmittal.pId, 'Cover Sheets' } )
						if ( IsNotError( status) && Length( status.Contents ) == 1 )
							csparentid = status.Contents[1].DataId
						else
							status = $LLIAPI.LLNodeSubsystem.GetItem( $TypeFolder ).NodeAlloc( transmittalVol, 'Cover Sheets' )
							if ( ._IsNotError( dbConnect, status, err ) )
								folderNode = status.Node
								status = $LLIAPI.LLNodeSubsystem.GetItem( $TypeFolder ).NodeCreate( folderNode, transmittalVol )
								if ( ._IsNotError( dbConnect, status, err ) )
									csparentid = folderNode.pID
								else
									ok = False
								end
							else
								ok = FALSE
							end
						end
					else
						ok = FALSE
					end
				end
				if !IsDefined(transData.due_date)
					dueDate = now
					if ( IsDefined( transListData.duration ) && transListData.duration > 0 )
						dueDate = Date.DateInteger( now, Date.DateInteger( now ) + transListData.duration )
					end
					query = "UPDATE trans_data SET due_date=:A1 WHERE trans_id=:A2"
					status = CAPI.Exec( dbConnect.fConnection, query, dueDate, objId )
				end
				if( ok )
					Boolean callSendTrans = false
					if (Length( request.sendTrans ) > 0)
						callSendTrans = true
					end
					String	extraParams = Str.Format('docfolderid=%1&attfolderid=%2&headfolderid=%3&recipfolderid=%4&', \
										 transData.doc_folder_id, transData.attach_folder_id, transData.header_folder_id,transData.recip_folder_id)
					if(callSendTrans)
						nextUrl = Str.Format( request.script_Name + '?func=ll&sendTrans=true&objAction=wrtrans&objid=%1&csparentid=%2',transmittal.pID, csparentid)
					else
						nextUrl = Str.Format( request.script_Name + '?func=ll&objAction=wrtrans&objid=%1&csparentid=%2',transmittal.pID, csparentid)
					end
					//!!!!!!!!!!!!!!!!
					response.Location = Str.Format( '%1?func=ll&objid=%2&objaction=runreport&csparentid=%3&transid=%4&transname=%5&%6nexturl=%7',\
													request.SCRIPT_NAME,docNode.pID,csparentid,transmittal.pID,Web.Escape(transmittal.pNAME),extraParams,Web.Escape(nextUrl) )
					
				else
					response.error.message = " Error Adding Coversheet "
				end
			else
				
				if ( ok )
					$Transmittal.Utils.Log(4,Str.Format("Action-AddCoversheet: fetch coversheet start, nodeid: %1",transmittal.pID))
					DAPIVersion srcVersion = DAPI.GetVersion( docNode, docNode.pVERSIONNUM)
					String extension = srcVersion.pFileType
					coverName = Str.Format( [TRANSMITTAL_HTMLLABEL.CoverSheetName]+"."+extension, transmittal.pNAME )
					llnode = $LLIAPI.LLNodeSubsystem.GetItem( docNode.pSubType )
					tmpfile = $Transmittal.Utils.GetDocTempFile( prgCtx, coverName )
					fetchInfo.FilePath = tmpfile
					status = llnode.NodeFetchVersion( docNode, UNDEFINED, fetchInfo )
					
					if ( ._IsNotError( dbConnect, status, err ) )
						docVer = status.Version
					else
						ok = FALSE
					end
					$Transmittal.Utils.Log(4,Str.Format("Action-AddCoversheet: fetch coversheet finish, nodeid: %1",transmittal.pID))
				end
				
				if ( ok )
					propertyWriter = $Transmittal.PropertyWriter.New()
					status = propertyWriter.Open( tmpFile )
					if ( !._IsNotError( dbConnect, status, err ) )
						ok = FALSE
					end 
				end
				
				// We have multiple forms we need to inject into the document.  The fields in these
				// will be prefixed with their type (doc_x_ , recip_x_ , header_ ) The '.' is included
				//
				// !!! NOTE:  At present we're not actually looking at the result of MergeForm(), neither
				// was the code this was originally taken from.
				if ( ok )
					$Transmittal.Utils.Log(4,Str.Format("Action-AddCoversheet: prop writer doc lvl start, nodeid: %1",transmittal.pID))
					// Insert the name of the transmittal
					propertyWriter.InsertWordProperty( "Transmittal_Name", transmittal.pName, '', '' )
					propertyWriter.InsertWordProperty( "Transmittal_Comments", transData.Comments, '', '' )
					
					//TL add Name of current User
					Dynamic user = UAPI.GetByID(prgCtx.fUSession.fSession, prgCtx.fUSession.fUserID)
					String userName = (IsDefined(user[1].FirstName) ? user[1].FirstName : 'N/A') + ' ' + (IsDefined(user[1].LastName) ? user[1].LastName : 'N/A')
					propertyWriter.InsertWordProperty( "Transmittal_Sender", userName, '', '' )
					
					//Setting project name into cover sheet
					if IsDefined( $CRT ) && IsFeature( transData, 'project_id' ) && IsDefined( transData.project_id )
						projectDetails = $CRT.RestUtils.GetProjectName( prgCtx, transData.project_id )
						if projectDetails.OK
							projectName = projectDetails.projectName
						end
					end
					propertyWriter.InsertWordProperty( "TRANSMITTAL_PROJECT", projectName, '', '' )
					
					if IsDefined(transData.due_date)
						propertyWriter.InsertWordProperty( "Transmittal_Due_Date", transData.due_date, '', '' )
					else
						dueDate = now
						if ( IsDefined( transListData.duration ) && transListData.duration > 0 )
							dueDate = Date.DateInteger( now, Date.DateInteger( now ) + transListData.duration )
						end
						query = "UPDATE trans_data SET due_date=:A1 WHERE trans_id=:A2"
						status = CAPI.Exec( dbConnect.fConnection, query, dueDate, objId )
						propertyWriter.InsertWordProperty( "Transmittal_Due_Date", dueDate, '', '' )
					end
					
					// --------  process document forms
					status = $LLIAPI.NodeUtil.ListNodes( prgCtx, "ParentID=:A1 AND SubType=:A2", { transData.doc_folder_id, $TypeForm } )
					
					if ( ._IsNotError( dbConnect, status, err ) )
						formList = status.Contents
						
						RecArray.AddField( formList, { "OriginalDisplayVersion", "OriginalName" } )
						Assoc transDocuments	
						$Transmittal.Utils.Log(4,Str.Format("Action-AddCoversheet: prop writer doc lvl start, nodeid: %1",docNode.pID))
						for rec in formList
							genID = Str.StringToValue( rec.ExAtt1 )  // ExAtt1 is the ID of the generation
							status = DAPI.GetNodeByID( dapiCtx.fSession, DAPI.BY_DATAID, genID )
							if ( IsError( status ) )
								continue
							end
							gen = status
							
							status = DAPI.GetNodeByID( dapiCtx.fSession, DAPI.BY_DATAID, gen.pOriginalID )
							if ( IsError( status ) )
								continue
							end
							original = status
							
							documentType = $Transmittal.DocumentTypeSubsystem.GetItemBySubType( original.pSubType )
							status = documentType.GetDisplayVersion( original, gen )
							if ( status.OK )
								rec.OriginalDisplayVersion = status.DisplayVersion
								rec.OriginalName = original.pName
							end
							if ( IsDefined( $CADMAN ) )
								transDocuments.( rec.OriginalName ) = ""
							end	
						end
						
						formList = RecArray.Sort( formList, "OriginalName" )
						
						propertyWriter.InsertWordProperty( "Document_Count", length(formList), '', '')
						
						// Process the document forms.  There's one form for each document
						index = 1
						$Transmittal.Utils.Log(4,Str.Format("Action-AddCoversheet: prop writer doc form specific start, nodeid: %1",transmittal.pID))
							String attributename
							String rename_category_name
							String	rename_category_attribute
							String	rename_category_seperator
							Dynamic dbsession  = prgCtx.fDBConnect.fConnection
							RecArray	userInfo	= UNDEFINED
							Object		uSession	= prgCtx.USession()
							
						for rec in formList
							
							fieldPrefix = Str.Format( "Document_%1_form_", index )
							status = propertyWriter.MergeForm( prgCtx, rec.DataID, tmpFile, fieldPrefix )
							if ( !._IsNotError( dbConnect, status, err ) )
								ok = FALSE
								break
							end
							
							customField = Str.Format( "Document_%1_Version", index )
							propertyWriter.InsertWordProperty( customField , rec.OriginalDisplayVersion, '', '')
							
							//customField = Str.Format( "Document_%1_Name", index )
							//propertyWriter.InsertWordProperty( customField , rec.OriginalName, '', '')
							
							////////////////////////////////////////////////////////
							//	inserting rename document name in coversheet
							////////////////////////////////////////////////////////
							
							String rec_name = rec.Name
							List rname =Str.Elements(rec_name,'_')
							genid = STR.StringToValue( rname[1])
							original = DAPI.GetNodeByID( dapiCtx.fSession, DAPI.BY_DATAID,genid)
							String query_listid ="select ParentID from DTree where DataID =:A1"
							dbsession  = prgCtx.fDBConnect.fConnection
							Recarray result_tid = CAPI.Exec(dbsession,query_listid,transData.trans_id)
							INTEGER Trans_list_id = result_tid[1].ParentID
							
							String query_cat_name ="select renamecategory,renameattribute,seperator from trans_list_data where trans_list_id =:A1"
							Recarray result_cat_name = CAPI.Exec(dbsession,query_cat_name,Trans_list_id)
							if ( IsNotError( result_cat_name ) )
								 rename_category_name=result_cat_name[1].renamecategory
								 rename_category_attribute = result_cat_name[1].renameattribute
								 rename_category_seperator = result_cat_name[1].seperator
							end // if
							List renameCategories  = Str.Elements(rename_category_name, '|')
							List renameAttributes  = Str.Elements(rename_category_attribute, '|')
							List seperator  = Str.Elements(rename_category_seperator, '|')
							Integer cat
							renamed=''
							for cat = 1 to Length(renameCategories)
								
								Assoc rcatid = $Transmittal.Utils.GetCategoryID( prgCtx, renameCategories[cat] )
								Integer CATEGORYID =rcatid.categoryID
								
								String cat_query ="select CatName from CatRegionMap where CatID=:A1"
								
								Recarray result_cat = CAPI.Exec(dbsession,cat_query,CATEGORYID)
								
								String category_r_name =result_cat[1].CatName
								 // document categories in result
								Assoc result = $Transmittal.Utils.GetCategoryData( prgCtx, original.pID )
								
								Integer a;	
								String tmpVal
								Assoc valueTemplate
								
								// loop through document categories
								for key in Assoc.keys(result.attrData.fData)
									
									query ="select Name from DTree where DataID =:A1"
									Recarray result1 = CAPI.Exec(dbsession,query,key[1])
									for j=1 to Length ( result1)
										if(result1[1].Name == category_r_name)	
											tmpVal = ''
											// Get Value template from result data of category
											valueTemplate =  result.attrData.fData.{key[1],key[2]}.Values[1]		
											 DAPINODE Catnode = DAPI.GetNodeByID( prgCtx.DSession().fSession, DAPI.BY_DATAID, key[1])
											 Dynamic  attributes =  $Transmittal.Utils.LoadCatAttributes( prgCtx, Catnode )
											 for a=1 to   length(attributes.Attributes.Content.RootSet.Children)
												attributename =  attributes.Attributes.Content.RootSet.Children[ a ].DisplayName
												if(attributename == renameAttributes[cat])	
													INTEGER attribute_id =attributes.Attributes.Content.RootSet.Children[ a ].ID
													// Check for attribute is User field
													if( IsFeature( valueTemplate, attribute_id ) && IsDefined( valueTemplate.( attribute_id ).Values[1] ) )
														
														if ( attributes.Attributes.Content.RootSet.Children[ a ].Type == 14 )
															userInfo = UAPI.GetUserByID(
															uSession.fSession,
																valueTemplate.( attribute_id ).Values[1] )
															tmpVal = userInfo[1].Name
														else
															tmpVal = Str.String( valueTemplate.( attribute_id ).Values[1] )
														end
													end
													
													if IsDefined(tmpVal)
														if IsDefined(seperator) AND Length(seperator) >= cat AND seperator[cat] !=''
															renamed  +=tmpVal+seperator[cat]
														else
															renamed  +=tmpVal
														end
													end
												end
											 end
										end
									end
								end
							end
							if renamed!='' && Length(renamed)>0
								customField = Str.Format( "Document_%1_Name", index )
								propertyWriter.InsertWordProperty( customField , renamed, '', '')
							else
								customField = Str.Format( "Document_%1_Name", index )
								propertyWriter.InsertWordProperty( customField , rec.OriginalName, '', '')
							end
							
							// Getting list of sub documents to update in the cover sheet
							Dynamic Status1, release
							List documents, documents1
							Dynamic	doc
							String docNames = ''
							String seperatr = ''
							String docCount = ''
							String where
							if original.pSubType == 136
								String sqlStr = "Select D.DataID, D.Name,dt.Major,dt.Minor from DTree t, DTree dt,DTree D Where dt.OriginDataID= D.DataID AND dt.DataID=t.ExAtt1 AND t.DataID = :A1"
								Dynamic results = CAPI.Exec(prgCtx.fDbConnect.fConnection, sqlStr, rec.DataId)
								if IsNotError( results ) && Length( results ) > 0
									Status1 = $Transmittal.Utils.ReleaseGet( DAPI.GetNodeByID(prgCtx.DSession().fSession, DAPI.BY_DATAID, results[1].DataID), results[1].Major, results[1].Minor )
									if ( Status1.OK )
										release = Status1.Release
										where = Str.Format( 'SubType=%1', $TypeCompoundDoc )
										documents = DAPI.ListSubNodes( release, where )
										if IsDefined( documents ) && IsNotError(documents)
											documents1 = DAPI.ListSubNodes( documents[1] )
											if IsDefined( documents1 ) && IsNotError(documents1)
												docCount = Str.ValueToString( Length( documents1 ) )
												for doc in documents1
													docNames = docNames + seperatr + doc.pName 
													seperatr = ","+ "    " 
												end
											end
										end
									end
								end
							end
							
							customField = Str.Format( "Document_%1_Number_of_internal_documents", index )
							propertyWriter.InsertWordProperty( customField , docCount, '', '')
							
							customField = Str.Format( "Document_%1_Internal_document_names", index )
							propertyWriter.InsertWordProperty( customField , docNames, '', '')
							
							// Getting the child documents
							
							if ( IsDefined( $CADMAN ) )
								
								if ( IsDefined( transListData.relationships ) && transListData.relationships != "" )
									
									RecArray	returtnVal
									String		children	 = ""
									
									returtnVal = $Transmittal.Utils.GetChildDocuments(
													 prgCtx,
													 original.pName,
													 original.pID,
													 original.pVersionNum,
													 transListData.relationships )
									
									if ( Length( returtnVal ) > 0 )
										for i = 1 to Length( returtnVal )
											if ( Assoc.IsKey( transDocuments, returtnVal[ i ].Name ) )
												if ( Length( children ) == 0 )
													children = returtnVal[ i ].Name
												else
													children += "," + "    " + returtnVal[ i ].Name
												end
											end
										end
									end
									customField = Str.Format( "Document_%1_Children", index )
									propertyWriter.InsertWordProperty( customField, children, '', '' )
								end
							end
								
								query = "select renditiontype from trans_list_data WHERE trans_list_id=:A1"
								status = CAPI.Exec( dbConnect.fConnection, query, transListData.trans_list_id )
								if ( IsNotError(status ) AND (Length(status) > 0) AND IsDefined( status[1].renditiontype ) AND status[1].renditiontype!="NULL")
									customField = Str.Format( "Rendition_%1_Type", index )
									propertyWriter.InsertWordProperty( customField , status[1].renditiontype, '', '')
								end
								index += 1
						end
						$Transmittal.Utils.Log(4,Str.Format("Action-AddCoversheet: prop writer doc form specific finish, nodeid: %1",transmittal.pID))
					else
						ok = FALSE
					end
					$Transmittal.Utils.Log(4,Str.Format("Action-AddCoversheet: prop writer doc lvl finish, nodeid: %1",docNode.pID))
				end
				
				if ( ok )
					// -------- process header form(s)
					$Transmittal.Utils.Log(4,Str.Format("Action-AddCoversheet: prop writer hdr form start, nodeid: %1",transmittal.pID))
					index = 1
					status = $LLIAPI.NodeUtil.ListNodes( prgCtx, "ParentID=:A1 AND SubType=:A2", { transData.header_folder_id, $TypeForm } )
					
					if ( ._IsNotError( dbConnect, status, err ) )
						formList = status.Contents
						formId = formList[1].DataID
						
						fieldPrefix = Str.Format("Header_form_", index)
						
						status = propertyWriter.MergeForm(prgCtx, formId, tmpFile, fieldPrefix)
						
						if ( !._IsNotError( dbConnect, status, err ) )
							
							ok = FALSE
							
						end
						
					else
						ok = FALSE
					end
					$Transmittal.Utils.Log(4,Str.Format("Action-AddCoversheet: prop writer hdr form finish, nodeid: %1",transmittal.pID))
				end
				
				if ( ok )
					// -------- process recipient forms
					index = 1
					
					status = $LLIAPI.NodeUtil.ListNodes( prgCtx, "ParentID=:A1 AND SubType=:A2", { transData.recip_folder_id, $TypeForm } )
					
					if ( ._IsNotError( dbConnect, status, err ) )
						formList = status.Contents
						
						propertyWriter.InsertWordProperty( "Recipient_Count", length(formList), '', '')
						
						RecArray.AddField( formList, \
											{ \
												"role_key", \
												"role_name", \
												"first_name", \
												"last_name", \
												"middle_initial", \
												"email", \
												"organization", \
												"ack_type", \
												"delivery_method",\
												"full_name", \
												"is_primary" \
											} )
						
						$Transmittal.Utils.Log(4,Str.Format("Action-AddCoversheet: prop writer recip form specific start, nodeid: %1",transmittal.pID))
						for thisForm in formList
							recipientID = Str.StringToValue( thisForm.ExAtt1 )
							
							// Now, process recipient specific data
							if ( Type( recipientID ) == IntegerType )
								status = .LLNode().GetRecipient( transmittal, recipientID )
								
								if ( ._IsNotError( dbConnect, status, err ) )
									// We have the recipient structure
									
									recipient = status.recipient
									
									fieldPrefix = Str.Format( "Recipient_%1_", index )
									delivery_method = $Transmittal.DeliveryMethodSubsystem.GetItem( recipient.delivery_method ).fName
									thisForm.role_key		= recipient.role_key
									thisForm.role_name		= recipient.role_name
									thisForm.first_name		= recipient.first_name
									thisForm.last_name		= recipient.last_name
									thisForm.middle_initial	= recipient.middle_initial
									thisForm.email			= recipient.email
									thisForm.organization	= recipient.organization
									thisForm.ack_type		= IsDefined(recipient.ack_type) ? recipient.ack_type : 0
									thisForm.delivery_method = delivery_method
									thisForm.full_name		= $Recipients.Utils.FormatFullname( recipient.first_name, recipient.middle_initial, recipient.last_name )
									thisForm.is_primary		= IsDefined( recipient.is_primary ) ? recipient.is_primary : 0 
								else
									ok = FALSE
									break
								end
							end
						end
						
						if ( ok )
							formList = RecArray.Sort( formList, { -RecArray.IsColumn( formList, "is_primary" ), "full_name" } )
							index = 1
							for thisForm in formList
								formId = thisForm.DataID
								fieldPrefix = Str.Format( "Recipient_%1_form_", index )
								status = propertyWriter.MergeForm( prgCtx, formId, tmpFile, fieldPrefix)
								
								if ( !._IsNotError( dbConnect, status, err ) )
									ok = FALSE
									break
								end
								
								fieldPrefix = Str.Format( "Recipient_%1_", index )
								propertyWriter.InsertWordProperty( fieldPrefix + "role_key", thisForm.role_key, '', '' )
								propertyWriter.InsertWordProperty( fieldPrefix + "role_name", thisForm.role_name, '', '' )
								propertyWriter.InsertWordProperty( fieldPrefix + "first_name", thisForm.first_name, '', '' )
								propertyWriter.InsertWordProperty( fieldPrefix + "last_name", thisForm.last_name, '', '' )
								propertyWriter.InsertWordProperty( fieldPrefix + "middle_initial", thisForm.middle_initial, '', '' )
								propertyWriter.InsertWordProperty( fieldPrefix + "email", thisForm.email, '', '' )
								propertyWriter.InsertWordProperty( fieldPrefix + "organization", thisForm.organization, '', '' )
								propertyWriter.InsertWordProperty( fieldPrefix + "ack_type", thisForm.ack_type, '', '' )
								propertyWriter.InsertWordProperty( fieldPrefix + "full_name", thisForm.full_name, '', '' )
								propertyWriter.InsertWordProperty( fieldPrefix + "primary", thisForm.is_primary == 1, '', '' )
								propertyWriter.InsertWordProperty( fieldPrefix + "delivery_method", thisForm.delivery_method, '', '' )
								index += 1
							end
						end
						$Transmittal.Utils.Log(4,Str.Format("Action-AddCoversheet: prop writer recip form specific finish, nodeid: %1",transmittal.pID))
					end
				end
				
				if ( ok )
					// We must close the file so that it isn't locked when trying to add a version to the cover sheet
					propertyWriter.Close()
					$Transmittal.Utils.Log(4,Str.Format("Action-AddCoversheet: prop writer close, nodeid: %1",transmittal.pID))
					
					if ( IsDefined( coverNode ) )
						addVerInfo.VersionFile = tmpFile
						addVerInfo.FileType = docVer.pFileType
						addVerInfo.MimeType = docVer.pMimeType
						//
						addVerInfo.Platform = docVer.pFilePlatform
						
						status = llnode.NodeAddVersion( coverNode, addVerInfo )
						if ( !._IsNotError( dbConnect, status, err ) )
							ok = FALSE
						end
					else
						createInfo.VersionFile = tmpFile
						createInfo.FileType = docVer.pFileType
						createInfo.MimeType = docVer.pMimeType
						createInfo.Platform = docVer.pFilePlatform
						
						// Get the transmittal volume
						status = .LLNode().NodeAssociatedVolumeGet( transmittal )
						if ( ._IsNotError( dbConnect, status, err ) )
							transmittalVol = status.Volume
							//ignore Object permissions on folder
							prgCtx = $Transmittal.Utils.GetPrgCtx()
						 	transmittalVol = DAPI.GetNodeByID( prgCtx.fDSession.fSession, transmittalVol.pID )
							createInfo.dapiCtx=prgCtx.fDSession
							status = $LLIAPI.LLNodeSubsystem.GetItem( $TypeFolder ).NodeAlloc( transmittalVol, 'Cover Sheets' )
							if ( ._IsNotError( dbConnect, status, err ) )
								folderNode = status.Node
								status = $LLIAPI.LLNodeSubsystem.GetItem( $TypeFolder ).NodeCreate( folderNode, transmittalVol )
								if ( ._IsNotError( dbConnect, status, err ) )
									status = llnode.NodeAlloc( folderNode, coverName )
									if ( ._IsNotError( dbConnect, status, err ) )	
										coverNode = status.Node
										status = llnode.NodeCreate( coverNode, folderNode, createInfo )
										if ( ._IsNotError( dbConnect, status, err ) )
											
											// Now, we need to update the trans_data table to set the coversheet_id to the
											// node we just created, and the due date to the one that was calculated
											query = "UPDATE trans_data SET coversheet_id=:A1 WHERE trans_id=:A2"
											status = CAPI.Exec( dbConnect.fConnection, query, coverNode.pID, objId )
											
											if ( !._IsNotError( dbConnect, status, err ) )
												ok = FALSE
											end
										else
											ok = FALSE
										end
									else
										ok = False
									end
								else
									ok = False
								end
							else
								ok = FALSE
							end
						else
							ok = FALSE
						end
					end
				end
				
				if ( ok )
					String func = $WEBEDIT.EditUtils.GetEditFunc( request, $WEBNODE.WebNodeUtils.NodeToWebNode( coverNode ) )
					Boolean callSendTrans = false
					if (Length( request.sendTrans ) > 0)
						callSendTrans = true
					end
					
					if (callSendTrans ==false && Length( func ) > 0 )
						response.Location = Str.Format( '%1?%2&nextUrl=%3', \
												request.SCRIPT_NAME, \
												Str.Format( func, coverNode.pID ), \
												Web.Escape( request.NextURL ) )
					else
						if(callSendTrans)
							response.Location = Str.Format('%1?func=ll&objAction=send&objId=%2&nextUrl=%3',request.SCRIPT_NAME,request.objId,Web.Escape( request.nextURL ))
						else
							response.Location = request.NextURL
						end
						
					end
					
					.LLNode().SetStatus( transmittal, $TransmittalStatusPackaged )
				end
				
				// temp file cleanup
				if IsDefined( tmpFile ) && tmpFile <> ''  && File.Exists( tmpFile)
					File.Delete( tmpFile )
				end
				$Transmittal.Utils.Log(4,Str.Format("Action-AddCoversheet: finish, nodeid: %1",docNode.pID))
			end	
		end
	end
	
	function Boolean _IsNotError( \
		Object	dbConnect, \			//	CAPI session.
		Dynamic	data, \					//	Data to validate.
		Assoc	err, \					//	Response error Assoc to fill-out.
		String	errMsg = Undefined )	//	End-user error message.
		
		Assoc	result
		
		Boolean	ok = TRUE				//	Return value.
		
		
		//	Init response error Assoc.
		err.message = Undefined
		err.detail = Undefined
		
		//	Check data for an error.
		result = dbConnect.CheckError( data )
		
		//	Is data an Error?
		if ( !result.ok )
			
			ok = FALSE
			
			.SetError( errMsg, \
					  data, \
					  result.errorList, \
					  err )
			
		//	Is data an error Assoc?
		elseif ( Type( data ) == Assoc.AssocType && \
				 data.ok == FALSE && \
				 ( Assoc.IsKey( data, "errMsg" ) || \
				   Assoc.IsKey( data, "apiError" ) ) )
			
			ok = FALSE
			
			//	Check error.
			result = dbConnect.CheckError( data.apiError )
			
			errMsg = ( IsDefined( errMsg ) ) ? errMsg : data.errMsg
			
			//	Is apiError an Error?
			if ( !result.ok )
				
				.SetError( errMsg, \
						  data.apiError, \
						  result.errorList, \
						  err )
			else
				err.message = errMsg
			end
		end
		
		return ok
	end
	
	function void SetError( \
		String	errMsg, \
		Dynamic	apiError, \
		List	errorList, \
		Assoc	err )
		
		
		//	Set error message.
		err.message = ( Type( errMsg ) == StringType ) ? errMsg : Str.String( apiError )
		
		//	Do we have an error list?
		if ( Length( errorList ) > 0 )
			
			String	detail
			Assoc	element
			Integer	i
			
	
			//	Set error detail.
			detail = [WebNode_ErrMsg.ErrorStack] + Str.LF
			
			for ( i = 1; i <= Length( errorList ); i += 1 )
				
				element = errorList[ i ]
				
				detail += Str.Format( "----> %1)  %2:%3:%4%5", \
									  i, \
									  Str.ValueToString( element.error ), \
									  element.errMsg, \
									  element.detail, \
									  Str.LF )
			end
			
			err.detail = detail
		end
	end
	
	function Object LLNode( \
		Integer	subtype = 0 )
		
		
		return $LLIAPI.LLNodeSubsystem.GetItem( subtype )
	end
end
