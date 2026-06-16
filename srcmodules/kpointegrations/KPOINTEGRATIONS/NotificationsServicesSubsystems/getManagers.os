package KPOINTEGRATIONS::NotificationsServicesSubsystems

public object getManagers inherits KPONOTIFICATIONS::ServiceSubsystem::KPONotificationsServicesSubsystem
	override	Boolean	fEnabled = true	
	override	String	MethodName = "Getting managers for owners of the document"
	override	integer methodID = 20
	
	override function Assoc Execute( Object prgCtx, Integer nodeID, Integer ruleID )
		dynamic	settings	=	CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'KPOINTEGRATIONS', 'Aks_Docs_Settings' )
		integer catId, attrId, dictFieldId
		string	urlManagers \
				, login \
				, password
				//, urlOwners
		if( settings && settings.DocumentOwner )
			catId = settings.DocumentOwner.CategoryID
			attrId = settings.DocumentOwner.AttributeID
			dictFieldId = settings.DocumentOwner.DictField
			urlManagers = settings.urlManagers
			//urlOwners = settings.urlOwners
			login = settings.login
			password = settings.password
		end	
		
		List eList, defineDocCategories
		DAPINODE node
		Dynamic llnode, attrData, fAttrData, cat, attr, attrValue
		Assoc nodeData
		integer attrType
		if( catId && attrId && dictFieldId && urlManagers && login && password )
			node = DAPI.GetNodeById( prgCtx.DSession().fSession, DAPI.BY_DATAID, nodeID )
			if ( IsNotError( node ) && IsDefined( node ) )
				llnode = $LLIAPI.LLNodeSubsystem.GetItem( node.pSubType )
				nodeData = llnode.NodeCategoriesGet( node )
			end
			if( nodeData.OK )
				attrData = nodeData.AttrData
				fAttrData = attrData.fData
				defineDocCategories  = nodeData.AttrData.AttrGroupList()
			else
				return Assoc{"ok":true, "errMsg":"", "data":eList }
			end
		else
			return Assoc{"ok":true, "errMsg":"", "data":eList }
		end
		
		boolean attrIsFind = false
		for cat in defineDocCategories
			if ( IsDefined( fAttrData.( cat ) ) && catID == cat[1] )
				attrIsFind = false
				for attr in  fAttrData.( cat ).Values[1]
					if( attr.ID == attrID )
						attrValue = attr.Values[1]	
						attrIsFind = true
						break
					end
				end
				if( attrIsFind )
					break
				end
			end
		end
		//integer dictionaryId
		string	dictionaryTableName, pk
		
		if( attrIsFind )
			List attrDefs = attrData.fDefinitions.( cat ).Children
			for attr in  attrDefs
				if( attr.ID == attrID )
					attrType = attr.Type
					break
				end
			end
		end
		dynamic	serviceParameter
		if( attrType == 600 )
			//dictionaryId = attr.DictionaryID 
			pk = attr.CurrentPrimaryKey
			dictionaryTableName = attr.DictionaryTableName
			string sqlGetValueField = "select [InternalAttrName] from [PMEDocs_DictionariesAttrs] where ID = %1"
			sqlGetValueField = str.format( sqlGetValueField, dictFieldId )
			Assoc res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlGetValueField, true )
			if( res.ok && Length( res.data ) > 0 )
				string sqlGetValue = " select %1 fieldName from [%2] where %3=%4"
				sqlGetValue = str.format( sqlGetValue, res.data[1].InternalAttrName, dictionaryTableName, pk, attrValue )
				res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlGetValue, true )
				if( res.ok && Length( res.data ) > 0 )
					serviceParameter =  res.data[1].fieldName
				end
			end
		else
			return Assoc{"ok":true, "errMsg":"", "data":eList }	
		end
		
		if( serviceParameter )
			Dynamic serviceRes	= .HttpsRequest(	"", //host 
													urlManagers + "/" + str.string( serviceParameter ), //url 
													login, 
													password	)
			if( serviceRes.ok ) 
				string resultStr = serviceRes.data
				dynamic emailsData = web.fromJSON( resultStr )
				if( Type( emailsData ) == Assoc.AssocType )
					integer i
					for( i = 1; i<=Length( emailsData.Result ); i+=1 )
						eList = List.SetAdd( eList,  Assoc{ "email":emailsData.Result[i], "recipientName": 'user of service' } )
					end
				end
			end
		end
		return Assoc{"ok":true, "errMsg":"", "data":eList }
	end
end