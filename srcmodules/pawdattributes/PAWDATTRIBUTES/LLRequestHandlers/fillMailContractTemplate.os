package PAWDATTRIBUTES::LLRequestHandlers

public object fillMailContractTemplate inherits PAWDATTRIBUTES::LLRequestHandlers::PAWDAttributesLLRequestHandler
	override	List	fPrototype = { 
		{ 'objID', IntegerType, 'objID', FALSE },
		{ 'templateID', StringType, 'templateID', FALSE },
		{ 'valueAttributeDocuments', ListType, 'objID', FALSE },
		{ 'valueAttributeDistributionGroups', ListType, 'objID', FALSE }
	}
	
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		 
		Object		prgCtx	 = $sscommon.Utils.GetAdminPrgCtx()
		Assoc		ret = Assoc{"ok":true, "errMsg":""}, settings
		Boolean		go = false		
		Integer		id, i = 1
		Dynamic		ownerNode, node, webNode, llNode, webOwnerNode, llOwnerNode, nodeData, nodeOwnerData, attrData, 
					ownerAttrData, attrDefData, c,
					defineDocCategories, defineOwnerDocCategories, cat, attr
		String		links = ""
		List		catList, catOwnerList
		Assoc		repTags
		
		if( Length( r.valueAttributeDocuments ) > 0 )
			if( Length( r.valueAttributeDistributionGroups ) > 0 )
				go = true
			else
				ret = Assoc{ "ok":false, "errMsg":[PAWDATTRIBUTES_HTML_LABEL.ReciepmentsListIsEmpty] };
			end
		else
			ret = Assoc{ "ok":false, "errMsg":[PAWDATTRIBUTES_HTML_LABEL.DocumentsListIsEmpty] };
		end
		if( go )
			node = DAPI.GetNodeByID( prgCtx.DSession().fSession, r.objID )
			Integer	permitedCategory = -1 
					//, recycleBinVolume = -1
			//if ( IsDefined( $LLIAPI.DeletedItemsVolDataID ) )
				//recycleBinVolume = $LLIAPI.DeletedItemsVolDataID
			//end
			Dynamic	copySettings	=	CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'PAWDATTRIBUTES', 'AksPrcCopyBWPRSettings' )
			if( Type( copySettings.permitedCategory ) == StringType )
				permitedCategory = Str.StringToValue( settings.permitedCategory )
			else
				permitedCategory = copySettings.permitedCategory
			end
			
			String	sqlStr = 	"with recurs( SubType, DataID, ParentID, OwnerID, Name ) as " + 
							"( " +
							"select dt.SubType, dt.DataID, dt.ParentID, dt.OwnerID, dt.Name from DTree as dt where DataID = " + Str.String( node.pID ) + " " +
							"union all " +
							"select dt1.SubType, dt1.DataID, dt1.ParentID, dt1.OwnerID, dt1.Name from DTree as dt1 " +
							"inner join recurs as r on ( r.ParentID = dt1.DataID or r.ParentID = -dt1.DataID ) and dt1.SubType <> 144 " +	
							") " +
							"select distinct ll.DefID, r.* from recurs as r " +
							"inner join LLAttrData as ll on ll.ID = r.DataID and ll.DefID = " + Str.String( permitedCategory ) + " " +
							"where r.SubType in (0, 848) "
							//"and r.OwnerID != " + Str.String( recycleBinVolume ) + " and r.OwnerID != -" + Str.String( recycleBinVolume ) ;
			Dynamic sRes = $SSCommon.Utils.execSQL( prgCtx, this, sqlStr )
			if( sRes.ok && Length( sRes.data ) > 0 )
				ownerNode = DAPI.GetNodeByID( prgCtx.DSession().fSession, sRes.data[1].DataID ) 
			end
			if ( IsDefined( ownerNode ) && IsNotError( ownerNode ) )
				webOwnerNode = $WebNode.WebNodes.GetItem( ownerNode.pSubType )
				if( IsNotError( webOwnerNode ) )
					llOwnerNode = WebOwnerNode.LLNode();
					if( IsError( llOwnerNode ) )
						go = false;
						ret = Assoc{"ok":false, "errMsg": "Can not get llnode by objID = " + Str.String( ownerNode.pID ) }
					end
				else
					go = false;
					ret = Assoc{"ok":false, "errMsg": "Can not get webnode by objID = " + Str.String( ownerNode.pID ) }
				end
			else
				go = false;
				ret = Assoc{"ok":false, "errMsg":"Can not get node by ID=" + Str.String( r.objID ) }
			end
			
			if ( IsDefined( node ) && IsNotError( node ) )
				webNode = $WebNode.WebNodes.GetItem( node.pSubType )
				if( IsNotError( webNode ) )
					llNode = WebNode.LLNode();
					if( IsError( llNode ) )
						go = false;
						ret = Assoc{"ok":false, "errMsg": "Can not get llnode by objID = " + Str.String( node.pID ) }
					end
				else
					go = false;
					ret = Assoc{"ok":false, "errMsg": "Can not get webnode by objID = " + Str.String( node.pID ) }
				end
			else
				go = false;
				ret = Assoc{"ok":false, "errMsg":"Can not get node by ID=" + Str.String( r.objID ) }
			end
		end
		if( go )
			nodeData = llnode.NodeCategoriesGet( node )
		 	if( nodeData.OK )
		 		attrData = nodeData.AttrData
		 		attrDefData = nodeData.AttrData.fDefinitions
				defineDocCategories  = nodeData.AttrData.AttrGroupList()
				for c in defineDocCategories
					catList = List.SetAdd( catList, c[1] )
				end
			else
				go = false;
				ret = Assoc{"ok":false, "errMsg":"Can not get attrs data for object objID = " + Str.String( node.pID ) }
		 	end
		end
		if( go )
			nodeOwnerData = llnode.NodeCategoriesGet( ownerNode )
		 	if( nodeOwnerData.OK )
		 		ownerAttrData = nodeOwnerData.AttrData
		 		
				defineOwnerDocCategories  = nodeOwnerData.AttrData.AttrGroupList()
				for c in defineOwnerDocCategories
					catOwnerList = List.SetAdd( catOwnerList, c[1] )
				end
			else
				go = false;
				ret = Assoc{"ok":false, "errMsg":"Can not get attrs data for object objID = " + Str.String( ownerNode.pID ) }
		 	end
		end
		
		if( go )
			settings = $PAWDATTRIBUTES.Utils.getProcurementContractsProfileCatSettings( prgCtx )
			if( settings && IsNotError( settings ) )
				Dynamic ad, rD
				Integer	dictRecID
				String  dictTable, dictPC, sqlData
				
				for cat in defineOwnerDocCategories
					for attr in ownerAttrData.fData.( cat ).values[1]
						if( cat[1] == settings.eTemplate.CategoryRequisitionAttr && attr.ID == settings.eTemplate.AttributeRequisitionAttr  )
							repTags.ATTRREQUSITION = Str.String( ownerAttrData.fData.( cat ).values[1].( attr.ID ).Values[1] )
						end
					end
				end
				for cat in defineDocCategories
					for attr in attrData.fData.( cat ).values[1]
						if( cat[1] == settings.eTemplate.CategoryContractAttr && attr.ID == settings.eTemplate.AttributeContractAttr && settings.eTemplate.AttributeContractField  )
							
							for ad in attrDefData.( cat ).children
								if( ad.ID == settings.eTemplate.AttributeContractAttr )
									break
								end
							end
							if( isFeature( ad, 'Type' ) && ad.Type == 600 )
								
								dictTable= ad.DictionaryTableName
								dictPC = ad.CurrentPrimaryKey
								dictRecID = attr.values[ 1 ]
								sqlData = "select [" + settings.eTemplate.AttributeContractField + "] from [" + dictTable + "] where [" +  dictPC + "] = " + str.String( dictRecID )
								rD = $SSCommon.Utils.execSQL( prgCtx, this, sqlData )
								if( rD.ok && Length( rD.data ) > 0 )
									repTags.ATTRCONTRACT = rd.data[1].( settings.eTemplate.AttributeContractField )//Str.String( attrData.fData.( cat ).values[1].( attr.ID ).Values[1] )
								end
							end
						end
						
						if( cat[1] == settings.eTemplate.CategoryVendorAttr && attr.ID == settings.eTemplate.AttributeVendorAttr  && settings.eTemplate.AttributeVendorField )
							
							for ad in attrDefData.( cat ).children
								if( ad.ID == settings.eTemplate.AttributeVendorAttr )
									break
								end
							end
							if( isFeature( ad, 'Type' ) && ad.Type == 600 )
								
								dictTable= ad.DictionaryTableName
								dictPC = ad.CurrentPrimaryKey
								dictRecID = attr.values[ 1 ]
								sqlData = "select [" + settings.eTemplate.AttributeVendorField + "] from [" + dictTable + "] where [" +  dictPC + "] = " + str.String( dictRecID )
								rD = $SSCommon.Utils.execSQL( prgCtx, this, sqlData )
								if( rD.ok && Length( rD.data ) > 0 )
									repTags.ATTRVENDOR = rd.data[1].( settings.eTemplate.AttributeVendorField )//Str.String( attrData.fData.( cat ).values[1].( attr.ID ).Values[1] )
								end
							end
						end
					end
				end
			else
				go = false;
				ret = Assoc{"ok":false, "errMsg":"Can not read Procurment contract profile settings" }
			end
			
			if( !repTags.ATTRCONTRACT || !repTags.ATTRREQUSITION || !repTags.ATTRVENDOR )
				go = false;
				List errorContent = {}
				String	errorContentStr = ""
				if( !repTags.ATTRCONTRACT )
					errorContent = List.setAdd( errorContent, "Contract#" )
				end
				if( !repTags.ATTRREQUSITION  )
					errorContent = List.setAdd( errorContent, "Requsition" )
				end
				if( !repTags.ATTRVENDOR  )
					errorContent = List.setAdd( errorContent, "Vendor" )
				end
				for ( i = 1; i<=Length(errorContent);i+=1)
					if( i>1 )
						errorContentStr += ", "
					end
					errorContentStr +=errorContent[i]
				end
				ret = Assoc{"ok":false, "errMsg": [PAWDATTRIBUTES_HTML_LABEL.Thefollowingattributesarenotfilledin] + " """+ errorContentStr+"""" }
			end
		end
		
		if( go )
			String	linksType = settings.eTemplate.linksType,
					linkTemplate = settings.eTemplate.htmlTemplate
			if( linksType in {'1', 'A', 'A', 'I', 'i'} )
				links += "<ol type='" + linksType + "'>"
			elseif( linksType in {'disc', 'circle', 'square'} )
				links += "<ul type='" + linksType + "'>"
			else
				links += "<ul>"
			end
			for id in r.valueAttributeDocuments
				node = DAPI.GetNodeByID( prgCtx.DSession().fSession, id )
				if ( IsDefined( node ) && IsNotError( node ) )
					links += "<li>" 
					if( node.pSUBTYPE == 144 )
						links += "<a href='" + .URL() + "?func=ll&objaction=overview&objid=" + Str.String( node.pID ) + "'>" + .getLinkContent( prgctx, node, linkTemplate ) + "</a>"
					else
						links += "<a href='" + .URL() + "?func=ll&objaction=browse&objid=" + Str.String( node.pID ) + "'>" + .getLinkContent( prgctx, node, linkTemplate ) + "</a>"  
					end
					links += "</li>"
				end
			end
			if( linksType in {'1', 'A', 'A', 'I', 'i'} )
				links += "</ol>"
			elseif( linksType in {'disc', 'circle', 'square'} )
				links += "</ul>"
			else
				links += "</ul>"
			end
			
			if( settings.eTemplate.reportLink && settings.eTemplate.reportTag )
				repTags.REPORTLINK =  "<a href='" + settings.eTemplate.reportLink + "'>" + settings.eTemplate.reportTag + "</a>"
			end
			if( $Ssemailsupport )
				repTags.LINKS = links
				String message = "", query = 	"SELECT Subject, Message  FROM SSEmailTemplates WHERE TemplateID = :A1"
				Dynamic dbResults = $SSCommon.Utils.execSQL( prgCtx, this, query, FALSE, { r.templateID } )
				if ( !dbResults.ok )
					ret = Assoc{ "ok":false, "errMsg":"Can't get template from db: " + dbResults.errMsg }
				else
					Dynamic recArr = dbResults.data[1]
					message = recArr.Message
				end
				
				.PrepareTags( prgCtx, repTags )
				message = .ReplaceTags( message, repTags ) 
				/*
				sendRes = $Ssemailsupport.SendSMTPMailFromTemplate( 
					prgCtx, \
					destanationList, //List	recipients, \
					destanationList, // header fields
					"notifyAgent@kpo.kz", //String	fromAddress, \
					"notifyAgent@kpo.kz", //String	replyTo, \
					r.templateID, //String	templateId, \
					repTags,//Assoc	replacementTags, \
					UNDEFINED,//String	bodyFileName = UNDEFINED, \
					'text/html',//String	bodyFileMime = UNDEFINED,
					{}//List	nodeIds = {}
				);
				*/
				ret = Assoc{"ok":true, "errMsg":"", "message" : message }
			else
				ret = Assoc{"ok":false, "errMsg":"No install module SSEMAILSUPPORT" }
			end
		end
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( ret ) );
	end
	
	private function String getLinkContent( Object prgctx, DAPINODE node, String linkTemplate )
		String fillTemplate = "";
		fillTemplate = Str.ReplaceAll( linkTemplate, "%DOCNAME%", node.pName ) 
		return fillTemplate
	end
	
	private function String ReplaceTags( String message, Assoc replacementTags )
		String key
		for key in Assoc.Keys(replacementTags)	
			String tagVal = Str.String(replacementTags.(key))
			message = Str.ReplaceAll(message, '%' + key + '%', tagVal)
		end
		return message
	end
	
	private function Assoc PrepareTags( Object 	prgCtx, Assoc replacementTags )
		
		String key
		for key in Assoc.Keys(replacementTags)
			if key == 'DOCURL'
				String link = .GetDocLink( prgCtx, replacementTags.( key ) )
				replacementTags.(key) = link
			end
		end
		return replacementTags
	end
	
	private function String GetDocLink( Object prgCtx, Integer nodeID )
		
		Dynamic	iniValue = CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'Livelink.WebInfo', 'URL' )
		String		urlPrefix = ''
		if IsNotError( iniValue ) && IsDefined(urlPrefix)
			urlPrefix = iniValue[1]
		end
		Dynamic Result = CAPI.Exec( prgCtx.fDBConnect.fConnection, 'SELECT Name FROM DTree WHERE DataID = :A1 ', nodeID )
		String docName = IsNotError( Result ) && IsDefined(Result) && Length(Result) > 0? Result[1].Name : 'Undefined'
		String link = Str.Format("<a href='%1?func=ll&objId=%2&objAction=browse'>%3</a>", urlPrefix, nodeID, docName)
		return link
	end
end