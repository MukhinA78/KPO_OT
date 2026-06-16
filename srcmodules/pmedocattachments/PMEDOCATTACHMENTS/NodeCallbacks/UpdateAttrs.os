package PMEDOCATTACHMENTS::NodeCallbacks

public object UpdateAttrs inherits PMEDOCATTACHMENTS::NodeCallbacks::NodeCallbacks
	override 	Boolean fEnabled = true
	override	List fApplTypes = {144}
	
	override function Assoc CBCreate( \
		Object		dapiCtx, \
		DAPINODE	node, \
		Assoc		createInfo, \
		Dynamic		context )
		
		Assoc		rtnVal
		String		errMsg
		Dynamic		apiError
		
		Boolean		ok = TRUE
		Object		prgCtx = $sscommon.Utils.GetAdminPrgCtx()//dapiCtx.fPrgCtx
		List		categoryList
		Integer		nn, i, AttrID
		Boolean		isFind = false
		Dynamic 	nickValue, def, child, dNodeData, llnode, webNode = $WebNode.WebNodes.GetItem( node.pSubType )
		if( IsNotError( webNode ) )	
			llnode = WebNode.LLNode()
			if( !IsError( llnode ) )
				dNodeData = llnode.NodeCategoriesGet( node )
				if( !dNodeData.OK )
					return Assoc{"ok":true, "errMsg":''} // if form 
				end
				categoryList = dNodeData.AttrData.AttrGroupList()
				if( dNodeData.OK )
					for ( i = 1; i <= Length( categoryList ); i += 1 )
						def = dNodeData.AttrData.fDefinitions.( categoryList[i] )
						for child in def.Children
							if( child.Type == 610 )
								AttrID = child.ID
								isFind = true
								break
							end
						end
						if( isFind )
							break
						end
					end
					if( isFind )
						nickValue = dNodeData.AttrData.fData.( categoryList[i] ).Values[1].( AttrID ).Values[1]
						if( !nickValue )
							nn = $PMEDOCATTACHMENTS.Utils.GeneraneUniqueNickNameNumber()
							if( nn == 1000000000 )
								nickValue = Str.String( node.pID )
							else
								nickValue = "N"+Str.String( nn )
							end
							$Nickname.NicknameUtils.UpdateNickname( prgCtx, node.pID, nickValue )
							dNodeData.AttrData.fData.( categoryList[i] ).Values[1].( AttrID ).Values[1] = nickValue
							llNode.NodeCategoriesUpdate( node, dNodeData.AttrData )
						else
							$Nickname.NicknameUtils.UpdateNickname( prgCtx, node.pID, nickValue )
						end
					else
						Dynamic nnData = $Nickname.NicknameUtils.FindNickname( prgCtx, node.pID )
						if( nnData.OK )
							//Boolean ch = $PMEDOCATTACHMENTS.Utils.checkExistsNikName( prgCtx, nnData.Nickname )
							//if( !ch )
								nn = $PMEDOCATTACHMENTS.Utils.GeneraneUniqueNickNameNumber()
								if( nn == 1000000000 )
									nickValue = Str.String( node.pID )
								else
									nickValue = "N"+Str.String( nn )
								end
								$Nickname.NicknameUtils.UpdateNickname( prgCtx, node.pID, nickValue )
							//end
						else
							//Boolean ch = $PMEDOCATTACHMENTS.Utils.checkExistsNikName( prgCtx, Undefined )
							//if( !ch )
								nn = $PMEDOCATTACHMENTS.Utils.GeneraneUniqueNickNameNumber()
								if( nn == 1000000000 )
									nickValue = Str.String( node.pID )
								else
									nickValue = "N"+Str.String( nn )
								end
								//result = $Nickname.NicknameUtils.UpdateNickname( prgCtx, node.pID, nickValue )
								String query = 	"MERGE [Nickname] AS target " + \
												"USING (SELECT %1 AS ID ) AS source " + \
												"ON (target.ID = source.ID) " + \
												"WHEN MATCHED THEN UPDATE SET Nickname = N'%2', LowerCaseNickname = LOWER( N'%3' ) " + \
												"WHEN NOT MATCHED THEN INSERT ( ID, Nickname, LowerCaseNickname) VALUES ( %1, N'%2', LOWER( N'%3' ) ); " + \
												"SELECT ID FROM [Nickname] WHERE ID = %1"
												// "DELETE FROM Nickname WHERE ID=%1; INSERT INTO Nickname ( ID, Nickname, LowerCaseNickname ) VALUES ( %1, N'%2', LOWER( N'%3' ) )"
								String sqlStr = Str.Format( query, node.pID,nickValue,nickValue )
								$SSCOMMON.Utils.ExecSQL( prgCtx, this, sqlStr, true )
							//end
						end
					end
				end
			end
		end
		rtnVal.ok = ok
		rtnVal.errMsg = errMsg
		rtnVal.apiError = apiError
	
		return rtnVal
	end
	/*
	override	function Assoc CBCategoriesUpdatePost( \
		Object		dapiCtx, \
		DAPINODE	node, \
		Assoc		updateInfo, \
		Dynamic		context )
		
		Assoc		rtnVal
		String		errMsg
		Dynamic		apiError
		
		Boolean		ok = TRUE
		
	
		if IsUndefined( rtnVal.OK )	
			rtnVal.OK = ok
			rtnVal.ErrMsg = errMsg
			rtnVal.ApiError = apiError
		end
		
		return rtnVal
	end
	*/
	override function Assoc CBMovePost( \
		Object		dapiCtx, \
		DAPINODE	node, \
		Assoc		moveInfo, \
		Dynamic		context )
		
		Assoc		rtnVal
		String		errMsg
		Dynamic		apiError
		
		Boolean		ok = TRUE
		/*
		Object		prgCtx = $sscommon.Utils.GetAdminPrgCtx()//dapiCtx.fPrgCtx
		List		categoryList
		Integer		nn, i, AttrID, AttrCatID
		Boolean		isFind = false
		Dynamic 	result, nickValue, def, child, dNodeData, llnode, webNode = $WebNode.WebNodes.GetItem( node.pSubType )
		if( IsNotError( webNode ) )	
			llnode = WebNode.LLNode()
			if( !IsError( llnode ) )
				dNodeData = llnode.NodeCategoriesGet( node )
				categoryList = dNodeData.AttrData.AttrGroupList()
				if( dNodeData.OK )
					for ( i = 1; i <= Length( categoryList ); i += 1 )
						def = dNodeData.AttrData.fDefinitions.( categoryList[i] )
						for child in def.Children
							if( child.Type == 610 )
								AttrID = child.ID
								AttrCatID = categoryList[i][1]
								isFind = true
								break
							end
						end
						if( isFind )
							break
						end
					end
					if( isFind )
						nickValue = dNodeData.AttrData.fData.( categoryList[i] ).Values[1].( AttrID ).Values[1]
						Boolean chD = $PMEDOCATTACHMENTS.Utils.checkDublicateNikName( prgCtx, nickValue )
						if( chD )
							nn = $PMEDOCATTACHMENTS.Utils.GeneraneUniqueNickNameNumber()
							if( nn == 1000000000 )
								nickValue = Str.String( node.pID )
							else
								nickValue = "N"+Str.String( nn )
							end
						end
						if( !nickValue )
							nn = $PMEDOCATTACHMENTS.Utils.GeneraneUniqueNickNameNumber()
							if( nn == 1000000000 )
								nickValue = Str.String( node.pID )
							else
								nickValue = "N"+Str.String( nn )
							end
						end
						result = $Nickname.NicknameUtils.UpdateNickname( prgCtx, node.pID, nickValue )
						dNodeData.AttrData.fData.( categoryList[i] ).Values[1].( AttrID ).Values[1] = nickValue
						result = llNode.NodeCategoriesUpdate( node, dNodeData.AttrData )
					else
						Dynamic nnData = $Nickname.NicknameUtils.FindNickname( prgCtx, node.pID )
						String nnStr = ""
						if( nnData.OK )
							nnStr = nnData.Nickname
							Boolean ch = $PMEDOCATTACHMENTS.Utils.checkExistsNikName( prgCtx, nnData.Nickname )
							//if( !ch )
								nn = $PMEDOCATTACHMENTS.Utils.GeneraneUniqueNickNameNumber()
								if( nn == 1000000000 )
									nickValue = Str.String( node.pID )
								else
									nickValue = "N"+Str.String( nn )
								end
								result = $Nickname.NicknameUtils.UpdateNickname( prgCtx, node.pID, nickValue )
							//end
						else
							Boolean ch = $PMEDOCATTACHMENTS.Utils.checkExistsNikName( prgCtx, Undefined )
							//if( !ch )
								nn = $PMEDOCATTACHMENTS.Utils.GeneraneUniqueNickNameNumber()
								if( nn == 1000000000 )
									nickValue = Str.String( node.pID )
								else
									nickValue = "N"+Str.String( nn )
								end
								//result = $Nickname.NicknameUtils.UpdateNickname( dapiCtx.fPrgCtx, node.pID, nickValue )
								String query = 	"MERGE [Nickname] AS target " + \
												"USING (SELECT %1 AS ID ) AS source " + \
												"ON (target.ID = source.ID) " + \
												"WHEN MATCHED THEN UPDATE SET Nickname = N'%2', LowerCaseNickname = LOWER( N'%3' ) " + \
												"WHEN NOT MATCHED THEN INSERT ( ID, Nickname, LowerCaseNickname) VALUES ( %1, N'%2', LOWER( N'%3' ) ); " + \
												"SELECT ID FROM [Nickname] WHERE ID = %1"
												// "DELETE FROM Nickname WHERE ID=%1; INSERT INTO Nickname ( ID, Nickname, LowerCaseNickname ) VALUES ( %1, N'%2', LOWER( N'%3' ) )"
								String sql = Str.Format( query, node.pID,nickValue,nickValue )
								result = $SSCOMMON.Utils.ExecSQL( prgCtx, this, sql, true );
							//end
						end
					end
				end
			end
		end
		*/
		if IsUndefined( rtnVal.OK )	
			rtnVal.OK = ok
			rtnVal.ErrMsg = errMsg
			rtnVal.ApiError = apiError
		end
		
		return rtnVal
	end
	
	override function Assoc CBCopyPost( \
		Object		dapiCtx, \
		DAPINODE	node, \
		Assoc		copyInfo, \
		Dynamic		context )
		
		Assoc		rtnval
		String		errMsg
		Dynamic		apiError
		
		Boolean		ok = TRUE
		
		Object		prgCtx = $sscommon.Utils.GetAdminPrgCtx()//dapiCtx.fPrgCtx
		List		categoryList
		Integer		nn, i, AttrID
		Boolean		isFind = false
		Dynamic 	nickValue, def, child, dNodeData, llnode, webNode = $WebNode.WebNodes.GetItem( copyInfo.CopiedNode.pSubType )
		if( IsNotError( webNode ) )	
			llnode = WebNode.LLNode()
			if( !IsError( llnode ) )
				dNodeData = llnode.NodeCategoriesGet( copyInfo.CopiedNode )
				categoryList = dNodeData.AttrData.AttrGroupList()
				if( dNodeData.OK )
					for ( i = 1; i <= Length( categoryList ); i += 1 )
						def = dNodeData.AttrData.fDefinitions.( categoryList[i] )
						for child in def.Children
							if( child.Type == 610 )
								AttrID = child.ID
								isFind = true
								break
							end
						end
						if( isFind )
							break
						end
					end
					
					nn = $PMEDOCATTACHMENTS.Utils.GeneraneUniqueNickNameNumber()
					if( nn == 1000000000 )
						nickValue = Str.String( copyInfo.CopiedNode.pID )
					else
						nickValue = "N"+Str.String( nn )
					end	
					if( isFind )
						$Nickname.NicknameUtils.UpdateNickname( prgCtx, copyInfo.CopiedNode.pID, nickValue )
						dNodeData.AttrData.fData.( categoryList[i] ).Values[1].( AttrID ).Values[1] = nickValue
						llNode.NodeCategoriesUpdate( copyInfo.CopiedNode, dNodeData.AttrData )
					else
						$Nickname.NicknameUtils.UpdateNickname( prgCtx, copyInfo.CopiedNode.pID, nickValue )
						/*
						Dynamic nnData = $Nickname.NicknameUtils.FindNickname( prgCtx, node.pID )
						String nnStr = ""
						if( nnData.OK )							
							nnStr = nnData.Nickname
							Boolean ch = $PMEDOCATTACHMENTS.Utils.checkExistsNikName( dapiCtx.fPrgCtx, nnData.Nickname )
							//if( !ch )
								nickValue = "N"+Str.String( $PMEDOCATTACHMENTS.Utils.GeneraneUniqueNickNameNumber() )
								result = $Nickname.NicknameUtils.UpdateNickname( prgCtx, node.pID, nickValue )
							//end
						else
							Boolean ch = $PMEDOCATTACHMENTS.Utils.checkExistsNikName( dapiCtx.fPrgCtx, Undefined )
							//if( !ch )
								nickValue = "N"+Str.String( $PMEDOCATTACHMENTS.Utils.GeneraneUniqueNickNameNumber() )
								//result = $Nickname.NicknameUtils.UpdateNickname( prgCtx, node.pID, nickValue )
								String query = 	"MERGE [Nickname] AS target " + \
												"USING (SELECT %1 AS ID ) AS source " + \
												"ON (target.ID = source.ID) " + \
												"WHEN MATCHED THEN UPDATE SET Nickname = N'%2', LowerCaseNickname = LOWER( N'%3' ) " + \
												"WHEN NOT MATCHED THEN INSERT ( ID, Nickname, LowerCaseNickname) VALUES ( %1, N'%2', LOWER( N'%3' ) ); " + \
												"SELECT ID FROM [Nickname] WHERE ID = %1"
												// "DELETE FROM Nickname WHERE ID=%1; INSERT INTO Nickname ( ID, Nickname, LowerCaseNickname ) VALUES ( %1, N'%2', LOWER( N'%3' ) )"
								String sql = Str.Format( query, node.pID,nickValue,nickValue )
								result = $SSCOMMON.Utils.ExecSQL( prgCtx, this, sql, true )
							//end
						end
						*/
					end
				end
			end
		end
		
		if IsUndefined( rtnval.OK )	
			rtnval.OK = ok
			rtnval.ErrMsg = errMsg
			rtnval.ApiError = apiError
		end
		
		return rtnval
	end

end
