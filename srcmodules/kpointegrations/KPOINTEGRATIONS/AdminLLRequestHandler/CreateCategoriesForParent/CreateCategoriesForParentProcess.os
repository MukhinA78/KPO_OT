package KPOINTEGRATIONS::AdminLLRequestHandler::CreateCategoriesForParent

public object CreateCategoriesForParentProcess inherits KPOINTEGRATIONS::AdminLLRequestHandler::AdminLLRequestHandler

	override	Boolean	fEnabled = TRUE
	override	List	fPrototype = {	{ 'Data', ListType, 'Data', false },
										{ 'Type', StringType, 'Type', false } }
	
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		Object		prgCtx	 = .PrgSession()
		List		data = r.data
		dynamic		nodeId
		//dynamic 	requestAttrsData
		//list requestCats
		//if( isFeature( r, "attrsData" ) )
			//requestAttrsData = Web.FromJSON( r.attrsData )
			//requestCats = assoc.keys(requestAttrsData)
		//end
		assoc res = $KPOHR.Utils.GetEmployeeRegisterSettings( prgCtx )
		Assoc	settings = Assoc.Copy(res)
		for nodeid in data
			if(r.Type == "Upgrade")
				assoc upgradeRes = $KPOINTEGRATIONS.UpgradeUtils.upgrade( prgCtx, nodeid )
				.addLog( prgCtx, nodeid, r.Type, upgradeRes.ok, upgradeRes.errMsg )
			else
				DAPINODE node = DAPI.GetNodeByID( prgCtx.DSession().fSession, DAPI.BY_DATAID, nodeid )
				if( node.pSubType == 144 )
					assoc _ch = .CreateCategoryIfEpty(	prgCtx,	node, settings, node.pNAME )
					if( _ch.ok )
						//............
					end
				end
			end
		end
		Assoc	ret = Assoc{'ok':true, 'data':'', 'errMsg':''}
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( ret ) )
	end
	
	function addLog( Object prgCtx, nodeID, string _type, boolean status, string errMsg )
		string sqlStr = " insert into [update_categories_history_tmp] ( [DataID], [Type], [Status], [ErrMsg] ) values (%1, N'%2', %3, N'%4')"
		sqlStr = str.format( sqlStr, nodeID, _type, (status)?1:0, errMsg )
		$SSCommon.Utils.execSQL( prgCtx, this, sqlStr, true )
	end
	
	function assoc CreateCategoryIfEpty(\
			Object		prgCtx,\
			DAPINODE	node,
			assoc		settings,
			string		nodeName )
		
		// parent
		Dynamic		parentNode = DAPI.GetNodeByID( prgCtx.DSession().fSession, DAPI.BY_DATAID, math.abs( node.pParentID ) )
		Object llparentNode = $LLIApi.LLNodeSubsystem.GetItem( parentNode.pSubType )
		Object llNode = $LLIApi.LLNodeSubsystem.GetItem( node.pSubType )
		dynamic nodeParentData = llparentNode.NodeCategoriesGet( parentNode )
		dynamic nodeData = llparentNode.NodeCategoriesGet( node )
		
		Boolean catExists = $KPOHR.Utils.isExistEmployeeCategory( prgCtx, nodeParentData.AttrData.fData, settings.categoryID )
		
		if (!catExists)
			return assoc{ "ok":false, "errMsg":"" }
		end
		
		nodeData.AttrData.fData = nodeParentData.AttrData.fData
		nodeData.AttrData.fDefinitions = nodeParentData.AttrData.fDefinitions
		
		
		Assoc nodeRetInfo = $LLIAPI.LanguagePkg.GetMultilingualNames( prgCtx, node.pID )
		assoc _name = assoc{	"fullname" : nodeName,
								"mlNames" : assoc{
										//"en" : "tmpName",
										//"ru_RU" : newName
								},
								"name" : nodeName,
								"nameFormat" : ":name:",
								"ok":true }
		
		Assoc multilingualName = $LLIAPI.LanguagePkg.GetMultilingualNamesWithCoreValue( prgCtx, node.pID )
		if ( nodeRetInfo.ok == true && multilingualName.ok == true && Length( Assoc.Keys( multilingualName.names ) ) > 0 )
			Dynamic l
			for l in Assoc.Keys( multilingualName.names )
				_name.mlNames.( l ) = nodeName
			end	
		else
			_name.mlNames.( "en" ) = nodeName
		end
		
		if ( nodeRetInfo.ok == true && multilingualName.ok == true && Length( Assoc.Keys( multilingualName.names ) ) > 0 )
			Assoc newNames
			Dynamic l
			for l in Assoc.Keys( multilingualName.names )
				newNames.( l ) = nodeName
			end
			llNode.NodeRename( node, newNames )
		else
			llNode.NodeRename( node, nodeName )
		end
		
		.CBCreateFillDocumentMetaData(prgCtx, node )
		//llNode.NodeCategoriesUpdate ( node, nodeData.AttrData )
		
		
		return assoc{"ok":true, 
			"fData":nodeParentData.AttrData.fData, 
			"fDefinition":nodeParentData.AttrData.fDefinitions,
			"node": node}
	end
	
	function Assoc CBCreateFillDocumentMetaData(\
			Object		prgCtx,\
			DAPINODE	node )
		
		if Math.Abs(node.pVolumeID) == Math.Abs($Doctemplates.fDocTemplateVolID)
			return assoc{ "ok":true, "errMsg":"" } //we check if this node is template
		end
		
		//Object prgCtx = $sscommon.Utils.GetAdminPrgCtx()
		Dynamic erSettings
		
		erSettings = $KPOHR.Utils.GetEmployeeRegisterSettings( prgCtx )
			
		if IsUndefined( erSettings ) or IsError( erSettings )
			return assoc{ "ok":false, "errMsg":"Cannot read settings 'kpohr > Employee register settings'"}
		end
		
		Dynamic migrSettings = $KPOHR.SettingsUtils.getOldDataMigrateSettings( prgCtx ) 
		
		string sqlCheck = "select * from DTreeAncestors a  where a.DataID = %1 and a.AncestorID = %2"
		sqlCheck = Str.Format(sqlCheck, node.pID, migrSettings.data.dstFolder_ID)
		Dynamic dbRes = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlCheck, false )
		if( !dbRes.ok )
			return assoc{ "ok":false, "errMsg":"Cannot check is document in Employee folder'"}
		end
		
		if length( dbRes.data ) == 0 
			// not Employee document
			return assoc{ "ok":true, "errMsg":"" }
		end
		
		//do logic
		// parts of name
		string nodeName = node.pName
		list nameParts = str.elements( nodeName, '|')
		string documentTypeStr = ( Length( nameParts ) > 1 ) ? nameParts[2] : undefined
		string officialDocumentNumberStr = ( Length( nameParts ) > 2 ) ? nameParts[3] : undefined
		string issueDateStr = ( Length( nameParts ) > 3 ) ? str.elements( nameParts[4], '.' )[1] : undefined
		date issueDate = date.StringToDate( issueDateStr, '%Y-%m-%d')
		
		// parent
		Dynamic		parentNode = DAPI.GetNodeByID( prgCtx.DSession().fSession, DAPI.BY_DATAID, math.abs( node.pParentID ) )
		Object llparentNode = $LLIApi.LLNodeSubsystem.GetItem( parentNode.pSubType )
		dynamic nodeParentData = llparentNode.NodeCategoriesGet( parentNode )
		if( !nodeParentData.ok )
			return assoc{ "ok":false, "errMsg":"Cannot get employee parent category" }
		end
		
		Dynamic attrParentData = nodeParentData.AttrData
		
		//node attr data
		Object llnode = $LLIApi.LLNodeSubsystem.GetItem( node.pSubType )
		Assoc nodeData = llnode.NodeCategoriesGet( node )
		if( !nodeData.ok || IsError( node ) )
			return assoc{ "ok":false, "errMsg":"Cannot get node category" }
		end
		//copy parent category data to new node
		nodeData.AttrData.fData = Assoc.Copy(attrParentData.fData)
		nodeData.AttrData.fDefinitions = Assoc.Copy(attrParentData.fDefinitions)
		
		Assoc attrData = nodeData.AttrData.fData
		Assoc attrDataDefinitions = nodeData.AttrData.fDefinitions
		
		List catKeys = Assoc.Keys( attrData )
		Dynamic key, child
		
		for key in catKeys
			if( key[ 1 ] != erSettings.categoryID )
				continue
			end
			for child in attrDataDefinitions.( key ).Children
				if( child.ID == erSettings.AttrDocumentTypeID )
					// is dictionary attribute
					string sqlStr = str.format( "select [%1] from [%2] where [Attr_Type] = N'%3'",
													child.CurrentPrimaryKey,
													child.DictionaryTableName,
													documentTypeStr )
					assoc sqlRes = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr )
					if( sqlRes.ok && length( sqlRes.data ) > 0 ) 
						dynamic __v = sqlRes.data[1].( child.CurrentPrimaryKey )
						//__v = Str.StringToInteger( ( __v ) ? Str.ValueToString( __v ) : "0" )
						integer __v1 = __v
						nodeData.AttrData.fData.( key ).Values[1].( child.ID ).Values = { __v1 } 
					else
						nodeData.AttrData.fData.( key ).Values[1].( child.ID ).Values = {0} //DEFAULT	Default Document Type
					end
				elseif( child.ID == erSettings.AttrOfficialDocumentNumberID )
					nodeData.AttrData.fData.( key ).Values[1].( child.ID ).Values = {officialDocumentNumberStr}
				elseif( child.ID == erSettings.AttrIssueDateID )
					nodeData.AttrData.fData.( key ).Values[1].( child.ID ).Values = {issueDate}
				//else
					//nodeData.AttrData.fData.( key ).Values[1].( child.ID ).Values = attrParentData.fData.( key ).Values[1].( child.ID ).Values
				end
			end
		end
		
		llnode.NodeCategoriesUpdate ( node, nodeData.AttrData )
		
		return assoc{ "ok":true, "errMsg":"" }
	end
end
