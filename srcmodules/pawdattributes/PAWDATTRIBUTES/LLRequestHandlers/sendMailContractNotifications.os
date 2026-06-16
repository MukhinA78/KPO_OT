package PAWDATTRIBUTES::LLRequestHandlers

public object sendMailContractNotifications inherits PAWDATTRIBUTES::LLRequestHandlers::PAWDAttributesLLRequestHandler
	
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
		
		object		userPrgCtx = .PrgSession() 
		Object		prgCtx	 = $sscommon.Utils.GetAdminPrgCtx()
		Assoc		ret = Assoc{"ok":true, "errMsg":""}, settings
		Boolean		go = false
		Integer		id
		Dynamic		node, ownerNode, webNode, llNode, webOwnerNode, 
					llOwnerNode, nodeData, nodeOwnerData, attrData, attrDefData, c,
					ownerAttrData,
					defineDocCategories, defineOwnerDocCategories, cat, attr
		String		links = "";
		List		destanationList, destanationUsers = {}, catList, catOwnerList
		Assoc		sendRes, repTags
		$PAWDATTRIBUTES.AttrPrivateUtils.putRecordToPAWDMailContractLogData(
				prgCtx, 
				"Info", 
				"User: (" + Str.String( PrgCtx.fUSession.fUserName ) + "ID=" + Str.String( PrgCtx.fUSession.fUserId ) + "), " + \
				"ObjID=" + Str.String( r.objID ) + ". " + \
				"Reciepment list=" + Str.ValueToString( r.valueAttributeDistributionGroups ) + ". " + \
				"Try send mail contract notifications. Begin." )
		if( Length( r.valueAttributeDocuments ) > 0 )
			if( Length( r.valueAttributeDistributionGroups ) > 0 )
				go = true
			else
				ret = Assoc{ "ok":false, "errMsg":"[PAWDATTRIBUTES_HTML_LABEL.ReciepmentsListIsEmpty]", "destanationUsers" : destanationUsers };
				$PAWDATTRIBUTES.AttrPrivateUtils.putRecordToPAWDMailContractLogData( 
				prgCtx, 
				"Error", 
				"User: (" + Str.String( PrgCtx.fUSession.fUserName ) + "ID=" + Str.String( PrgCtx.fUSession.fUserId ) + "), " + \
				"ObjID=" + Str.String( r.objID ) + ". " + \
				[PAWDATTRIBUTES_HTML_LABEL.ReciepmentsListIsEmpty] )
			end
		else
			ret = Assoc{ "ok":false, "errMsg":"[PAWDATTRIBUTES_HTML_LABEL.DocumentsListIsEmpty]", "destanationUsers" : destanationUsers };
			$PAWDATTRIBUTES.AttrPrivateUtils.putRecordToPAWDMailContractLogData( 
				prgCtx, 
				"Error", 
				"User: (" + Str.String( PrgCtx.fUSession.fUserName ) + "ID=" + Str.String( PrgCtx.fUSession.fUserId ) + "), " + \
				"ObjID=" + Str.String( r.objID ) + ". " + \
				[PAWDATTRIBUTES_HTML_LABEL.DocumentsListIsEmpty] )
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
							"where r.SubType in (0, 848) "// + 
							//"and r.OwnerID  != " + Str.String( recycleBinVolume ) + " and r.OwnerID != -" + Str.String( recycleBinVolume )
			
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
						ret = Assoc{"ok":false, "errMsg": "Can not get llnode by objID = " + Str.String( node.pID ), "destanationUsers" : destanationUsers };
						$PAWDATTRIBUTES.AttrPrivateUtils.putRecordToPAWDMailContractLogData( 
							prgCtx, 
							"Error", 
							"User: (" + Str.String( PrgCtx.fUSession.fUserName ) + "ID=" + Str.String( PrgCtx.fUSession.fUserId ) + "), " + \
							"ObjID=" + Str.String( r.objID ) + ". " + \
							"Can not get llnode by objID = " + Str.String( node.pID ) )
					end
				else
					go = false;
					ret = Assoc{"ok":false, "errMsg": "Can not get webnode by objID = " + Str.String( node.pID ), "destanationUsers" : destanationUsers };
					$PAWDATTRIBUTES.AttrPrivateUtils.putRecordToPAWDMailContractLogData( 
							prgCtx, 
							"Error", 
							"User: (" + Str.String( PrgCtx.fUSession.fUserName ) + "ID=" + Str.String( PrgCtx.fUSession.fUserId ) + "), " + \
							"ObjID=" + Str.String( r.objID ) + ". " + \
							"Can not get webnode by objID = " + Str.String( node.pID ) )
				end
			else
				go = false;
				ret = Assoc{"ok":false, "errMsg":"Can not get node by ID=" + Str.String( r.objID ), "destanationUsers" : destanationUsers };
				$PAWDATTRIBUTES.AttrPrivateUtils.putRecordToPAWDMailContractLogData( 
							prgCtx, 
							"Error", 
							"User: (" + Str.String( PrgCtx.fUSession.fUserName ) + "ID=" + Str.String( PrgCtx.fUSession.fUserId ) + "), " + \
							"ObjID=" + Str.String( r.objID ) + ". " + \
							"Can not get node by ID=" + Str.String( r.objID ) )
			end
		end
		
		if( go )
			nodeData = llnode.NodeCategoriesGet( node );
		 	if( nodeData.OK )
		 		attrData = nodeData.AttrData;
		 		attrDefData = nodeData.AttrData.fDefinitions;
				defineDocCategories  = nodeData.AttrData.AttrGroupList();
				for c in defineDocCategories
					catList = List.SetAdd( catList, c[1] );
				end
			else
				go = false;
				ret = Assoc{"ok":false, "errMsg":"Can not get attrs data for object objID = " + Str.String( node.pID ), "destanationUsers" : destanationUsers };
				$PAWDATTRIBUTES.AttrPrivateUtils.putRecordToPAWDMailContractLogData( 
							prgCtx, 
							"Error", 
							"User: (" + Str.String( PrgCtx.fUSession.fUserName ) + "ID=" + Str.String( PrgCtx.fUSession.fUserId ) + "), " + \
							"ObjID=" + Str.String( r.objID ) + ". " + \
							"Can not get attrs data for object objID = " + Str.String( node.pID ) )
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
				ret = Assoc{"ok":false, "errMsg":"Can not get attrs data for object objID = " + Str.String( ownerNode.pID ), "destanationUsers" : destanationUsers };
		 	end
		end
		
		if( go )
			settings = $PAWDATTRIBUTES.Utils.getProcurementContractsProfileCatSettings( prgCtx )
			Dynamic ad, rD
			Integer dictRecID
			String  dictTable, dictPC, sqlData
			if( settings && IsNotError( settings ) )
				for cat in defineDocCategories
					for attr in attrData.fData.( cat ).values[1]
						if( cat[1] == settings.eTemplate.CategoryContractAttr && attr.ID == settings.eTemplate.AttributeContractAttr  )
							//repTags.ATTRCONTRACT = Str.String( attrData.fData.( cat ).values[1].( attr.ID ).Values[1] )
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
									repTags.ATTRCONTRACT = rd.data[1].( settings.eTemplate.AttributeContractField )
								end
							end
						end	
						if( cat[1] == settings.eTemplate.CategoryVendorAttr && attr.ID == settings.eTemplate.AttributeVendorAttr  )
							//repTags.ATTRVENDOR = Str.String( attrData.fData.( cat ).values[1].( attr.ID ).Values[1] )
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
									repTags.ATTRVENDOR = rd.data[1].( settings.eTemplate.AttributeVendorField )
								end
							end
						end
					end
				end
				
				for cat in defineOwnerDocCategories
					for attr in ownerAttrData.fData.( cat ).values[1]
						if( cat[1] == settings.eTemplate.CategoryRequisitionAttr && attr.ID == settings.eTemplate.AttributeRequisitionAttr  )
							repTags.ATTRREQUSITION = Str.String( ownerAttrData.fData.( cat ).values[1].( attr.ID ).Values[1] )
						end
					end
				end
			else
				go = false;
				ret = Assoc{"ok":false, "errMsg":"Can not read Procurment contract profile settings", "destanationUsers" : destanationUsers  };
				$PAWDATTRIBUTES.AttrPrivateUtils.putRecordToPAWDMailContractLogData( 
					prgCtx, 
					"Error", 
					"User: (" + Str.String( PrgCtx.fUSession.fUserName ) + "ID=" + Str.String( PrgCtx.fUSession.fUserId ) + "), " + \
					"ObjID=" + Str.String( r.objID ) + ". " + \
					"Can not read Procurment contract profile settings" )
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
					String sN = ( settings.serverName ) ? settings.serverName:.URL()
					if( node.pSUBTYPE == 144 )
						links += "<a href='" + sN + "?func=ll&objaction=overview&objid=" + Str.String( node.pID ) + "'>" + .getLinkContent( prgctx, node, linkTemplate )  + "</a>"
					else
						links += "<a href='" + sN + "?func=ll&objaction=browse&objid=" + Str.String( node.pID ) + "'>" + .getLinkContent( prgctx, node, linkTemplate )  + "</a>"  
					end
					//links += " - " + [PAWDATTRIBUTES_HTML_LABEL.CatPCPXLATEMsg]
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
			
			/*
			Remove foem (destanationList) all users of unsubscribe list.
			*/
			Assoc 	unsubscribeAssoc = $PAWDATTRIBUTES.Utils.getUnSubsciberUsersSettings( prgCtx )
			List	unsubscribeList = {}
			Dynamic uns
			if( unsubscribeAssoc.ok && Length( unsubscribeAssoc.data ) > 0 )
				for uns in unsubscribeAssoc.data
					if( uns.userID )
						unsubscribeList = List.setAdd( unsubscribeList, Str.StringToValue( uns.userID ) )
					end
				end
			end
			
			if( IsFeature( settings, 'isTest' ) && settings.isTest )
				Dynamic u, uData 
				for u in settings.testUsers
					if( u.id )
						uData = UAPI.GetUserByID( prgCtx.USession().fSession, Str.StringToValue( u.id ) )
						if( length( uData ) > 0 && ( uData[1].id in unsubscribeList ) <= 0 )
							uData = uData[1]
							destanationList = List.SetAdd( destanationList, uData.MAILADDRESS )
						end
					end
				end
			else
				destanationList = .getDistanationList( prgCtx, r.valueAttributeDistributionGroups, unsubscribeList )
				List additionalMailboxes = .getAdditionalMailboxes(repTags.ATTRCONTRACT, settings.eTemplate)
				destanationList = List.SetUnion( destanationList, additionalMailboxes )
			end
			if( settings.eTemplate.reportLink && settings.eTemplate.reportTag )
				repTags.REPORTLINK =  "<a href='" + settings.eTemplate.reportLink + "'>" + settings.eTemplate.reportTag + "</a>"
			end
			
			String fromAddressEmail = ( settings.senderCurrentUser && userPrgCtx.fUSession.userInfo().MailAddress ) ? userPrgCtx.fUSession.userInfo().MailAddress : ( ( settings.senderAddress ) ? settings.senderAddress : "notifyAgent@kpo.kz" )
			destanationList = List.setAdd( destanationList, fromAddressEmail )
			
			
			if( $Ssemailsupport )
				repTags.LINKS = links;
				sendRes = $Ssemailsupport.SendSMTPMailFromTemplate( 
					prgCtx, \
					destanationList, //List	recipients, \
					destanationList, // header fields
					fromAddressEmail, //String	fromAddress, \
					fromAddressEmail, //String	replyTo, \
					r.templateID, //String	templateId, \
					repTags,//Assoc	replacementTags, \
					UNDEFINED,//String	bodyFileName = UNDEFINED, \
					'text/html',//String	bodyFileMime = UNDEFINED,
					{}//List	nodeIds = {}
				)
				
				ret = sendRes
				if( ret.ok )
					$PAWDATTRIBUTES.AttrPrivateUtils.putRecordToPAWDMailContractLogData( 
						prgCtx, 
						"Info", 
						"User: (" + Str.String( PrgCtx.fUSession.fUserName ) + "ID=" + Str.String( PrgCtx.fUSession.fUserId ) + "), " + \
						"ObjID=" + Str.String( r.objID ) + ". " + \
						"Reciepment list=" + Str.ValueToString( destanationList ) + ". " + \
						"Successfully complete." )
				else
					$PAWDATTRIBUTES.AttrPrivateUtils.putRecordToPAWDMailContractLogData( 
							prgCtx, 
							"Error", 
							"User: (" + Str.String( PrgCtx.fUSession.fUserName ) + "ID=" + Str.String( PrgCtx.fUSession.fUserId ) + "), " + \
							"ObjID=" + Str.String( r.objID ) + ". " + \
							ret.errMsg )
				end
				
				destanationUsers = .getDistanationUsers( prgCtx, r.valueAttributeDistributionGroups )
				ret.destanationUsers = destanationUsers
			else
				ret = Assoc{"ok":false, "errMsg":"No install module SSEMAILSUPPORT", "destanationUsers" : destanationUsers };
				$PAWDATTRIBUTES.AttrPrivateUtils.putRecordToPAWDMailContractLogData( 
							prgCtx, 
							"Error", 
							"User: (" + Str.String( PrgCtx.fUSession.fUserName ) + "ID=" + Str.String( PrgCtx.fUSession.fUserId ) + "), " + \
							"ObjID=" + Str.String( r.objID ) + ". " + \
							"No install module SSEMAILSUPPORT" )
			end
		end
		
		$PAWDATTRIBUTES.AttrPrivateUtils.putRecordToPAWDMailContractLogData(
				prgCtx, 
				"Info", 
				"User: (" + Str.String( PrgCtx.fUSession.fUserName ) + "ID=" + Str.String( PrgCtx.fUSession.fUserId ) + "), " + \
				"ObjID=" + Str.String( r.objID ) + ". " + \
				"Try send mail contract notifications. End." )
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( ret ) )
	end
	
	private function String getLinkContent( Object prgctx, DAPINODE node, String linkTemplate )
		String fillTemplate = "";
		fillTemplate = Str.ReplaceAll( linkTemplate, "%DOCNAME%", node.pName ) 
		return fillTemplate
	end
	
	function List  getDistanationUsers( Object prgCtx = undefined, List ugList = { 1000, 1001 } )
		List ret = {}
		Dynamic ug, ugData, ug1, ugListG
		if( prgCtx == undefined )
			prgCtx = $sscommon.Utils.GetAdminPrgCtx();
		end
		for ug in ugList
			ugData = UAPI.GetByID(  prgCtx.uSession().fSession, ug )
			if( ugData && IsNotError( ugData ) )
				switch ( ugData[1].Type )
					case( 0 )
						if!( ugData[1].MailAddress )
							ugData[1].MailAddress = "no.assigned@admin.go"
						end
						ret = List.setAdd( ret, Assoc{ "mail" : ugData[1].MailAddress, "name" : ugData[1].Name, "lastname" : ugData[1].LastName, "firstname" : ugData[1].FirstName, "id" : ugData[1].ID, "type" : ugData[1].Type } )
					end 
					case( 1 )
						ugListG = UAPI.ChildrenListByID( prgCtx.uSession().fSession, ug )
						for ug1 in ugListG
							//ret = List.setAdd( ret, Assoc{ "mail" : ug1[1].MailAddress, "name" : ug1[1].Name, "lastname" : ug1[1].LastName, "firstname" : ug1[1].FirstName, "id" : ug1[1].ID, "type" : ug1[1].Type } )
							ret = List.setAdd( ret, Assoc{ "mail" : ug1.MailAddress, "name" : ug1.Name, "lastname" : ug1.LastName, "firstname" : ug1.FirstName, "id" : ug1.ID, "type" : ug1.Type } )
						end
					end
				end
			end
		end
		return ret
	end
	
	function List  getDistanationList( Object prgCtx = undefined, List ugList = { 1000, 1001 }, List unsubscribeList = {} )
		List ret = {}
		// &&  ( u.id in unsubscribeList ) > 0 )
		Dynamic ug, ugData, ug1, ugListG
		if( prgCtx == undefined )
			prgCtx = $sscommon.Utils.GetAdminPrgCtx();
		end
		for ug in ugList
			ugData = UAPI.GetByID(  prgCtx.uSession().fSession, ug )
			if( ugData && IsNotError( ugData ) )
				switch ( ugData[1].Type )
					case( 0 )
						if( ugData[1].MailAddress )
							if( ugData[1].MailAddress && ( ugData[1].MailAddress in ret ) <= 0 && ( ugData[1].id in unsubscribeList ) <= 0 )
								ret = List.setAdd( ret, ugData[1].MailAddress )
							end
						end
					end
					case( 1 )
						ugListG = UAPI.ChildrenListByID( prgCtx.uSession().fSession, ug )
						for ug1 in ugListG
							if( ug1.MailAddress && ( ug1.MailAddress in ret ) <= 0  && ( ug1.id in unsubscribeList ) <= 0 )
								ret = List.setAdd( ret, ug1.MailAddress )
							end
						end
					end
				end
			end
		end
		return ret
	end
	function List getAdditionalMailboxes(String contractType, Assoc eTemplateSettings)
		List ret = {}
		if  IsFeature(eTemplateSettings, "ContractTypes") && IsFeature(eTemplateSettings, "AdditionalMailboxes") &&
			IsDefined(eTemplateSettings.ContractTypes)    && IsDefined(eTemplateSettings.AdditionalMailboxes) &&
			Length(eTemplateSettings.ContractTypes) > 0   && Length(eTemplateSettings.AdditionalMailboxes) > 0
			
			Boolean contractTypeFounded = false
			List ContractTypes = Str.Elements(Str.ReplaceAll(eTemplateSettings.ContractTypes, " ", ""), ";")
			String _contractTypePrefix
			for _contractTypePrefix in ContractTypes
				if Length(_contractTypePrefix) > 0
					if IsDefined(Str.LocateI(contractType, _contractTypePrefix))
						contractTypeFounded = true
						break
					end
				end
			end
			if (contractTypeFounded)
				List additionalMailboxes = Str.Elements(Str.ReplaceAll(eTemplateSettings.AdditionalMailboxes, " ", ""), ";")
				String additionalMailbox
				for additionalMailbox in additionalMailboxes
					if IsDefined(additionalMailbox) && Length(additionalMailbox) > 0
						ret = List.setAdd( ret, additionalMailbox )
					end
				end
			end
		end
		
		return ret
	end
end