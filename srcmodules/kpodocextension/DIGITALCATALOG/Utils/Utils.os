package DIGITALCATALOG::Utils

public Object Utils inherits DIGITALCATALOG::DIGITALCATALOGRoot
	
	function boolean checkUserInGroup( object prgctx, integer userID, integer groupID )
		
		string sqlStr = "with Recursive( ID,  Name ) as ( " + \
			"select k.ID, k.Name from KUAF k " + \
			"inner join KUAFChildren c on c.ID = k.ID and c.ChildID = %1 " + \
			"union all " + \
			"select k.ID, k.Name from KUAFChildren c " + \
			"join Recursive r on r.ID = c.ChildID " + \
			"inner join KUAF k on k.ID = c.ID " + \
		") " + \
		"select * from Recursive where ID = %2"
		sqlStr = str.format( sqlStr, userID, groupID )
		
		assoc res  = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr )
		if( res.ok && length( res.data ) > 0 )
			return true
		end
		
		return false
	end
	
	function void test__( object prgCtx=$sscommon.Utils.getAdminPrgCtx(), integer nodeID = 9113006 )
		DAPINODE prCompaundNode = DAPI.GetNodeById(	prgCtx.DapiSess(),\
					DAPI.BY_DATAID,\
					nodeID )
				
		echo(prCompaundNode)
	end
	
	function assoc runAgentMDRCreation( object prgCtx, integer agentID = undefined )
		
		.log( "Create MDR Projects Start." )
		string		sqlStr = "select * from [KPO_DDCatalog_PrCreationQueue] where [Status]=N'New'"
		assoc _res, res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr )
		if( !res.ok )
			return .err( str.format( "DIGITALCATALOG::Utils::Utils->runAgentMDRCreation[ Queue read ]: SQL( %1 ). Error: ( %2 ) ",
						sqlStr, res.errMsg ) )
		end
		if( length( res.data ) == 0 )
			return .ok()
		end
		integer i = 1
		
		dynamic cs = $DIGITALCATALOG.DCUtils.getCommonSettings( prgCtx )
		if!( isDefined( cs ) && isNotError( cs ) )
			return .err( str.format( "DIGITALCATALOG::Utils::Utils->runAgentMDRCreation[ getCommonSettings ]: ( %1 ).",
						"Incorrect module settings." ) )
		end
		
		
		integer performerID, ownerID, prCompaundID
		list recipientsList
		for( i = 1; i <= length( res.data ); i+=1 )
			
			prCompaundID = res.data[ i ].PrCompaundID
			
			if( i == 1 )
				
				performerID = res.data[ i ].PrformerID
				DAPINODE prCompaundNode = DAPI.GetNodeById(	prgCtx.DapiSess(),\
					DAPI.BY_DATAID,\
					prCompaundID )
				ownerID = prCompaundNode.pUSERID
				recipientsList = { performerID, ownerID }
			end
			
			string sqlDelete = " delete from [KPO_DDCatalog_PrCreationQueue] where ID = %1"
			sqlDelete = str.format( sqlDelete, res.data[ i ].ID )
			
			string sqlUpdate = " update [KPO_DDCatalog_PrCreationQueue] set [Status] = N'In process' where ID = %1"
			sqlUpdate = str.format( sqlUpdate, res.data[ i ].ID )
			_res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlUpdate )
			if( !_res.ok )
				.log( str.format( "DIGITALCATALOG::Utils::Utils->runAgentMDRCreation[ sqlUpdate ]: SQL( %1 ). Error: ( %2 ) ",
						sqlUpdate, res.errMsg ) )
				$SSCOMMON.Utils.execSQL( prgCtx, this, sqlDelete )
				continue
			end
			
			_res = $DIGITALCATALOG.Utils.copyDocumentsToProject( prgCtx, prCompaundID, cs )
			if( !_res.ok )
				.log( str.format( "DIGITALCATALOG::Utils::Utils->runAgentMDRCreation[ copyDocumentsToProject ]: ( %1 ).",
						"Iteration finish with error." ) )
				$SSCOMMON.Utils.execSQL( prgCtx, this, sqlDelete )
				continue
			end
			
			_res = $DIGITALCATALOG.DCUtils.generateDocsXLSXList( prgCtx, prCompaundID, cs.DocumentListTemplateID, cs )
			if( !_res.ok )
				.log( str.format( "DIGITALCATALOG::Utils::Utils->runAgentMDRCreation[ generateDocsXLSXList ]: ( %1 ).",
						"Error in Documents List generation." ) )
			end
			_res = $DIGITALCATALOG.ZIPUtils.createZip( prgCtx, prCompaundID, '\\Documents List' )
			if( !_res.ok )
				.log( str.format( "DIGITALCATALOG::Utils::Utils->runAgentMDRCreation[ createZip ]: ( %1 Error: %2).",
						"Error in Documents List ZIP generation.", _res.errMsg ) )
			end
			$SSCOMMON.Utils.execSQL( prgCtx, this, sqlDelete )
		end
		
		if( length( res.data ) > 0 )
			
			.log( str.format( "DIGITALCATALOG::Utils::Utils->runAgentMDRCreation[ Send Notification Attempt]." ) )
			res = $PAWDPERMTEMPLATES.Utils.GetTemplateData( prgCtx, cs.FinishWFNotificationTemplateId )
			
			if( res.ok )
			
				assoc template = res.data
				
				if Length(recipientsList) > 0
					
					list _recipientsList
					dynamic rec
					for rec in recipientsList
						Dynamic status = $Collections.CollectionsUtils.GetEmailAddress( prgCtx, rec )
						
						if ( status.OK )
							
							_recipientsList = List.SetUnion( _recipientsList, status.recipients )
						end
					end
					res =  $DIGITALCATALOG.NotificationUtils.SendNotification(prgCtx, template, _recipientsList )
					if( res.ok )
						.log( str.format( "DIGITALCATALOG::Utils::Utils->runAgentMDRCreation[ Send Notification Attempt]: Success." ) )
					else
						.log( str.format( "ERROR : DIGITALCATALOG::Utils::Utils->runAgentMDRCreation[ Send Notification Error]: Description: %1.", res.errMsg ) )
					end
				else
					.log( str.format( "DIGITALCATALOG::Utils::Utils->runAgentMDRCreation[ Send Notification Attempt]: [Recipients is empty]." ) )
				end
			else
				.log( str.format( "ERROR : DIGITALCATALOG::Utils::Utils->runAgentMDRCreation[ Send Notification Attempt]: [Get Template Error: %1].", res.errMsg ) )
			end
		end
		
		.log( "Create MDR Projects Finish." )
		return .ok()
	end
	
	script copyDocumentsToProject
		
		function assoc execute( object prgCtx, integer prCompaundID, dynamic cs )
			
			assoc res = copyDocumentsToProject( prgCtx, prCompaundID, cs )
			if( res.ok )
				$DIGITALCATALOG.CompletionUtils.setStatus( prgCtx, prCompaundID, 2 )
			else
				$DIGITALCATALOG.CompletionUtils.setStatus( prgCtx, prCompaundID, 5, res.errMsg )
			end
			
			return res
		end
		
		function assoc copyDocumentsToProject( object prgCtx, integer prCompaundID, dynamic cs )
			
			CAPICONNECT	con = prgCtx.fDbConnect.fConnection
			CAPI.StartTransaction( con )
			
			dynamic prCompaund = DAPI.GetNodeByID(prgCtx.DapiSess(), prCompaundID )
			if( isError( prCompaund ) )
				string err = Error.ErrorToString( prCompaund )
				CAPI.EndTransaction( con, CAPI.rollback )
				return .err( str.format( "DIGITALCATALOG::Utils::Utils::copyDocumentsToProject->copyDocumentsToProject[ GetNodeByID prCompaund ]: ( %1 ) ", err ) )
			end
			
			object llNode = $LLIAPI.LLNodeSubsystem.GetItem( prCompaund.pSubType )
			dynamic cNodeData = llnode.NodeCategoriesGet( prCompaund )
			Dynamic cAttrData = cNodeData.attrData
			/*
			List	categories = Assoc.keys( cAttrData.fDefinitions )
			*/
			assoc cPrTypeAttrData = $PAWDATTRIBUTES.Utils.getAttrValue( 
				prgCtx, 
				prCompaundID, cs.MDRGeniralID,
				cs.MDRPTAttributeID )
			integer cPrTypeAttrValue
			if( cPrTypeAttrData.ok && cPrTypeAttrData.value[ 1 ] != undefined )
				cPrTypeAttrValue = cPrTypeAttrData.value[ 1 ]
			else
				CAPI.EndTransaction( con, CAPI.rollback )
				return .err( str.format( "DIGITALCATALOG::Utils::Utils->copyDocumentsToProject[ getAttrValue ]: ( %1 ) ", 
					"Attribute ProjectType isn't fill in compaund ID: " + Str.String( prCompaundID ) ) )
			end
			//get all documents
			assoc documentsData = $DIGITALCATALOG.DCUtils.getDocumentsByPrType( prgCtx, cPrTypeAttrValue, cs, true )
			if( !documentsData.ok )
				CAPI.EndTransaction( con, CAPI.rollback )
				return .err( str.format( "DIGITALCATALOG::Utils::Utils->copyDocumentsToProject[ getDocumentsByPrType ]: ( %1 ) ", 
					documentsData.errMsg ) )
			end
			integer i
			assoc ret
			for( i = 1; i<=length( documentsData.data ); i+=1 )
				integer documentID = documentsData.data[ i ].DataID
				if( documentID == 9238556 )
					echo(123)
				end
				//dynamic xNode = DAPI.GetNodeByID(prgCtx.DapiSess(), DAPI.BY_DATAID, documentID )
				//string xName = xNode.pName
				
				assoc chRes = .checkRule( prgCtx, documentID, cAttrData )
				boolean doCopy = chRes.go
				boolean runWTM = chRes.runWTM
				
				if( doCopy )
					//copy node to project
					ret = .copyToProject( prgCtx, runWTM, prCompaundID, documentID, cs )
					if( !ret.ok )
						CAPI.EndTransaction( con, CAPI.rollback )
						return .err( str.format( "DIGITALCATALOG::Utils::Utils->copyDocumentsToProject[ copyToProject ]: ( %1 ) ", 
							ret.errMsg ) )
					end
				end
			end
			CAPI.EndTransaction( con, CAPI.COMMIT )
			return .ok()
		end
	endscript
	
	function assoc copyToProject( object prgCtx, boolean runWTM, integer prCompaundID, integer documentID, dynamic cs )
		
		assoc ret
		if( runWTM )
			ret = .copyToProjectWithWTM( prgCtx, prCompaundID, documentID, cs )
			if( !ret.ok )
				
				return .err( str.format( "DIGITALCATALOG::Utils::Utils->copyToProject[ copyToProjectWithWTM ]: ( %1 ) ", 
							ret.errMsg ) )
			end
		else
			ret = .simplyCopyToProject( prgCtx, prCompaundID, documentID, cs )
			if( !ret.ok )
				
				return .err( str.format( "DIGITALCATALOG::Utils::Utils->copyToProject[ simplyCopyToProject ]: ( %1 ) ", 
							ret.errMsg ) )
			end
		end
		
		return .ok()
	end
	
	function assoc copyToProjectWithWTM( object prgCtx, integer prCompaundID, integer documentID, dynamic cs )
		
		dynamic srcNode = DAPI.GetNodeByID(prgCtx.DapiSess(), DAPI.BY_DATAID, documentID )
		if( isError( srcNode ) )
			return .err( str.format( "DIGITALCATALOG::Utils::Utils->copyToProjectWithWTM[ Get source for copy ]: ( %1 ) ", 
				Error.ErrorToString( srcNode ) ) )
		end
		
		assoc dstNodeData = .getParentNodeForCopy( prgCtx, documentID, prCompaundID, cs )
		if( !dstNodeData.ok )
			return .err( str.format( "DIGITALCATALOG::Utils::Utils->copyToProjectWithWTM[ Get parent for copy ]: ( %1 ) ", 
				dstNodeData.errMsg ) )
		end
		
		dynamic dstParentNode = dstNodeData.data
		
		assoc res = $DIGITALCATALOG.DCUtils.generateWTMDocument( prgCtx, documentID, dstParentNode.pID, prCompaundID,  srcNode.pName )
		if( res.ok )
			
			return .ok()
		else
			
			return .err( str.format( "DIGITALCATALOG::Utils::Utils->copyToProjectWithWTM[ generateWTMDocument ]: ( %1 ) ", 
				res.errMsg ) )
		end
	end
	
	function assoc simplyCopyToProject( object prgCtx, integer prCompaundID, integer documentID, dynamic cs )
		
		//copy node to project
		dynamic srcNode = DAPI.GetNodeByID(prgCtx.DapiSess(), DAPI.BY_DATAID, documentID )
		if( isError( srcNode ) )
			return .err( str.format( "DIGITALCATALOG::Utils::Utils->simplyCopyToProject[ Get source for copy ]: ( %1 ) ", 
				Error.ErrorToString( srcNode ) ) )
		end
		assoc dstNodeData = .getParentNodeForCopy( prgCtx, documentID, prCompaundID, cs )
		if( !dstNodeData.ok )
			return .err( str.format( "DIGITALCATALOG::Utils::Utils->simplyCopyToProject[ Get source for copy ]: ( %1 ) ", 
				dstNodeData.errMsg ) )
		end
		dynamic dstNode = dstNodeData.data
		
		string sqlCheck = "select DataID from DTree where ParentID = %1 and SubType = 144 and Name=N'%2'"
		sqlCheck = str.format( sqlCheck, dstNode.pID, Str.ReplaceAll( srcNode.pName,"'", "''" ) )
		
		dynamic res	= $SSCOMMON.Utils.execSQL( prgCtx, this, sqlCheck )
		if( !res.ok )
			return .err( str.format( "DIGITALCATALOG::Utils::Utils->simplyCopyToProject[ check Exist ]: ( %1 ) ", 
				res.errMsg ) )
		end
		object llnode = $LLIAPI.LLNodeSubsystem.GetItem( 144 )
		if( length( res.data ) == 0 )
			
			res = llnode.NodeCopy(srcNode, dstNode, DAPI.COPY_DST_PERMS, srcNode.pName)
			if( !res.ok )
				return .err( str.format( "DIGITALCATALOG::Utils::Utils->simplyCopyToProject[ copyNode ]: ( %1 ) ", 
					Error.ErrorToString( res ) ) )
			end
			//res = DAPI.CopyNode( srcNode, dstNode, DAPI.COPY_A_NODE | DAPI.COPY_DST_PERMS | DAPI.COPY_UNRESERVE | DAPI.COPY_UNLOCKV )
			//if ( IsError(res) )
			//	return .err( str.format( "DIGITALCATALOG::Utils::Utils->simplyCopyToProject[ copyNode ]: ( %1 ) ", 
			//		Error.ErrorToString( res ) ) )
			//end
		else
			//Add new version
			//object llNode = $LLIAPI.LLNodeSubSystem.GetItem(144)
			dstNode = DAPI.GetNodeByID(prgCtx.DapiSess(), DAPI.BY_DATAID, res.data[ 1 ].DataID )
			DAPIVERSION		srcVersion = DAPI.GetVersion( srcNode, 0 )
			DAPIVERSION		dstVersion = DAPI.AllocVersion( CAPI.Parent( dstNode ) )
			dynamic status = DAPI.CopyVersion( srcVersion, dstNode, dstVersion, /*DAPI.VCOPY_NO_USERATTS||*/ DAPI.VCOPY_ADDVER, srcVersion.pProviderName)
			if IsError( status )
				return .err( str.format( "DIGITALCATALOG::Utils::Utils->simplyCopyToProject[ copyVersion ]: ( %1 ) ", 
					Error.ErrorToString( status ) ) )
			end
		end
		return .ok()
	end
	
	function dynamic getParentNodeForCopy( object prgCtx, integer documentID, integer prCompaundID, assoc cs )
		
		dynamic patentNames = .getParentChainNames( prgCtx, documentID, cs, {} )
		if( isError( patentNames ) )
			
			return .err( str.format( "DIGITALCATALOG::Utils::Utils->getParentNodeForCopy[ getParentChainNames ]: ( %1 ) ", 
					Error.ErrorToString( patentNames ) ) )
		end
		
		integer i = 1
		integer currentParentID = prCompaundID
		if( length( patentNames ) > 0 )
			assoc nextParent
			for( i = length( patentNames ); i >= 1; i -= 1 )
				nextParent = .getFolder( prgCtx, currentParentID, patentNames[ i ] )
				if( !nextParent.ok )
					return .err( nextParent.errMsg )
				end
				currentParentID = nextParent.data.pID
			end
			return .ok( nextParent.data )
		end
		return .ok( DAPI.GetNodeByID(prgCtx.DapiSess(), DAPI.BY_DATAID, prCompaundID ) )
	end
	
	function list getParentChainNames( object prgCtx, integer documentID, assoc cs, list res )
		
		dynamic node = DAPI.GetNodeByID(prgCtx.DapiSess(), DAPI.BY_DATAID, documentID )
		dynamic pNode = DAPI.GetNodeByID(prgCtx.DapiSess(), DAPI.BY_DATAID, node.pParentID )
		if( isError( node ) || isError( pNode ) )
			return node
		end
		if( isError( pNode ) )
			return pNode
		end
		if( pNode.pParentID != cs.DCRootID )
			res = list.setAdd( res, pNode.pName )
			res = .getParentChainNames( prgCtx, pNode.pID, cs, res )
		end
		return res
	end
	
	function assoc checkRule( object prgCtx, integer documentID, dynamic cAttrData )
		
		assoc ruleData = $DIGITALCATALOG.DCUtils.getDCSettingsByNode( prgCtx, documentID )
		if( !ruleData.ok )
			.log( str.format( "Error: DIGITALCATALOG::Utils::Utils->checkRule[ getDCSettingsByNode ]: ( %1 ) ", ruleData.errMsg ) )
			return assoc{ "go" : false, "runWTM" : false }
		end
		if( length( ruleData.data ) == 0 )
			.log( str.format( "Warning: DIGITALCATALOG::Utils::Utils->checkRule[ getDCSettingsByNode ]: ( %1 ) ", "(1) Rule hasn't been found for documentID = " + str.string( documentID ) ) ) 
			return assoc{ "go" : true, "runWTM" : false }
		end
		
		dynamic rule = Web.FromJSON( ruleData.data[ 1 ].Settings )
		if( !isFeature( ruleData.data[ 1 ], "Settings" ) )
			.log( str.format( "Warning: DIGITALCATALOG::Utils::Utils->checkRule[ JSON parse ]: ( %1 ) ", "(2) Rule hasn't been found for documentID = " + str.string( documentID ) ) )
			return assoc{ "go" : true, "runWTM" : rule.runWTM  }
		end
		
		integer i = 1, j = 1
		string resCondition = ""
		
		if( length( rule.rules ) == 0 )
			return assoc{ "go" : true, "runWTM" : ( rule.runWTM ) ? true : false }
		end
		
		if( length( rule.rules ) == 1 \
			&&( rule.rules[1].data.attribute == undefined \
			|| rule.rules[1].data.category == undefined ) ) 
			return assoc{ "go" : true, "runWTM" : ( rule.runWTM ) ? true : false }
		end
		
		
		for( i = 1; i <= length( rule.rules ); i+=1 )
			
			Dynamic row = rule.rules[ i ]
			integer rowType = row.type
			dynamic rowData = row.data
			boolean rowRes = false
			if( rowType == 1)
				
				if( i > 1 )
					resCondition += " " + ( ( row.andOr ) ? row.andOr : " and " ) + " "
				end
				
				resCondition += " ( "
				if( length( rowData ) == 0 )
					resCondition += " false "
				end
				for( j = 1; j <= length( rowData ); j+=1 )
					dynamic gRowData = rowData[ j ].data
					rowRes = .checkRuleRow( prgCtx, documentID, cAttrData, gRowData )
					if( j > 1 )
						resCondition += " " + ( ( gRowData.andOr ) ? gRowData.andOr : " and " ) + " "
					end
					resCondition += " " + Str.ValueToString( rowRes ) + " "
				end
				resCondition += " ) "
			else
				rowRes = .checkRuleRow( prgCtx, documentID, cAttrData, rowData )
				if( i > 1 )
					resCondition += " " + ( ( rowData.andOr ) ? rowData.andOr : " and " ) + " "
				end
				resCondition += " " + Str.ValueToString( rowRes ) + " "
			end
		end
		
		return assoc{ "go" : .strExpressionToBoolean( resCondition ), "runWTM" : rule.runWTM }
	end
	
	function boolean strExpressionToBoolean( string expression = "true && false" )
		if( isUndefined( expression ) || expression == "?" || expression == " ? " ) 
			expression = "false"
		end
		string func = str.format( "function boolean func(); return %1 ;end", expression )
		Script	s = Compiler.Compile( func )
		return s()
	end
	
	function boolean checkRuleRow( object prgCtx, integer documentID, dynamic cAttrData, assoc rowData )
		list catKeys = Assoc.Keys( cAttrData.fData )
		integer i = 1
		dynamic catData, catDef
		for( i = 1; i <= length( catKeys ); i+=1 )
			if( catKeys[ i ][ 1 ] == rowData.category )
				catData = cAttrData.fData.( catKeys[ i ] )
				catDef = cAttrData.fDefinitions.( catKeys[ i ] )
				break
			end
		end
		if( isUndefined( catData ) || isUndefined( catDef )  )
			.log( str.format( "Error: DIGITALCATALOG::Utils::Utils->checkRuleRow[ Get catData ]: ( %1 ) ", "Category wasn't found for Compaund." ) )
			return false
		end
		
		
		integer attrType = undefined
		for( i = 1; i <= length( catDef.Children ); i+=1 )
			if( catDef.Children[ i ].ID == rowData.attribute )
				attrType = catDef.Children[ i ].Type
			end
		end
		
		if( isUndefined( attrType ) )
			.log( str.format( "Error: DIGITALCATALOG::Utils::Utils->checkRuleRow[ Get attrType ]: ( %1 ) ", "Attribute wasn't found for Compaund." ) )
			return false
		end
		
		dynamic attrValue = catData.Values[ 1 ].( rowData.attribute ).Values[ 1 ]
		string condition = rowData.condition
		switch( attrType )
			case 620, 621 //Multy Dictionary
				return false
			end
			case 600, 601 //Dictionary
				switch ( condition )
					case 'eq'
						return rowData.value == attrValue
					end
					case 'noeq'
						return rowData.value != attrValue
					end
					case 'more'
						return false
					end
					case 'moreeq'
						return false
					end
					case 'less'
						return false
					end
					case 'lesseq'
						return false
					end
					case 'contain' 
						return false
					end
				end
			end
			case 650, 651, 653 //String
				switch ( condition )
					case 'eq'
						return rowData.value == attrValue
					end
					case 'noeq'
						return rowData.value != attrValue
					end
					case 'more'
						return false
					end
					case 'moreeq'
						return false
					end
					case 'less'
						return false
					end
					case 'lesseq'
						return false
					end
					case 'contain' 
						return Str.Locate( attrValue, rowData.value ) > 0
					end
				end
			end
			case 640 //Integer
				switch ( condition )
					case 'eq'
						return rowData.value == attrValue
					end
					case 'noeq'
						return rowData.value != attrValue
					end
					case 'more'
						return attrValue > rowData.value
					end
					case 'moreeq'
						return attrValue >= rowData.value
					end
					case 'less'
						return attrValue < rowData.value
					end
					case 'lesseq'
						return attrValue <= rowData.value
					end
					case 'contain' 
						return false
					end
				end
			end
			case 630 //Date
				return false
			end
		end
		return true
	end
	
	function assoc getFolder( object prgCtx, integer parentID, string Name )
		
		string sqlStr = str.format( "select [DataID] from [DTree] where ParentID = %1 and Deleted = 0 and Name = N'%2'",
									parentID, name )
		assoc res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, false )
		if ( !res.ok )
			return .err( str.format( "DIGITALCATALOG::Utils::Utils->getFolder: ( %1 ). SQL ( %2 ) ", res.errMsg, sqlStr ) )
		end
		
		dynamic folder
		if( length( res.data ) > 0 )
			folder = DAPI.GetNodeByID(prgCtx.DapiSess(), DAPI.BY_DATAID, res.data[1].DataID )
			if( isError( folder ) )
				return .err( str.format( "DIGITALCATALOG::Utils::Utils->getFolder: ( %1 ) ", Error.ErrorToString( folder ) ) )
			end
			return .ok( folder )
		end
		
		dapinode parentNode = DAPI.GetNodeByID(prgCtx.DapiSess(), parentID )
		dapinode	newNode, inheritNode = parentNode
		assoc createInfo
		object llNode = $LLIAPI.LLNodeSubsystem.GetItem( 0 )
		
		// Allocate the node
		Assoc allocInfo = Assoc.CreateAssoc()
		allocInfo.inheritNode = parentNode
		
		res = llnode.NodeAlloc( parentNode, name, allocInfo, undefined )
		
		if ( !res.ok )
			
			return .err( str.format( "DIGITALCATALOG::Utils::Utils->getFolder[ Node Alloc ]: ( %1 ) ", Str.String( res.errMsg ) ) )
		end
		
		newNode = res.node
		inheritNode = res.inheritNode
		
		createInfo.InheritNode = inheritNode
		
		// Create the node (finally!)
		res = llnode.NodeCreate( newNode, parentNode, createInfo, FALSE, undefined )
		if (!res.ok)
			return .err( str.format( "DIGITALCATALOG::Utils::Utils->getFolder[ Node Create ]: ( %1 ) ", Str.String( res.errMsg ) ) )
		end
		
		return .ok( newNode )
	end
	
	function dynamic testCopy()
		
		integer documentID = 9087387
		integer prCompaundID = 9079034
		object prgCtx = $sscommon.Utils.getAdminPrgCtx()
		dynamic cs = $DIGITALCATALOG.DCUtils.getCommonSettings( prgCtx )
		
		dynamic srcNode = DAPI.GetNodeByID(prgCtx.DapiSess(), DAPI.BY_DATAID, documentID )
		if( isError( srcNode ) )
			return .err( str.format( "DIGITALCATALOG::Utils::Utils->testCopy[ Get source for copy ]: ( %1 ) ",
				Error.ErrorToString( srcNode ) ) )
		end
		assoc dstNodeData = .getParentNodeForCopy( prgCtx, documentID, prCompaundID, cs )
		if( !dstNodeData.ok )
			return .err( str.format( "DIGITALCATALOG::Utils::Utils->testCopy[ Get Parent for copy ]: ( %1 ) ",
				dstNodeData.errMsg ) )
		end
		dynamic dstNode = dstNodeData.data
		dynamic res = DAPI.CopyNode( srcNode, dstNode, DAPI.COPY_A_NODE | DAPI.COPY_DST_PERMS | DAPI.COPY_UNRESERVE | DAPI.COPY_UNLOCKV )
		if ( IsError(res) )
			return .err( str.format( "DIGITALCATALOG::Utils::Utils->testCopy[ Copy Node ]: ( %1 ) ",
				Error.ErrorToString( res ) ) )
		end
		
		echo(1)
		return undefined
	end
end