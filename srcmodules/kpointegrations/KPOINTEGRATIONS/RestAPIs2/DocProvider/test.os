package KPOINTEGRATIONS::RestAPIs2::DocProvider

public Object test inherits KPOINTEGRATIONS::RestAPIs2::DocProvider::RestAPIs2
	override	String	fAction = "test"
	
	override function List GetPrototypes()
		List	prototypes
		prototypes = { @prototypes,
			{ 'add_major_version'		, BooleanType,	'add_major_version'		, true }
		//	{ 'documentName'	, StringType,	'Document Name'	, true },
		//	{ 'bytesData'	, StringType,	'content'	, true },
		//	{ 'type'	, StringType,	'uploadType'	, true },
		//	{ 'data'	, StringType,	'JSON data'	, true }
		}
		return prototypes
	end
	
	override function dynamic SubclassExecute( ObjRef self )
		objRef	prgCtx = self.fPrgCtx
		echo(1)
		/*
		dynamic regItem, preActions =  $KPOINTEGRATIONS.AddDocumentPre.GetItems()
		for regItem in preActions
			if( regItem.fEnabled )
				Assoc actPreRes = regItem.Execute(
					prgCtx,
					self.fEnvelope.parent_id,
					self.fEnvelope.documentName,
					self.fEnvelope.bytesData,
					self.fEnvelope.type,
					self.fEnvelope.data )
				if( !actPreRes.ok )
					.result( self, assoc{ "ok":false, "errMsg" : actPreRes.errMsg } )
					return undefined
				end
				if( actPreRes.ok && isDefined( actPreRes.data ) && isFeature( actPreRes.data, "parent_id" ) )
					self.fEnvelope.parent_id = actPreRes.data.parent_id
				end
			end
		end
		
		dynamic newNode = .createNode( self )
		if( !isDefined( newNode ) )
			.result( self, assoc{ "ok":false, "errMsg" : "Create node error." } )
			return undefined
		end
		//add Travel Category
		if( self.fEnvelope.type == "TR" )
			object llNode = $LLIApi.LLNodeSubsystem.GetItem( $ApplTypeDocument )
			assoc dstCatsData = llnode.NodeCategoriesGet( newnode )
			Dynamic attrData = dstCatsData.attrData
			attrData.AttrGroupAdd( 8790448 )
			assoc res = llnode.NodeCategoriesUpdate( newNode, dstCatsData.attrData )
			if( !res.ok )
				.result( self, assoc{"ok":false, "errMsg":  str.format( "Category update: %1 ",  Str.String( res.errMsg ) ) } )
				return undefined
			end
		end
		
		dynamic postActions =  $KPOINTEGRATIONS.AddDocumentPost.GetItems()
		for regItem in postActions
			if( regItem.fEnabled )
				Assoc actPostRes = regItem.Execute(
					prgCtx,
					self.fEnvelope.parent_id,
					self.fEnvelope.documentName,
					self.fEnvelope.bytesData,
					self.fEnvelope.type,
					self.fEnvelope.data )
				if( !actPostRes.ok )
					.result( self, assoc{ "ok":false, "errMsg" : actPostRes.errMsg } )
					return undefined
				end
			end
		end
		*/
		.result( self, assoc{ "ok":true } )
		return undefined
	end
	
	function dynamic createNode( ObjRef self )
		
		objRef	prgCtx = self.fPrgCtx
		if!( isDefined( self.fEnvelope.parent_id ) )
			.result( self, assoc{ "ok":false, "errMsg" : "[parent_id] is required field." } )
			return undefined
		end
		
		dynamic parentNode = DAPI.GetNodeByID( prgCtx.DapiSess(), DAPI.BY_DATAID, self.fEnvelope.parent_id )
		if( isError( parentNode ) )
			.result( self, assoc{ "ok":false, "errMsg" : "Get Parent node error." } )
			return undefined
		end
		string base64Data = self.fEnvelope.bytesData
		if( !( isDefined( base64Data ) && Str.Trim( base64Data ) != '' ) )
			.result( self, assoc{"ok":false, "errMsg": "Parametr bytesData skipped." } )
			return undefined
		end
		
		bytes bytesData = Bytes.FromBase64( base64Data )
		object	dapiCtx = prgCtx.DSession()
		dapinode newnode = Dapi.AllocNode( dapiCtx.fSession )
		if IsError( newnode )
			return assoc{ "ok":false, "errMsg":"Can`t allocate the node" }
		end
		
		newnode.pSubType = $ApplTypeDocument
		newnode.pName = self.fEnvelope.documentName
		object llNode = $LLIApi.LLNodeSubsystem.GetItem( $ApplTypeDocument )
		assoc createNodeInfo = assoc{ "InheritNode": parentNode, "SourceNode" : newnode }
		
		assoc res = llnode.NodeCreate( newnode, parentNode, createNodeInfo )
		if ( !res.ok)
			.result( self, assoc{"ok":false, "errMsg": "Can`t create the node: " + res.errMsg } )
			return undefined
		end
		
		String mimeType = "application/pdf"
		res = $LLIAPI.NodeUtil.StreamBytesToNode( newnode, bytesData, newnode.pName, mimeType )
		if( !res.ok )
			.result( self, assoc{"ok":false, "errMsg": res.errMsg } )
			return undefined
		end
		
		string newName = newnode.pName + "_" + str.string( newnode.pID )
		
		assoc nodeRetInfo = $LLIAPI.LanguagePkg.GetMultilingualNames( prgCtx, newnode.pID )
		assoc multilingualName = $LLIAPI.LanguagePkg.GetMultilingualNamesWithCoreValue( prgCtx, newnode.pID )
		if ( nodeRetInfo.ok == true && multilingualName.ok == true && Length( Assoc.Keys( multilingualName.names ) ) > 0 )
			
			Assoc newNames
			dynamic l
			for l in Assoc.Keys( multilingualName.names )
				newNames.( l ) = newName
			end
			
			llnode.NodeRename( newnode, newNames ) 
		else
			
			llnode.NodeRename( newnode, newName )
		end
		
		return newnode
	end
end
