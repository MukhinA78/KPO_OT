package PAWDATTRIBUTES::NodeCallbacks
public object createCategories inherits PAWDATTRIBUTES::NodeCallbacks::NodeCallbacks
	override 	Boolean fEnabled = true
	override	List fApplTypes = {144}
	
	override function Assoc CBCreate( \
		Object		dapiCtx, \
		DAPINODE	node, \
		Assoc		createInfo, \
		Dynamic		context )
		
		Assoc		rtnVal
		String		errMsg
		Dynamic		apiError, ct, cRet, clssif
		Boolean		ok = TRUE, go = FALSE
		
		//-----------Is this post-award object--------------------------------------------------------
		cRet = CAPI.IniGet( dapiCtx.fprgCtx.fDbConnect.fLogin, 'PAWDATTRIBUTES', 'PAWDGLOBALSETTINGS' )
		
		if IsNotError( cRet ) && IsDefined( cRet )
			
			if IsFeature( cRet, 'classMain' ) && IsDefined( cRet.classMain )
				
				clssif = $Doctemplates.Util.GetClassifications( dapiCtx.fprgCtx, node, TRUE )
				
				if( clssif.ok )
					
					for ct in clssif.data
						
						if ( ct.pID == cRet.classMain )
							
							go = TRUE
						end
					end
				end
			end
		end	
		
		if ( go == false )
			
			rtnVal.ok = true
			return rtnVal
		end
		
		Dynamic		cl, settings, webNode, nodeData,
					llnode, s, c,
					catAttrs, updateNode
		Assoc		ret = Assoc{"ok":false, "data":"", "errMsg":"Undefined Error"},
					nodeClass = $Doctemplates.Util.GetClassificationNodesByNodeId( dapiCtx.fPrgCtx, node.pID, true )
		List		catList, clList, defineDocCategories
		if( nodeClass.ok && Length( nodeClass.data ) > 0 )
			for cl in nodeClass.data
				clList = List.SetAdd( clList, cl.pID )
			end
		end
		
		if( Length( clList ) > 0 )
			settings = CAPI.IniGet( dapiCtx.fPrgCtx.fDbConnect.fLogin, "PAWDATTRIBUTES", "mapClassCategoriesSettingsData" );
			if( settings )
				ret = Assoc{"ok":true, "errMsg":""};
			else
				ret = Assoc{"ok":true, "errMsg":"Can not get settings data."}
			end
		end
		if( ret.ok )
			if ( IsNotError( node ) && IsDefined( node ) )
				webNode = $WebNode.WebNodes.GetItem( node.pSubType );
				if( IsNotError( webNode ) )
					llnode = WebNode.LLNode();
					if( IsNotError( llnode ) )
						ret = Assoc{"ok":true, "errMsg":""};
					else
						ret = Assoc{"ok":false, "errMsg": "Can not get llnode by objID = " + Str.String( node.pID ), "data": Assoc.CreateAssoc() }
					end
				else
					ret = Assoc{"ok":false, "errMsg": "Can not get webnode by objID = " + Str.String( node.pID ), "data": Assoc.CreateAssoc() }
				end
			else
				ret = Assoc{"ok":false, "errMsg": "Can not get node by objID = " + Str.String( node.pID ), "data": Assoc.CreateAssoc() }
			end
		end
		if( ret.ok )
			nodeData = llnode.NodeCategoriesGet( node )
		 	if( nodeData.OK )
				defineDocCategories  = nodeData.AttrData.AttrGroupList()
				for c in defineDocCategories
					catList = List.SetAdd( catList, c[1] )
				end
			else
				go = false
				ret = Assoc{"ok":false, "errMsg": "Can not get attrs data for object objID = " + Str.String( node.pID ), "data": Assoc.CreateAssoc(), "version": node.pVERSIONNUM }
		 	end
		end
		if( ret.ok )
			for s in settings
				if( ( s.classification in clList ) > 0 )
					for c in s.categories
						if( ( c.categoryId in catList ) <= 0 )
							if( ret.ok )
								catAttrs = $LLIApi.AttrUtil.AttrDefGet( dapiCtx.fPrgCtx, c.categoryId)
								nodeData.AttrData.fDefinitions.({ c.categoryId, catAttrs.VersionNum }) = catAttrs.Definition
								nodeData.AttrData.fData.({ c.categoryId, catAttrs.VersionNum }) = catAttrs.ValueTemplate
								nodeData.AttrData.fData.({ c.categoryId, catAttrs.VersionNum }).CustomID = 0
							end
						end
					end
				end
			end
			updateNode = llnode.NodeCategoriesUpdate ( node, nodeData.AttrData )
			if ( updateNode.OK )
				// Call docnumbering callback
				// commented 02.03.2019 by voropaevm
				//ret = $PAWDATTRIBUTES.CallBacksUtils.autoGenRegNum( dapiCtx, node, createInfo, context );
				Dynamic renamedNode = DAPI.GetNodeByID( dapiCtx.fprgCtx.DSession().fSession, DAPI.BY_DATAID, node.pID )
				
				if IsDefined(createInfo.request) && IsFeature( createInfo.request, "creationType" ) && IsDefined( createInfo.request.creationType ) && createInfo.request.creationType=="New"
					
					ret = $SSCOMMON.TemplateUtils.generateTemplateDoc( dapiCtx.fprgCtx, renamedNode, createInfo, context ) //Generate Post-Award template
				end
			else
				ret = Assoc{"ok":false, "errMsg": updateNode.errMsg }
			end
		end
		
		rtnVal.ok = ok
		rtnVal.errMsg = errMsg
		rtnVal.apiError = apiError
		
		return rtnVal
	end
end