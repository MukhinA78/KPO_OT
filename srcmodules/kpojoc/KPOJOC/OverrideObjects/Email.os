package KPOJOC::OverrideObjects

public object Email inherits KPOJOC::OverrideObjects::Patch
	private Object Email = WFMAIN::WFUtils::Email
	
	script GetAttachmentsWithFiles
		// 	***** Patched by KPOJOC ****** add $TypeAlias and process original node, need deliver to email
		//
		//	Public method
		//
		//	will return a RecArray of document attachments in a workflow folder.
		//
		//	Parameters:
		//
		//		prgCtx		The current program context.  This may not be the prgCtx belongs to the userID. It's the Admin's prgCtx.
		//		userID		For which user to get the attachments. The user has to have $SeeContents permission on the 
		//					attachment folder and files to get the attachments.
		//		id			The attachment folder id.
		//							
		//	Return an assoc:
		//
		//		OK				TRUE if ok.
		//		ErrMsg			Application error message if not ok.
		//		ApiError		Error returned by API if not ok.
		//
		//		Attachments		The RecArray contains attachment records.
		//						It is undefined if there isn't any.
		//

		function Assoc GetAttachmentsWithFiles( Object prgCtx, Integer userID, Integer id )

			Assoc		result		
			Assoc		retVal		
			Dynamic		apiError	
			RecArray	attachments	
			RecArray	nodeRec		
			Record		folderRecord
			String		errMsg		

			Object		dapiCtx		 = prgCtx.DSession()
			Boolean		ok			 = TRUE
			DAPINODE	node		 = DAPI.GetNodeByID( dapiCtx.fSession, DAPI.BY_DATAID, id )


			if ( IsError( node ) )

				apiError = node
				errMsg = Str.Format( [WFMAIN_ERRMSG.CouldNotFetchWorkflowAttachmentFolderNode1], id )
				ok = FALSE

			else

				// Construct a RecArray with the folder node.
				folderRecord = $WebNode.WebNodeUtils.NodeToWebNode( node )
				nodeRec = RecArray.Create( RecArray.FieldNames( folderRecord ) )

				nodeRec[ 1 ] = folderRecord

				// Filter and check permission based on userID
				result = FilterAndPermCheck( dapiCtx, nodeRec, userID )

				if ( result.ok )

					// Was this folder node filtered?

					if ( Length( result.recs ) > 0 )

						// No. Are there any children?

						if ( node.pChildCount > 0 )

							// Yes. Get the children
							Assoc		ids	


							ids.$TypeDocument = true
							//**** KPOJOC Patch start
							// add $TypeAlias and process original node
							ids.$TypeAlias = true
							
							RecArray rawAttachments = DAPI.ListContents(
											 dapiCtx.fSession,
											 node.pVOLUMEID,
											 node.pID,
											 'WebNodes',
											 $LLIAPI.FormatPkg.GetIDsClause( ids, 'SubType', true ),
											 $PSeeContents )
								
			 
							attachments = RecArray.Create(RecArray.FieldNames(rawAttachments))
							
							if ( IsError( rawAttachments ) )

								apiError = rawAttachments
								errMsg = Str.Format( [WFMAIN_ERRMSG.CouldNotRetrieveAttachmentsFromWorkflowFolder1], id )
								ok = FALSE

							else

								result = FilterAndPermCheck( dapiCtx, rawAttachments, userID )

								if ( result.ok )
									Record attachment
									for attachment in result.Recs
										if attachment.SubType == $TypeDocument
											//attachments = result.Recs
											RecArray.AddRecord( attachments, RecArray.GetRecord( attachment ) )
										elseif attachment.SubType == $TypeAlias
											
											DAPINODE	origNode	= DAPI.GetNodeByID( dapiCtx.fSession, DAPI.BY_DATAID, attachment.OriginDataID )
											RecArray	resContent =  ListContents( prgCtx, origNode.pPARENTID )
											record		_attach, _attach2
											boolean		ins = false
											for _attach in resContent
												
												ins = true
												for _attach2 in attachments
													if( _attach2.DataID == _attach.DataID )
														ins = false
														break
													end
												end
												if( ins )
													RecArray.AddRecord( attachments, RecArray.GetRecord( _attach ) )
												end
											end
										end
									end
								else

									ok = false
									errMsg = result.errMsg
									apiError = result.apiError

								end

							end
							//**** KPOJOC Patch end
						end

					end

				else

					ok = False
					errMsg = result.errMsg
					apiError = result.apiError

				end

			end

			if ( IsUndefined( retVal.OK ) )

				retVal.OK = ok
				retVal.ErrMsg = errMsg
				retVal.ApiError = apiError
				retVal.Attachments = attachments

			end

			return ( retVal )

		end
		
		function assoc addRefAttach( dynamic session, integer OriginDataID, recArray attachments, integer id )
			
			DAPINODE	origNode		 = DAPI.GetNodeByID( session, DAPI.BY_DATAID, OriginDataID )
			
			Assoc origIds = Assoc{ origNode.pID : true}
			
			RecArray origAttachments = DAPI.ListContents(
				 session,
				 origNode.pVOLUMEID, 
				 origNode.pPARENTID,
				 'WebNodes',
				 $LLIAPI.FormatPkg.GetIDsClause( origIds, 'DataID', true ),
				 $PSeeContents )
			
			if ( IsError( origAttachments ) )

				return assoc{"ok":false, "apiError" : origAttachments, "errMsg" : Str.Format( [WFMAIN_ERRMSG.CouldNotRetrieveAttachmentsFromWorkflowFolder1], id )}

			else
				Record origAttachment
				for origAttachment in origAttachments
					RecArray.AddRecord(attachments, RecArray.GetRecord(origAttachment))
				end
			end
			return assoc{"ok" : true, "attachments" : attachments}
		end
		
		function Assoc GetXReferenses(Object prgCtx, Integer dataID, String XRefType = undefined )
			Assoc retVal = Assoc.CreateAssoc()
			retVal.ok = false
			retVal.errMsg = UNDEFINED
			Dynamic			dbResults
			String			fieldsStr="", sqlStatement
			Object			dbConnect = prgCtx.fDbConnect
			CAPICONNECT 	LLConnect = dbConnect.fConnection
			
			fieldsStr += "  dt.OwnerID , dt.DataID , dt.ParentID , dt.UserID , dt.GroupID , dt.UPermissions , " 
			fieldsStr += "  dt.GPermissions , dt.WPermissions , dt.SPermissions , dt.PermID , dt.Name , dt.DataType , "
			fieldsStr += "  dt.SubType , dt.DComment , dt.DCategory , dt.CreateDate , dt.CreatedBy , dt.ModifyDate , "
			fieldsStr += "  dt.ModifiedBy , dt.ExAtt1 , dt.Reserved , dt.ReservedBy , dt.ReservedDate , dt.Ordering , " 
			fieldsStr += "  dt.ChildCount , dt.VersionNum , dt.AssignedTo , dt.Status , dt.Priority , dt.GIF , "
			fieldsStr += "  dt.Catalog , [Name] FileName , null FileType , null DataSize , null ResSize , null MimeType , " 
			fieldsStr += "  dt.DataID as [OriginDataID] , dt.Major , null OrderRef , null ExternalCreateDate , " 
			fieldsStr += "  null ExternalModifyDate , null ExternalCreatorID , null ExternalSourceID , null Permissions "
			sqlStatement = 	str.format( "select %1 from RM_DocXRef r ", fieldsStr ) 
			sqlStatement += " inner join DTreeCore dt on dt.DataID = r.XDataID " //check existing node
			sqlStatement += str.format( " where r.DataID = %1 ", dataID ) 
			if( isDefined( XRefType ) && XRefType != '' )
	 			sqlStatement += str.format( " and UPPER(r.DocXRefTyp) = UPPER(N'%1') ", XRefType )
	 		end
	 		sqlStatement += " and dt.Deleted != 1 "
	 		
			dbResults = CAPI.Exec( LLConnect, sqlStatement)
			
			if IsError( dbResults )
				retVal.ok = FALSE
				retVal.errMsg = Str.String(dbResults)
				return retVal
			end	
			
			retVal.value = dbResults
			retVal.ok = true
			return retVal
		end
		
		//
		// Call $LLIAPI.NodeUtil.FilterNode and AppendPermissionsToRec to filter out unwanted node
		// and make sure the userID has permission to the nodes.
		//
		
		function Assoc FilterAndPermCheck( Object dapiCtx, RecArray nodeRec, Integer userID )
			
			Assoc		result		
			Assoc		retVal		
			Dynamic		apiError	
			RecArray	recs		
			String		errMsg		
			
			Boolean		ok			 = TRUE
			Object		nodeUtil	 = $LLIAPI.NodeUtil
			
			result = nodeUtil.FilterNodes( dapiCtx, nodeRec, userID )
			
			if ( result.ok )
				
				// Are all the node filtered out?
				
				if ( Length( nodeRec ) > 0 )
					
					// No. Check the user permission.
					result = nodeUtil.AppendPermissionsToRec( dapiCtx, nodeRec, $PSeeContents, userID )
					if ( result.ok )
					
						recs = result.Recs
					else
						
						ok = false
						errMsg = result.errMsg
						apiError = result.apiError
					end
				else
					
					recs = nodeRec
				end
			else
				
				ok = false
				errMsg = result.errMsg
				apiError = result.apiError
			end
			
			if ( IsUndefined( retVal.OK ) )
				
				retVal.OK = ok
				retVal.ErrMsg = errMsg
				retVal.ApiError = apiError
				retVal.Recs = recs
			end
			
			return retval
		end
		
		function recarray ListContents( Object prgCtx, integer containerID, recarray resAttachments = undefined )
			Object	dapiCtx	= prgCtx.DSession()
			RecArray origAttachments = DAPI.ListContents(
				 dapiCtx.fSession,
				 DAPI.BY_DATAID,
				 containerID,
				 'WebNodes' )
			integer i	
			if( !isDefined( resAttachments ) )	
				resAttachments = RecArray.Create( RecArray.FieldNames( origAttachments ) )
			end
			record attach
			for( i = 1; i<= Length( origAttachments ); i += 1 )
				attach = origAttachments[ i ]
				if( attach.SubType == 144 )
					RecArray.AddRecord( resAttachments, RecArray.GetRecord( attach ) )
				elseif( attach.SubType == 0 )
					echo( 1 )
					resAttachments = ListContents( prgCtx, attach.DataID, resAttachments )
				end
			end
			return resAttachments
		end
	endscript
	
		
	public function New()
	
		Dynamic _new = OS.NewTemp( this )
		.WrapNewScript( .Email, 'GetAttachmentsWithFiles', .GetAttachmentsWithFiles )
		return _new
	end
end
