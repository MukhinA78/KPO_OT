package KPOINTEGRATIONS::RESTAPIs::AssignAttrValueFromRoot

public object api inherits RESTIMPL::RestAPIs
	
	override string fResource = 'kpointegration'
	override boolean fEnabled = true	
	
	List	fPrototypeClearBuffer = {}
	function Assoc ClearBuffer(  
		Object		prgCtx, 
		Record		r )
		
		if ( !IsDefined( prgCtx ) || \	
			 !$LLIAPI.FactoryUtil.IsCreatable( prgCtx, $WebAdmin.WebAdminPrivilege.fID ) )
			return Assoc{ "ok":true,"errMsg":"","statusCode":200,"data": Assoc{ "ok":false, "errMsg": "You do not have administrator privileges" } } 
		end
		
		String sqlStr = "IF OBJECT_ID ('AssignAttributeValueForRoot_History_001', N'U') IS NOT NULL  begin drop table [AssignAttributeValueForRoot_History_001] end"
		Assoc  res = $SSCommon.Utils.execSQL( prgCtx, this, sqlStr, true )
		
		return Assoc{"ok":true,"errMsg":"","statusCode":200,"data": Assoc{ "ok":true, "data":res } } 
	end
	
	List	fPrototypeUpdateObjectsFromParent = {
		{ "data", StringType, "data", FALSE },
		{ "attributes", StringType, "attributes", FALSE },
		{ "rootID", integerType, "rootID", FALSE }
	}
	script UpdateObjectsFromParent
		function Assoc UpdateObjectsFromParent(  
			Object		prgCtx, 
			Record		r )
			
			if ( !IsDefined( prgCtx ) || \	
				 !$LLIAPI.FactoryUtil.IsCreatable( prgCtx, $WebAdmin.WebAdminPrivilege.fID ) )
				return Assoc{ "ok":true,"errMsg":"","statusCode":200,"data": Assoc{ "ok":false, "errMsg": "You do not have administrator privileges" } } 
			end
			assoc res, rootValues, attrsObject
			list		cat,cats, data = str.StringToValue( r.data )
			dynamic		nodeId, nodeData, attrData
			Object 		llnode
			dynamic		attributes = web.fromJSON( r.attributes )
			integer		i, j, rootID = r.rootID
			for( i = 1; i<=Length(attributes); i+=1 )
				if( isFeature( attrsObject, attributes[i].catID ) )
					attrsObject.( attributes[i].catID ) = list.setAdd( attrsObject.( attributes[i].catID ), attributes[i].attrID )  
				else
					attrsObject.( attributes[i].catID ) = { attributes[i].attrID }
				end
			end
			 
			//get root attributes
			DAPINODE rootNode = DAPI.GetNodeByID( prgCtx.DSession().fSession, DAPI.BY_DATAID, rootID )
			if IsDefined ( rootNode ) && IsNotError ( rootNode )
				llnode = $LLIAPI.LLNodeSubsystem.GetItem( rootNode.pSubType )
				if( IsNotError( llnode ) )
					nodeData = llnode.NodeCategoriesGet( rootNode )
					if( nodeData.OK )
						attrData = nodeData.AttrData.fData
						cats = Assoc.Keys( attrData )
						for( i = 1; i<=Length(cats); i+=1 )
							cat = cats[i]
							if( isFeature( attrsObject, cat[1] ) )
								integer k
								for( k = 1; k<=Length(attrsObject.( cat[1] ) ); k+=1 )
									
									if( isFeature(rootValues, cat[1] ) )
										rootValues.(cat[1]).( attrsObject.( cat[1] )[k] ) = attrData.( cat ).Values[1].( attrsObject.( cat[1] )[k] ).Values 
									else
										rootValues.(cat[1]) = Assoc{ ( attrsObject.( cat[1] )[k] ) :  attrData.( cat ).Values[1].( attrsObject.( cat[1] )[k] ).Values }
									end
								end
							end
						end
					end
				end
			end
			//
			for nodeid in data 
				DAPINODE node = DAPI.GetNodeByID( prgCtx.DSession().fSession, DAPI.BY_DATAID, nodeid ) 
				if IsDefined ( node ) && IsNotError ( node )
					llnode = $LLIAPI.LLNodeSubsystem.GetItem( node.pSubType )
					if( IsNotError( llnode ) )
						nodeData = llnode.NodeCategoriesGet( node )
						if( nodeData.OK )
							attrData = nodeData.AttrData
							cats=Assoc.Keys( attrData.fData )
							for( i = 1; i<=Length( cats ); i+=1 )
								if( isFeature( rootValues, cats[i][1] ) ) //if category is exist
									assoc _attributes = rootValues.( cats[i][1] )
									// passing by assign root attributes
									list rVl = Assoc.Keys( _attributes )
									for( j = 1; j<=Length( rVl ); j+=1 )
										integer aID = rVl[j]
										// if attr exist in child then change
										if( isFeature(     attrData.fData.( cats[i] ).Values[1], aID ) )
											attrData.fData.( cats[i] ).Values[1].( aID ).Values = _attributes.( aID )
										end
									end
								end
							end
							Assoc uRes = llnode.NodeCategoriesUpdate ( node, attrData )
							if( uRes.ok )
								addLog( prgCtx, nodeid )
							else
								addLog( prgCtx, nodeid, uRes.errMsg )
							end
						end
					end
				end
			end
			res = Assoc{'ok':true, 'data':'', 'errMsg':''}
			return Assoc{"ok":true,"errMsg":"","statusCode":200,"data": Assoc{ "ok":true, "data":res } } 
		end
		function addLog( Object prgCtx, nodeID, string msg = "" )
			string sqlStr = " insert into [AssignAttributeValueForRoot_History_001] ( [DataID], [Msg] ) values (%1, N'%2')"
			sqlStr = str.format( sqlStr, nodeID, msg )
			$SSCommon.Utils.execSQL( prgCtx, this, sqlStr, true )
		end 
	endscript
	
	List	fPrototypeGetChildObjects = {
		{ "RootID", IntegerType, 'RootID', FALSE }
	} 
	function Assoc GetChildObjects(
		Object		prgCtx, 
		Record		r ) 
		if ( !IsDefined( prgCtx ) || \
			 !$LLIAPI.FactoryUtil.IsCreatable( prgCtx, $WebAdmin.WebAdminPrivilege.fID ) )
			return Assoc{ "ok":true,"errMsg":"","statusCode":200,"data": Assoc{ "ok":false, "errMsg": "You do not have administrator privileges" } } 
		end
		String sqlStr = "IF OBJECT_ID ('AssignAttributeValueForRoot_History_001', N'U') IS NULL  begin create table [AssignAttributeValueForRoot_History_001] ( [DataID] [int] NULL, [Msg] [nvarchar](max) NULL ) end"
		Assoc  res = $SSCommon.Utils.execSQL( prgCtx, this, sqlStr, true )
		
		sqlStr = "select dt.DataID from DTree dt inner join DTreeAncestors anc on dt.DataID = anc.DataID and anc.AncestorID = %1 "
		sqlStr += "left join AssignAttributeValueForRoot_History_001 h on dt.DataID = h.DataID "
		sqlStr += "where h.DataID is null"
		sqlStr = str.format( sqlStr, r.RootID )
		
		res = $SSCommon.Utils.execSQL( prgCtx, this, sqlStr )
		integer groupCount = 20
		list groupIds
		Integer	len = 0
		if( res.ok )
			integer i = 1, j = 1
			list	iterArr 
			len = Length( res.data )
			len = (len>0)?len:0
			for( i = 1; i<=len; i+=1 )
				if( j < groupCount && i < Length( res.data ) )
					iterArr = List.SetAdd( iterArr, res.data[i].DataID )
				else
					iterArr = List.SetAdd( iterArr, res.data[i].DataID )
					groupIds = List.setAdd( groupIds, iterArr )
					j = 0
					iterArr = {}
				end
				j+=1
			end
			res=Assoc.CreateAssoc()
			res.count = len
			res.data = groupIds
			res.ok = true;
			
		else
			return res
		end
		return Assoc{"ok":true,"errMsg":"","statusCode":200,"data": Assoc{ "ok":true, "data":res } } 
	end
	
	List	fPrototypeGetFolderCategories = {
		{ "folderID", IntegerType, 'folderID', TRUE }
	}
	function Assoc GetFolderCategories(
		Object		prgCtx, 
		Record		r ) 
		if ( !IsDefined( prgCtx ) || \
			 !$LLIAPI.FactoryUtil.IsCreatable( prgCtx, $WebAdmin.WebAdminPrivilege.fID ) )
			return Assoc{ "ok":true,"errMsg":"","statusCode":200,"data": Assoc{ "ok":false, "errMsg": "You do not have administrator privileges" } } 
		end
		integer i, folderID = r.folderID
		DAPINODE node = DAPI.GetNodeById( prgCtx.DSession().fSession, DAPI.BY_DATAID, folderID )
		list defineDocCategories, retList
		Dynamic res, llnode, attrData
		Assoc nodeData
		if ( IsNotError( node ) && IsDefined( node ) )
			llnode = $LLIAPI.LLNodeSubsystem.GetItem( node.pSubType )
			nodeData = llnode.NodeCategoriesGet( node )
		end
		if( nodeData.OK )
			attrData = nodeData.AttrData
			defineDocCategories  = nodeData.AttrData.AttrGroupList()
		else
			res = nodeData
		end
		if( nodeData.ok )
			for( i = 1; i<=Length( defineDocCategories ); i+=1)
				retList = list.setAdd( retList, Assoc{"name":attrData.fDefinitions.( defineDocCategories[i] ).DisplayName, "id":defineDocCategories[i][1]})
			end
			res = retList
		end
		return Assoc{"ok":true,"errMsg":"","statusCode":200,"data": Assoc{ "ok":true, "data":res } }
	end
	
	List fPrototypeGetAttrsOfCategories = {
		{ 'categoryID', IntegerType, 'categoryID', FALSE }
	}
	function Assoc GetAttrsOfCategories(
		Object		prgCtx, 
		Record		r )
		
		if ( !IsDefined( prgCtx ) || \
			 !$LLIAPI.FactoryUtil.IsCreatable( prgCtx, $WebAdmin.WebAdminPrivilege.fID ) )
			return Assoc{"ok":true,"errMsg":"","statusCode":200,"data": Assoc{"ok":false,"errMsg":[KPONOTIFICATIONS_XLATE.notAdministratorPrivileges]}} 
		end
		
		Assoc		ret = $SSCOMMON.Utils.GetAttrsOfCategory( prgCtx, r.categoryID )
		
		return Assoc{"ok":true,"errMsg":"","statusCode":200, "data": Assoc{"ok":ret.ok, "data":ret } }
	end
end