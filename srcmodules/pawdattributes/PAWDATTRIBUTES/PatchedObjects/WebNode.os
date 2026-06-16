package PAWDATTRIBUTES::PatchedObjects

public object WebNode inherits WEBNODE::WebNode //PAWDATTRIBUTES::PatchedObjects::Patch //
	
	override	Boolean	fEnabled = FALSE
	
	//private object objectAttrData = WEBNODE::WebNode
	
	override script _ConvertToJSON
		/*
		 * Get the JavaScript object notation (JSON) representation of a node.
		 *
		 * @param {Object} prgCtx 
		 * @param {Record} request 
		 * @param {RecArray} contents 
		 * @param {List} typesList 
		 *
		 * @return {Assoc} 
		 * @returnFeature {Boolean} ok 
		 * @returnFeature {String} errMsg 
		 * @returnFeature {Dynamic} apiError 
		 * @returnFeature {Boolean} haveBigImages 
		 * @returnFeature {String} outString 
		 *
		 * @protected 
		 */
		function Assoc _ConvertToJSON( Object prgCtx, Record request, RecArray contents, List typesList = Undefined )
		
			Assoc		checkVal							
			Assoc		column	
			Assoc		majorVersionMetadata							
			Assoc		minorVersionMetadata							
			Assoc		rtnVal								
			Assoc		times	
			Boolean 	needThumbnails							
			Date		modifyDate							
			Dynamic		apiError							
			Dynamic		value								
			Integer		id									
			Integer		rowNum								
			List		columns
			List		minorVersionIDs								
			Object		cb	
			Object		llnode								
			Object		open								
			Object		webnode							
			RecArray	promotedCmds						
			Record		nodeRec								
			Record		promotedCmd							
			String		dateReal							
			String		dateStr	
			String		createDateStr							
			String		errMsg								
			String		imgLargeStr							
			String		imgMapClassSmall					
			String		imgMapClassImgClass					
			String		imgMapClassImgFile					
			String		imgRealLargeStr						
			String		imgStr								
			String		imgThumbnailStr						
			String		linkStr								
			String		modifiedImgsStr						
			String		outStr								
			String		outString							
			String		promotedCmdsStr						
			String		sizeStr								
			String		titleHTML
			String 		tooltip
			Assoc		tmpAssoc
			Assoc		cachedUserDisplayNames
				
			Boolean		canSeeMinorVersions					 = Undefined
			Boolean		ok									 = TRUE
			Boolean		extraColumnsOK						 = TRUE
			Boolean		hasMajorMinorColumnDisplayed		 = FALSE
			Boolean		itemDescription						 = FALSE
			Boolean		haveBigImages						 = FALSE
			Boolean		showMinorDataEnabled				 = LLIAPI::NodeUtil.IsAdvancedVersionEnhanced( prgCtx )
			Date		now									 = prgCtx.fDBConnect.Now()
			Object		dapiCtx 							 = prgCtx.DSession()
			Object		factory								 = $Kernel.Factory
			Object		webNodes							 = $WebNode.WebNodes
			Object		webNodeUtils						 = $WebNode.WebNodeUtils
			Object		webUtils							 = $WebLL.WebUtils
			Frame		modifiedImageCallbackRegistry		 = $WebNode.ModifiedImageCallbackRegistry
			Assoc		styles								 = webUtils.DisplayStylesGet( prgCtx )
			String		nextURL								 = IsFeature( request, 'nextURL' ) ? request.nextURL : Undefined
			Integer		tzOffset							 = 0
		
		
			if ( IsFeature( styles, "ItemDescription" ) )
				
				itemDescription = styles.itemDescription
					
			end
				
			if ( IsFeature( request, "nodeDescriptions" ) && IsDefined( request.nodeDescriptions ) )
				
				itemDescription = request.nodeDescriptions
					
			end
				
			if ( IsFeature( request, "tzOffset" ) )
				
				tzOffset = request.tzOffset
				
			end
		
			if ( !IsFeature( request, "needThumbnails" ) )
		
				//
				// If the feature is not set then the pagemanager is probably not used 
				// We need to get the setting
				//
				checkVal = $LLConfig.ConfigPkg.Get( prgCtx, { 'Settings_Server_Presentation_IconViews_DisplayIconViews' }, FALSE, TRUE )
		
				if ( checkVal.ok == TRUE )
						
					needThumbnails = checkVal.values.Settings_Server_Presentation_IconViews_DisplayIconViews
					
				else
					 	
					echo( checkVal.errors )
					 	
				end
		
			else
		
				if ( Type( request.needThumbnails ) ==  StringType )
					
					needThumbnails = Str.StringToValue( request.needThumbnails )
				else
					
					needThumbnails = request.needThumbnails
				end
		
			end
		
			times.prgCtx = prgCtx
			rowNum = 0
			outString = '['
		
			// Call out to the subclass to add in any data manipulation needed.  For instance, convert. 
			checkVal = ._SubclassAdjustContents(
						prgCtx,
						request,
						contents,
						typesList )
		
			if ( checkVal.ok == TRUE )
		
				contents = checkVal.contents
		
			else
		
				ok = FALSE
				errMsg = checkVal.errMsg
				apiError = checkVal.apiError
					
			end
				
			if ( ok )
				
				checkVal = ._SubclassGetLocationID( prgCtx, request, undefined )
				
				if ( checkVal.ok == TRUE )
				
					id = checkVal.locationID
						
				else
					
					ok = FALSE
					errMsg = checkVal.errMsg
					apiError = checkVal.apiError
					
				end
			
			end
				
			// Get the set of non-default columns in order to determine what to output to the browse view
				
			if ( ok )
				
				checkVal = ._GetBrowseColumnsByID( prgCtx, id, FALSE )
					
				if ( checkVal.ok == TRUE )
					
					columns = checkVal.columns
		
				else
					
					extraColumnsOK = FALSE
					
				end
				
			end
				
			//find out if the Advanced Version column is displayed
		
			if ( ok )
		
				for column in columns
		
					if ( column.hasMajorMinor )
		
						hasMajorMinorColumnDisplayed = TRUE
						break
		
					end
		
				end
		
			end
		
			if ( ok && ( showMinorDataEnabled || hasMajorMinorColumnDisplayed ) )
		
				//let's see if there are any minor version documents in these contents
		
				for nodeRec in contents
		
					if ( IsDefined( nodeRec.Major ) && IsDefined( nodeRec.VersionNum ) )
		
						minorVersionIDs = { @minorVersionIDs, nodeRec.DataID }
		
					end
		
				end
		
				if ( Length( minorVersionIDs ) == 0 )
		
					showMinorDataEnabled = FALSE
					hasMajorMinorColumnDisplayed = FALSE
		
				end
		
			end
		
			if ( ok && showMinorDataEnabled )
		
				checkVal = ._GetMinorVersionMetadata( prgCtx, minorVersionIDs )
		
				if ( checkVal.ok == TRUE )
		
					minorVersionMetadata = checkVal.contents
		
				else
		
					//just ignore any errors from here and show the major version data
					//since errors will block any content from being displayed
		
				end
		
				//add "version" as the current version for thumbnail to retrieve the minor version
		
				if ( RecArray.IsColumn( contents, "Version" ) == 0 )
		
					RecArray.AddField( contents, "Version" )
		
				end
		
				RecArray.AddField( contents, "LastVersionDate_minor" )
		
			end
		
			if ( ok && hasMajorMinorColumnDisplayed )
		
				checkVal = ._GetMajorVersionMetadata( prgCtx, minorVersionIDs )
		
				if ( checkVal.ok == TRUE )
		
					majorVersionMetadata = checkVal.contents
		
				else
		
					//just ignore any errors from here
					//since errors will block any content from being displayed
		
				end
		
		
				//add "WND_Version" to hold the current major version display value
		
				if ( RecArray.IsColumn( contents, "WND_Version" ) == 0 )
		
					RecArray.AddField( contents, "WND_Version" )
		
				end
					
			end
		
				
			if ( ok )
				
				// Check if the Promoted Commands are overridden by ActiveView.
				// This function runs the ActiveView template for this node.
		
				$ActiveView.ActiveViewAPI.ProcessPromotedCommandsOverrideGetAV( prgCtx, request, contents )
		
				for nodeRec in contents
		
					rowNum += 1
					imgStr = ""
						
					if ( showMinorDataEnabled || hasMajorMinorColumnDisplayed )
						
						canSeeMinorVersions = Undefined //resetting
							
						llnode = $LLIAPI.LLNodeSubsystem.GetItem( nodeRec.subType ) 
						
						//check for minor version access
						
						if ( llnode.IsMajorMinorNode( dapiCtx, nodeRec ) )
						
							canSeeMinorVersions = llnode.CanSeeMinorVersions( dapiCtx, nodeRec )
						
						end
						
						if ( showMinorDataEnabled && canSeeMinorVersions )
			
							if ( IsFeature( minorVersionMetadata, nodeRec.DataID ) )
								
								nodeRec.DataSize = minorVersionMetadata.( nodeRec.DataID ).DataSize
								nodeRec.MimeType = minorVersionMetadata.( nodeRec.DataID ).MimeType
								nodeRec.Version = nodeRec.VersionNum
								nodeRec.LastVersionDate_minor = minorVersionMetadata.( nodeRec.DataID ).LastVersionDate
								
							end
							
						end
							
						if ( hasMajorMinorColumnDisplayed && IsFeature( majorVersionMetadata, nodeRec.DataID ) )
							
							nodeRec.WND_Version = majorVersionMetadata.( nodeRec.DataID ).VerMajor
							
						end
							
					end
						
					webNode = webNodes.GetItem( nodeRec.subtype )
					promotedCmds = webNode.CmdsPromote( prgCtx, nodeRec, "displayPromotedDetails" )
					/// --- patched 13.10.2021 --- added check openLink
					assoc openLinkData = _getOpenLink(prgCtx, id)
					dynamic od
					open = webNode.Cmd( "open" )
					for od in openLinkData.data
						if( od.subtype == nodeRec.SubType )
									
							if( od.cascading )
								open = webNode.Cmd( od.signature, od.cmdtype)
							elseif( nodeRec.parentID == openLinkData.rootID )
								open = webNode.Cmd( od.signature, od.cmdtype)
							end
							break
						end
					end
							
					/// --- patch end
					linkStr = open.DisabledUnescapedHref(
								prgCtx,
								request,
								nodeRec,
								nodeRec.name,
								Undefined,
								nextURL )
		
		
		
					if( nodeRec.SubType == 31066 )
						sizeStr = _Size( prgCtx, nodeRec )
					else
						sizeStr = webNode.Size( nodeRec )
					end
		
					// Just put out the image to use.
					imgLargeStr = webNode.BrowseGIFLarge( prgCtx, nodeRec )
						
					// Get the thumbnail image
					// To improve performance, do not retrieve thumbnails for a detailed view if multiView is disabled. For a detailed
					// viewing, the 'needThumbnails' feature is added and set within the request record. This is found in webNode\html\browseview.html.
					if ( needThumbnails ) 
		
						
						imgThumbnailStr = webNode._GetImgThumbnailStr( prgCtx, request, nodeRec )
					end
						
					// Get the file and classes required to display the image using a sprite library as an actual img
					imgMapClassImgClass = webNode.GIFSmallIconMapImgClass( prgCtx, nodeRec )
					imgMapClassImgFile = webNode.GIFSmallIconMapImgFile( prgCtx, nodeRec )
						
					// Get the classes required to display the image using a background sprite library
					imgMapClassSmall = webNode.GIFSmallIconMapClassEx( prgCtx, nodeRec )
						
					if ( IsDefined( imgMapClassSmall ) && ( imgMapClassSmall == '' ) )
		
						// If there are no classes returned, then get the gif
		
		
		
						imgStr = webNode.GIF( nodeRec )
		
					end
		
					// TODO: this should get optimized to not return the full string, but an array that is the href and the name
					promotedCmdsStr = ""
		
					for promotedCmd in promotedCmds
		
						tooltip = promotedCmd.Object.GetTooltip( prgCtx, nodeRec )
							
						if( IsDefined( tooltip ) && Length( tooltip ) > 0 )
		
							titleHTML = Str.Format( 'TITLE="%1"', Web.EscapeHTML( tooltip) )
		
						else
		
							titleHTML = ""
		
						end
							
						promotedCmdsStr += Str.Format(
											'&nbsp;<A DATA-OTNAME="%2" HREF="%1" %3>%2</A>&nbsp;',
											promotedCmd.Object.URL( request, nodeRec, nextURL ),
											promotedCmd.Object.GetShortName( prgCtx, nodeRec ),
											titleHTML )
		
						// Delete temp objects created by the ActiveView Promoted Commands override.
		
						if ( promotedCmd.Object.fActiveViewTempCmd == TRUE )
		
							OS.Delete( promotedCmd.Object )
		
						end
		
					end
		
					modifiedImgsStr = webNodeUtils.ModifiedIMG( now, nodeRec, times )
		
					for cb in modifiedImageCallbackRegistry.Get( nodeRec.subtype )
		
						modifiedImgsStr = modifiedImgsStr + factory.Instance( cb ).Execute( prgCtx, request, nodeRec )
		
					end
		
					// If past the first row, add the separator
		
					if ( rowNum > 1 )
		
						outString += ", "
		
					end
		
					dateStr = $WEBDSP.HTMLPkg.FmtDate( nodeRec.ModifyDate, TRUE, tzOffset )
		
					if ( IsDefined( nodeRec.ModifyDate ) )
		
						modifyDate = nodeRec.modifyDate
						dateReal = Date.DateToString( modifyDate - tzOffset, "%Y%m%d%H%M%S" )
							
					else
						
						dateReal	= ""
							
					end
						
					//format create date
					createDateStr = $WEBDSP.HTMLPkg.FmtDate( nodeRec.CreateDate, TRUE, tzOffset )
						
					//
					// Start a new result block
					//
					// For performance reasons, we are creating an Assoc and then calling Web.ToJSON, 
					// rather than calling _AddItemToJSON for each field
					//  
					// However, in order to maintain backwards compatibility with the response output, 
					// we will need to perform the same formatting found in _AddItemToJSON:
					//	- all returned values need to be represented as strings
					//	- don't return the field if the value is undefined (otherwise we would be returning a quoted question mark)
					//
					tmpAssoc = Assoc.CreateAssoc()
						
					if ( IsDefined( canSeeMinorVersions ) )
							
						tmpAssoc.canSeeMinorVersions = Str.String( canSeeMinorVersions )
					end
						
					tmpAssoc.checked = Str.String( FALSE )
					tmpAssoc.createDate = createDateStr	
					tmpAssoc.creator = $LLIAPI.UsersPkg.UserDisplayNameGet(prgCtx, nodeRec.CreatedBy, FALSE, cachedUserDisplayNames )
					tmpAssoc.creatorId = Str.String( nodeRec.CreatedBy )
					tmpAssoc.dataId = Str.String( nodeRec.DataId )
						
					if ( IsFeature( nodeRec, 'dataSize' ) && IsDefined( nodeRec.dataSize ) )
							
						tmpAssoc.dataSize = Str.String( nodeRec.dataSize )
					end
						
					tmpAssoc.date = dateStr
					tmpAssoc.dateReal = dateReal
					tmpAssoc.editable = Str.String( TRUE )
					tmpAssoc.imgLargeStr = imgLargeStr
					tmpAssoc.imgMapClassSmall = imgMapClassSmall
					tmpAssoc.imgMapClassImgClass = imgMapClassImgClass
					tmpAssoc.imgMapClassImgFile = imgMapClassImgFile
					tmpAssoc.imgRealLargeStr = imgRealLargeStr
					tmpAssoc.imgStatus = webNode.StatusGIF( nodeRec )
					tmpAssoc.imgStr = imgStr
					tmpAssoc.imgThumbnailStr = imgThumbnailStr
					tmpAssoc.link = linkStr
						
					if ( IsFeature( nodeRec, 'MimeType' ) && IsDefined( nodeRec.MimeType ) )
							
						tmpAssoc.mimeType = nodeRec.MimeType
					end
						
					tmpAssoc.modifiedImgs = modifiedImgsStr
					tmpAssoc.modifier = $LLIAPI.UsersPkg.UserDisplayNameGet(prgCtx, nodeRec.ModifiedBy, FALSE, cachedUserDisplayNames )
					tmpAssoc.modifierId = Str.String( nodeRec.ModifiedBy )
					tmpAssoc.name = Web.EscapeHTML( nodeRec.name )
					tmpAssoc.owner = $LLIAPI.UsersPkg.UserDisplayNameGet(prgCtx, nodeRec.UserID, FALSE, cachedUserDisplayNames )
					tmpAssoc.ownerId = Str.String( nodeRec.UserID )
					tmpAssoc.promotedCmds = promotedCmdsStr
					tmpAssoc.reservedby = $LLIAPI.UsersPkg.UserDisplayNameGet(prgCtx, nodeRec.ReservedBy, FALSE, cachedUserDisplayNames )
					tmpAssoc.reservedbyId = Str.String( nodeRec.ReservedBy )
					tmpAssoc.size = sizeStr
					tmpAssoc.statusName = webNode.StatusName( nodeRec )
					tmpAssoc.type = Str.String( nodeRec.subtype )
					tmpAssoc.typeName = webNode.Name()
						
					if ( IsDefined( nodeRec.dataType ) )
						
						tmpAssoc.dataTypeName = $WebNode.WebNodes.GetItem( nodeRec.datatype ).Name()
					end
						
					tmpAssoc.versionNum = Str.String( ( ( showMinorDataEnabled && canSeeMinorVersions ) || IsUndefined( nodeRec.Major ) ) ? nodeRec.VersionNum : nodeRec.Major )
						
					// Remove the trailing curly bracket, as the callbacks will append to this String.
					outStr = Web.ToJSON( tmpAssoc )[:-2]
					
					if ( extraColumnsOK )
						
						// Check perms - must be See Contents or greater.
		
						if ( ( $PSeeContents & nodeRec.permissions ) == $PSeeContents )
						
							for column in columns
		
								prgCtx.SetProperty( "ColumnDateTimeType_TimeZone", tzOffset )
									
								if ( column.hasMajorMinor == TRUE && IsDefined( column.DataTypeObj ) )
									
									checkVal = column.DataTypeObj.GetDisplayValue( prgCtx, nodeRec.( column.columnName ), canSeeMinorVersions, nodeRec )							
										
								else
									if( IsDefined( column.DataTypeObj ) )
										
										checkVal = column.DataTypeObj.GetDisplayValue( prgCtx, nodeRec.( column.columnName ) )
									else
										
										checkVal.OK = FALSE
									end
								end
			
								if ( checkVal.OK == TRUE )
		
									value = checkVal.DisplayValue
		
								else
		
									value = ""
		
								end
									
								if ( column.longText == 2 )
		
									value = $WEBLL.WebUtils.Truncation( value, column.columnDisplayWidth )
		
								end
		
								outStr += ._AddItemToJSON( column.columnName, value, TRUE )
		
								// Send a separate raw value if it is different from the display value.
		
								if ( value != nodeRec.( column.columnName ) )
		
									outStr += ._AddItemToJSON( Str.Format( "%1_raw", column.columnName ), nodeRec.( column.columnName ), TRUE )
		
		
		
		
								end
		
							end
								
						end
		
					end
				
					// If the object is a container then the page and sort information will be appended automatically
				
					if ( webnode.Container() )
		
						outStr += ._AddItemToJSON( "container", TRUE, TRUE )
		
					end
		
					//
					// If the user settings say to put out descriptions then add them to the data block otherwise don't bother 
					// since it would be wasted.
					//
		
					if ( itemDescription && IsDefined( nodeRec.DComment ) )
		
						outStr += ._AddItemToJSON( "dcomment", Web.EscapeHTML( nodeRec.DComment ), TRUE )
		
					end
		
					// There is a featured item view to this object
					outStr += ._AddItemToJSON( "catalog", ( 1 == nodeRec.Catalog ) ? 1 : "", TRUE )
		
					// Now call the subclass to add data for this particular item. 
					outStr = ._SubclassAdjustContentRow(
								prgCtx,
								request,
								nodeRec,
								outStr )
					outStr += "}"
						
					outString = outString + outStr
				end
		
			end
		
			outString += ']'
		
			rtnVal.ok = ok
			rtnVal.errMsg = errMsg
			rtnVal.apiError = apiError
			rtnVal.haveBigImages = haveBigImages
			rtnVal.outString = outString
				
		
			return rtnVal 
		end
		
		function String _Size( \
			Object		prgCtx, \
			Dynamic		node )									//	WebNodes view row. 
				
			String	size 
					
			Boolean	hideContainerSize = .shouldHideSize()
			Object	llNode =  $LLIApi.LLNodeSubsystem.GetItem( node.SubType )
			Integer	items = node.childCount
			Long	filesize = node.dataSize
			if( node.SubType == 31066 )
					
				String sqlStr = Str.Format( "select count(*) childCount from ( select distinct ans.DataID  from DTreeAncestors ans left join DTreeCore dt on dt.DataID = ans.DataID where (ans.AncestorID = %1 or  ans.AncestorID = -%1) and ( ans.DataID <> AncestorID and ans.DataID + AncestorID <> 0 ) and dt.SubType = 144 ) r", node.DataID )
				Assoc  res = $SSCommon.Utils.execSQL( prgCtx, this, sqlStr )
				if( res.ok && Length( res.data ) > 0 ) 
					items = res.data[1].childCount
				end
			end
			//	Size doesn't apply to Aliases or Generations, and to containers if hideContainerSize is true.
			if ( ( node.SubType in { $TypeAlias, $TypeGeneration } ) || ( hideContainerSize && llNode.IsContainer() ) )
				size = ''
			elseif ( filesize > 0 )
				size = $LLIAPI.FormatPkg.ToByteString( filesize )
			else	
				size = Str.Format( \
						[WebNode_ErrMsg.OneItemOrNItems], \
						items, \
						( items == 1 ) ? [Web_Misc.Item] : [Web_Misc.Items] )
			end
			return size
		end
				
		//--- patched 13.10.2021
		function assoc _getOpenLink(Object prgCtx, Integer ID)
					
			assoc retVal = assoc{ "data":{} }//Assoc{"signature":Undefined, "cmdtype":Undefined, "SubTypes":{}}
					
			String sqlStr = "select d.DataID, d.AncestorID from DTreeAncestors d " +
				"where d.DataID = %1 and d.AncestorID in ( %2 ) order by d.AncestorID desc"
			dynamic res = CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'PAWDATTRIBUTES', 'OpenLinksSettings' )
					
			if( type( res ) == Assoc.AssocType \
					&& Length( Assoc.Keys( res ) ) > 0 )
						
				sqlStr = str.format( sqlStr, ID, Str.Join( Assoc.Keys( res ), ', ' ) )
				assoc dbres = $SSCommon.Utils.execSQL( prgCtx, this, sqlStr )
				if( dbres.ok && length( dbres ) > 0 && \
						isDefined( res.( str.string( dbres.data[1].AncestorID ) ) ) )
							
					assoc openData = res.( str.string( dbres.data[1].AncestorID ) )
					return assoc{"data":openData.openLinkData, "rootID": dbres.data[1].AncestorID }
				end
			end
			return retVal
		end
		//-- 
	endscript
end
